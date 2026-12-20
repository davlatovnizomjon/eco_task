from decimal import Decimal
from io import BytesIO

from openpyxl import load_workbook

from app.services.product_service import ProductDraft, ProductService
from app.services.report_service import ReportService


def _draft(title: str, price: str) -> ProductDraft:
    return ProductDraft(file_id="F", title=title, description="Tavsif", price=Decimal(price), quantity=10, channel_id=1)


async def test_full_list_contains_all_nurseries_and_flowers(session, settings, nursery, other_nursery):
    service = ProductService(session, settings)
    await service.create(nursery, _draft("Atirgul", "50000"), "a")
    p2, _ = await service.create(nursery, _draft("Lola <qizil>", "1500"), "b")
    await service.archive_own(p2.id, nursery)

    report = ReportService(session)
    reports = await report.collect()
    assert {r.nursery.name for r in reports} == {"Gulzor Pitomnik", "Boshqa"}

    text = "\n".join(report.render_messages(reports))
    assert "Gulzor Pitomnik" in text and "Boshqa" in text
    assert "Atirgul — 50 000 so'm" in text
    assert "+998901234567" in text
    assert "Lola" not in text            # o'chirilgan gul matnli ro'yxatda ko'rinmaydi
    assert "gul qo'shmagan" in text      # "Boshqa" pitomnikda gul yo'q


async def test_long_list_is_split(session, settings, nursery):
    service = ProductService(session, settings)
    for i in range(80):
        await service.create(nursery, _draft(f"Gul nomi juda uzun bo'lgan nav {i}", "1000"), f"k{i}")
    messages = ReportService(session).render_messages(await ReportService(session).collect())
    assert len(messages) > 1
    assert all(len(m) <= 4096 for m in messages)


async def test_excel_export(session, settings, nursery):
    service = ProductService(session, settings)
    await service.create(nursery, _draft("Atirgul", "50000"), "a")
    data = await ReportService(session).export_xlsx()
    wb = load_workbook(BytesIO(data))
    assert wb.sheetnames == ["Pitomniklar", "Ko'chatlar"]
    nurseries = list(wb["Pitomniklar"].values)
    assert nurseries[0][1:6] == ("Pitomnik nomi", "Telefon", "Manzil", "Ko'chatlar soni", "Qaysi ko'chatlar")
    row = nurseries[1]
    assert row[1] == "Gulzor Pitomnik" and row[2] == "+998901234567"
    assert row[3] == "Toshkent sh., Chilonzor 5"
    assert row[4] == 1 and row[5] == "Atirgul — 50 000 so'm"
    flowers = list(wb["Ko'chatlar"].values)
    assert flowers[1][1] == "Atirgul" and flowers[1][3] == 50000 and flowers[1][6] == "Gulzor Pitomnik"
