from django.db import migrations

FIRST_NUMBER = 1001


def backfill(apps, schema_editor):
    """Give every existing task an order number in creation order, so `ECO-<number>` works for old orders too."""
    Task = apps.get_model("tasks", "Task")
    number = FIRST_NUMBER
    for task in Task.objects.filter(number__isnull=True).order_by("created_at", "id"):
        task.number = number
        task.save(update_fields=["number"])
        number += 1


class Migration(migrations.Migration):
    dependencies = [("tasks", "0003_task_due_time_task_latitude_task_longitude_and_more")]

    operations = [migrations.RunPython(backfill, migrations.RunPython.noop)]
