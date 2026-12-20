from rest_framework import serializers

from .models import SupportContact


class SupportContactSerializer(serializers.ModelSerializer):
    """Dispatcher description (working hours), phone and Telegram username, as the admin entered them."""

    telegram = serializers.SerializerMethodField()

    class Meta:
        model = SupportContact
        fields = ["description", "phone", "telegram"]
        read_only_fields = fields

    def get_telegram(self, obj: SupportContact) -> str:
        return "@" + obj.telegram.lstrip("@")
