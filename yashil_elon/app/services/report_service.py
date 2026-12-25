"""Administrator uchun to'liq ro'yxat: pitomniklar va ular qo'shgan gullar (matn va Excel)."""
import asyncio
from dataclasses import dataclass, field
from io import BytesIO

from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import joinedload

from app.database.models import Nursery, Product, ProductStatus
from app.utils.formatting import escape_html, format_dt, format_price

STATUS_UZ = {
    "draft": "Qoralama",
    "pending": "Moderatsiyada",
    "queued": "Navbatda",
    "publishing": "Yuborilmoqda",
    "published": "Kanalda",
    "rejected": "Rad etilgan",
    "archived": "O'chirilgan",
}
MESSAGE_LIMIT = 3900


@dataclass
class NurseryReport:
    nursery: Nursery
    products: list[Product] = field(default_factory=list)


class ReportService:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    async def collect(self) -> list[NurseryReport]:
        nurseries = (await self.session.execute(select(Nursery).order_by(Nursery.name, Nursery.id))).scalars().all()
        products = (
            await self.session.execute(
                select(Product).options(joinedload(Product.channel)).order_by(Product.id)
            )
        ).scalars().all()
        by_id = {n.id: NurseryReport(n) for n in nurseries}
        for p in products:
            if p.nursery_id in by_id:
                by_id[p.nursery_id].products.append(p)
        return list(by_id.values())

    @staticmethod
    def render_messages(reports: list[NurseryReport]) -> list[str]:
        """Bot ichida ko'rsatish uchun; Telegram limiti sababli bir nechta xabarga bo'linadi."""
        if not reports:
            return ["Hali hech kim ro'yxatdan o'tmagan."]
        total_products = sum(
            1 for r in reports for p in r.products if p.status != ProductStatus.ARCHIVED
        )
        blocks = [f"<b>📄 To'liq ro'yxat</b>\nPitomniklar: {len(reports)} ta · Gullar: {total_products} ta"]
        for i, r in enumerate(reports, 1):
            n = r.nursery
            blocked = " 🚫 bloklangan" if n.is_blocked else ""
            lines = [
                f"<b>{i}. 🏡 {escape_html(n.name)}</b>{blocked}",
                f"📞 {escape_html(n.phone)} · 📍 {escape_html(n.address)}",
            ]
            active = [p for p in r.products if p.status != ProductStatus.ARCHIVED]
            if not active:
                lines.append("   — gul qo'shmagan")
            for j, p in enumerate(active, 1):
                lines.append(
                    f"   {j}. {escape_html(p.title)} — {format_price(p.price)} so'm "
                    f"<i>({STATUS_UZ[p.status.value]})</i>"
                )
            blocks.append("\n".join(lines))

        # Qatorlar bo'yicha bo'linadi: bitta pitomnikda gul juda ko'p bo'lsa ham limitdan oshmaydi.
        messages: list[str] = []
        current = ""
        for block in blocks:
            for k, line in enumerate(block.split("\n")):
                sep = "\n\n" if k == 0 else "\n"
                candidate = f"{current}{sep}{line}" if current else line
                if len(candidate) > MESSAGE_LIMIT and current:
                    messages.append(current)
                    current = line
                else:
                    current = candidate
        if current:
            messages.append(current)
        return messages

    async def export_xlsx(self) -> bytes:
        reports = await self.collect()
        return await asyncio.to_thread(_build_workbook, reports)


def _style_sheet(ws, widths: list[int]) -> None:
    header_fill = PatternFill("solid", fgColor="2E7D32")
    for cell in ws[1]:
        cell.font = Font(bold=True, color="FFFFFF")
        cell.fill = header_fill
        cell.alignment = Alignment(vertical="center", wrap_text=True)
    for i, width in enumerate(widths, 1):
        ws.column_dimensions[get_column_letter(i)].width = width
    ws.freeze_panes = "A2"
    ws.auto_filter.ref = ws.dimensions


def _build_workbook(reports: list[NurseryReport]) -> bytes:
    wb = Workbook()

    ws = wb.active
    ws.title = "Pitomniklar"
    ws.append([
        "№", "Pitomnik nomi", "Telefon", "Manzil", "Ko'chatlar soni", "Qaysi ko'chatlar",
        "Lokatsiya", "Telegram ID", "Holat", "Ro'yxatdan o'tgan",
    ])
    for i, r in enumerate(reports, 1):
        n = r.nursery
        active = [p for p in r.products if p.status != ProductStatus.ARCHIVED]
        location = f"{n.latitude}, {n.longitude}" if n.latitude is not None else ""
        ws.append([
            i, n.name, n.phone, n.address, len(active),
            "\n".join(f"{p.title} — {format_price(p.price)} so'm" for p in active),
            location, n.telegram_user_id,
            "Bloklangan" if n.is_blocked else "Faol",
            format_dt(n.created_at),
        ])
    _style_sheet(ws, [5, 28, 16, 36, 10, 45, 22, 14, 12, 18])
    for row in ws.iter_rows(min_row=2):
        for cell in row:
            cell.alignment = Alignment(vertical="top", wrap_text=True)

    ws = wb.create_sheet("Ko'chatlar")
    ws.append([
        "E'lon ID", "Ko'chat nomi", "Tavsif", "Narx (so'm)", "Holat", "Kanal",
        "Pitomnik", "Telefon", "Qo'shilgan", "Kanalga chiqqan", "Qolgan soni",
    ])
    for r in reports:
        n = r.nursery
        for p in r.products:
            ws.append([
                p.id, p.title, p.description, float(p.price), STATUS_UZ[p.status.value],
                p.channel.display_name if p.channel else "",
                n.name, n.phone, format_dt(p.created_at), format_dt(p.published_at), p.quantity,
            ])
    for row in ws.iter_rows(min_row=2, min_col=4, max_col=4):
        for cell in row:
            cell.number_format = "#,##0"
    _style_sheet(ws, [9, 28, 50, 14, 14, 24, 28, 16, 18, 18, 12])

    buffer = BytesIO()
    wb.save(buffer)
    return buffer.getvalue()
