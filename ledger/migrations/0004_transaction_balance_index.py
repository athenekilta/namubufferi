from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [
        ("ledger", "0003_transaction_state"),
    ]

    operations = [
        migrations.AddIndex(
            model_name="transaction",
            index=models.Index(
                fields=["state", "account", "price", "quantity"],
                name="ledger_tx_balance_idx",
            ),
        ),
    ]
