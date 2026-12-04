from rest_framework import serializers

from .models import INSTAGRAM_VALIDATOR, CompanySettings, LegalDocument


class LegalDocumentSerializer(serializers.ModelSerializer):
    """The legal text exactly as the app shows it."""

    class Meta:
        model = LegalDocument
        fields = ["title", "message", "updated_at"]
        read_only_fields = fields


class AboutSerializer(LegalDocumentSerializer):
    """The "About us" page: the text plus the picture and the Instagram account, each empty when not set."""

    instagram = serializers.SerializerMethodField()
    instagram_url = serializers.SerializerMethodField()

    class Meta(LegalDocumentSerializer.Meta):
        fields = [*LegalDocumentSerializer.Meta.fields, "image_url", "instagram", "instagram_url"]
        read_only_fields = fields

    def get_instagram(self, document) -> str:
        name = document.instagram.strip().lstrip("@")
        return f"@{name}" if name else ""

    def get_instagram_url(self, document) -> str:
        name = document.instagram.strip().lstrip("@")
        return f"https://instagram.com/{name}" if name else ""


class CompanySettingsSerializer(serializers.ModelSerializer):
    """The company's switches as the settings tab shows them."""

    class Meta:
        model = CompanySettings
        fields = ["auto_accept_orders", "default_currency"]


class LegalDocumentInputSerializer(serializers.Serializer):
    """What the owner may write into a legal text (the Uzbek source); About also takes a picture and Instagram."""

    title = serializers.CharField(max_length=200, required=False, allow_blank=True)
    message = serializers.CharField(max_length=20000)
    image_url = serializers.URLField(max_length=500, required=False, allow_blank=True)
    instagram = serializers.CharField(max_length=60, required=False, allow_blank=True, validators=[INSTAGRAM_VALIDATOR])
