from django.urls import path

from .views import AboutView, CompanySettingsView, LegalDocumentEdit, PrivacyView, TermsView

urlpatterns = [
    path("terms/", TermsView.as_view()),
    path("privacy/", PrivacyView.as_view()),
    path("about/", AboutView.as_view()),
    path("settings/", CompanySettingsView.as_view()),
    path("<str:kind>/edit/", LegalDocumentEdit.as_view()),
]
