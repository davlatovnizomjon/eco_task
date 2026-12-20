"""Public web pages with the terms of use and the privacy policy (opened by the app in an in-app browser)."""

from django.views.generic import TemplateView


class LegalPageView(TemplateView):
    """Renders one self-contained legal page. No authentication: the sign-in screen links to it."""

    template_name = ""
    page = ""

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        context["page"] = self.page
        return context


class TermsPageView(LegalPageView):
    template_name = "legal/terms.html"
    page = "terms"


class PrivacyPageView(LegalPageView):
    template_name = "legal/privacy.html"
    page = "privacy"
