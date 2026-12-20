from django.urls import path

from .web import PrivacyPageView, TermsPageView

urlpatterns = [
    path("terms/", TermsPageView.as_view(), name="legal-terms"),
    path("privacy/", PrivacyPageView.as_view(), name="legal-privacy"),
]
