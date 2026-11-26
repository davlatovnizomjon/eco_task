from django.db import migrations

TITLE = "Eco Task haqida"
MESSAGE = (
    "Eco Task — ko‘kalamzorlashtirish va ko‘chat ekish bilan shug‘ullanadigan jamoa.\n\n"
    "Biz bog‘ va gulzorlarni parvarishlaymiz, ko‘chat yetkazib beramiz va ekamiz.\n\n"
    "Buyurtmangiz bo‘yicha savollar bo‘lsa, dispetcherga murojaat qiling."
)


def seed(apps, schema_editor):
    """Publish a starting 'About us' text; the owner edits it in the admin."""
    LegalDocument = apps.get_model("legal", "LegalDocument")
    LegalDocument.objects.get_or_create(kind="about", language="uz", defaults={"title": TITLE, "message": MESSAGE})


class Migration(migrations.Migration):
    dependencies = [("legal", "0005_remove_legaldocument_legal_kind_valid_and_more")]

    operations = [migrations.RunPython(seed, migrations.RunPython.noop)]
