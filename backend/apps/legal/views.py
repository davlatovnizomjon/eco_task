from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.core.errors import DomainError
from apps.core.language import requested_language
from apps.core.policies import Cap, can

from .models import CompanySettings, DocumentKind, Language, LegalDocument
from .serializers import (
    AboutSerializer,
    CompanySettingsSerializer,
    LegalDocumentInputSerializer,
    LegalDocumentSerializer,
)


class LegalDocumentView(APIView):
    """A legal text. Public: it is shown on the sign-in screen, before anybody has a token."""

    authentication_classes: list = []
    permission_classes = [AllowAny]
    kind: str = ""
    serializer_class = LegalDocumentSerializer

    @extend_schema(
        tags=["app"],
        parameters=[
            OpenApiParameter("Accept-Language", str, OpenApiParameter.HEADER, enum=Language.values, required=False)
        ],
        responses={200: LegalDocumentSerializer},
        auth=[],
    )
    def get(self, request):
        documents = LegalDocument.objects.filter(kind=self.kind)
        # Fall back to Uzbek (the source language) when the requested translation is not published yet.
        document = (
            documents.filter(language=requested_language(request)).first()
            or documents.filter(language=Language.UZ).first()
        )
        if document is None:
            raise DomainError("This document is not published.", "legal_document_not_found", 404)
        return Response(self.serializer_class(document).data)


class TermsView(LegalDocumentView):
    kind = DocumentKind.TERMS


class PrivacyView(LegalDocumentView):
    kind = DocumentKind.PRIVACY


class AboutView(LegalDocumentView):
    kind = DocumentKind.ABOUT
    serializer_class = AboutSerializer

    @extend_schema(tags=["app"], responses={200: AboutSerializer}, auth=[])
    def get(self, request):
        return super().get(request)


class LegalDocumentEdit(APIView):
    """The owner rewrites the Uzbek source text of the terms, the privacy policy or the About page."""

    @extend_schema(tags=["app"], request=LegalDocumentInputSerializer, responses={200: AboutSerializer})
    def put(self, request, kind):
        if kind not in DocumentKind.values:
            raise DomainError("Unknown document.", "legal_document_not_found", 404)
        if not can(request.user, Cap.MANAGE_USERS):
            raise DomainError("You may not edit this text.", "forbidden", 403)
        data = LegalDocumentInputSerializer(data=request.data)
        data.is_valid(raise_exception=True)
        document, _ = LegalDocument.objects.get_or_create(
            kind=kind, language=Language.UZ, defaults={"title": "", "message": ""}
        )
        for field, value in data.validated_data.items():
            if field in ("image_url", "instagram") and kind != DocumentKind.ABOUT:
                continue
            setattr(document, field, value)
        document.save()
        return Response(AboutSerializer(document).data)


class CompanySettingsView(APIView):
    """The company's switches: anybody signed in reads them, only the owner changes them."""

    @extend_schema(tags=["app"], responses={200: CompanySettingsSerializer})
    def get(self, request):
        return Response(CompanySettingsSerializer(CompanySettings.current()).data)

    @extend_schema(tags=["app"], request=CompanySettingsSerializer, responses={200: CompanySettingsSerializer})
    def patch(self, request):
        if not can(request.user, Cap.MANAGE_USERS):
            raise DomainError("You may not change the settings.", "forbidden", 403)
        current = CompanySettings.current()
        data = CompanySettingsSerializer(current, data=request.data, partial=True)
        data.is_valid(raise_exception=True)
        data.save()
        return Response(data.data)
