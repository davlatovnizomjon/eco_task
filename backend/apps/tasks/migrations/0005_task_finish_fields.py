from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ('tasks', '0004_backfill_numbers'),
    ]

    operations = [
        migrations.AddField(
            model_name='task',
            name='client_paid',
            field=models.DecimalField(blank=True, decimal_places=2, max_digits=14, null=True),
        ),
        migrations.AddField(
            model_name='task',
            name='expense_amount',
            field=models.DecimalField(blank=True, decimal_places=2, max_digits=14, null=True),
        ),
        migrations.AddField(
            model_name='task',
            name='finish_note',
            field=models.TextField(blank=True),
        ),
        migrations.AddField(
            model_name='task',
            name='finish_currency',
            field=models.CharField(blank=True, choices=[('UZS', 'Uzs'), ('USD', 'Usd')], max_length=3),
        ),
        migrations.AddConstraint(
            model_name='task',
            constraint=models.CheckConstraint(
                condition=models.Q(('client_paid__isnull', True), ('client_paid__gte', 0), _connector='OR')
                & models.Q(('expense_amount__isnull', True), ('expense_amount__gte', 0), _connector='OR'),
                name='task_finish_money_nonneg',
            ),
        ),
    ]
