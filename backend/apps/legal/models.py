from django.core.validators import RegexValidator
from django.db import models

# An Instagram user name, with or without the leading "@".
INSTAGRAM_VALIDATOR = RegexValidator(r"^@?[A-Za-z0-9._]{1,30}$", "Enter an Instagram user name such as ecotask.uz.")


class DocumentKind(models.TextChoices):
    TERMS = "terms"
    PRIVACY = "privacy"
    ABOUT = "about"  # "About us": title plus paragraphs separated by blank lines


class Language(models.TextChoices):
    UZ = "uz"
    UZ_CYRL = "uz-Cyrl"
    RU = "ru"


class CompanySettings(models.Model):
    """The company's switches, one row for the whole system (always pk 1)."""

    class Currency(models.TextChoices):
        USD = "USD"
        UZS = "UZS"

    auto_accept_orders = models.BooleanField(
        default=False, help_text="A client's new order skips the confirmation step and is open at once."
    )
    default_currency = models.CharField(max_length=3, choices=Currency.choices, default=Currency.USD)

    def __str__(self) -> str:
        return "Company settings"

    @classmethod
    def current(cls) -> "CompanySettings":
        return cls.objects.get_or_create(pk=1)[0]


class LegalDocument(models.Model):
    """One published legal text (terms of use or privacy policy) in one language, edited in the admin."""

    kind = models.CharField(max_length=16, choices=DocumentKind.choices)
    language = models.CharField(max_length=8, choices=Language.choices, default=Language.UZ)
    title = models.CharField(max_length=200)
    message = models.TextField()
    # Used by the "About us" page only.
    image_url = models.URLField(max_length=500, blank=True, help_text="About page: public address of the picture.")
    instagram = models.CharField(
        max_length=60, blank=True, validators=[INSTAGRAM_VALIDATOR], help_text="About page: Instagram user name."
    )
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["kind", "language"], name="legal_document_kind_language_unique"),
            models.CheckConstraint(condition=models.Q(kind__in=DocumentKind.values), name="legal_kind_valid"),
            models.CheckConstraint(condition=models.Q(language__in=Language.values), name="legal_language_valid"),
        ]

    def __str__(self) -> str:
        return f"{self.kind} ({self.language})"
