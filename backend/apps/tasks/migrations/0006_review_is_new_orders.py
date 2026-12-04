from django.db import migrations


def results_back_to_work(apps, schema_editor):
    """REVIEW used to mean "result handed in"; it now means "new client order", so old rows are being worked on."""
    apps.get_model("tasks", "Task").objects.filter(status="REVIEW").update(status="IN_PROGRESS")


class Migration(migrations.Migration):
    dependencies = [("tasks", "0005_task_finish_fields")]

    operations = [migrations.RunPython(results_back_to_work, migrations.RunPython.noop)]
