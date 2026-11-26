from django.db import migrations

DESCRIPTION = "Har kuni 08:00 – 20:00"


def seed(apps, schema_editor):
    """Give the existing contact row the working-hours line the app used to hard-code."""
    SupportContact = apps.get_model("support", "SupportContact")
    SupportContact.objects.filter(description="").update(description=DESCRIPTION)


class Migration(migrations.Migration):
    dependencies = [("support", "0004_description_replaces_instagram")]

    operations = [migrations.RunPython(seed, migrations.RunPython.noop)]
