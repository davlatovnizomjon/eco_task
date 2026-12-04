from rest_framework import serializers

from apps.core.policies import Role

from .models import AVATAR_URL_VALIDATOR, SPECIALTIES, User


def _avatar_field():
    return serializers.URLField(max_length=500, required=False, allow_blank=True, validators=[AVATAR_URL_VALIDATOR])


class UserSerializer(serializers.ModelSerializer):
    """Full view for the owner and for the user themselves. Password hash is never exposed."""

    class Meta:
        model = User
        fields = [
            "id", "username", "full_name", "phone", "address", "is_org", "contact_person", "note", "specialty",
            "avatar_url", "role", "is_active", "is_verified", "created_at",
        ]  # fmt: skip
        read_only_fields = fields


class MeSerializer(serializers.ModelSerializer):
    """The signed-in person's own account as the app needs it: who they are and how to reach them, nothing else (no
    activation flags, verification, organization or admin notes)."""

    class Meta:
        model = User
        fields = ["id", "username", "full_name", "phone", "avatar_url", "role"]
        read_only_fields = fields


class LoginUserSerializer(serializers.ModelSerializer):
    """The account in the sign-in answer: just enough to open the right home screen and greet the person."""

    class Meta:
        model = User
        fields = ["id", "full_name", "role", "is_verified"]
        read_only_fields = fields


class UserBriefSerializer(serializers.ModelSerializer):
    """What an assistant (or a conversation member) may see of another person."""

    class Meta:
        model = User
        fields = ["id", "username", "full_name", "avatar_url", "role"]
        read_only_fields = fields


class UserCreateSerializer(serializers.Serializer):
    username = serializers.RegexField(r"^[\w.@+-]+$", max_length=150)
    password = serializers.CharField(write_only=True, trim_whitespace=False)
    role = serializers.ChoiceField(choices=[r.value for r in Role])
    full_name = serializers.CharField(max_length=150, required=False, allow_blank=True)
    phone = serializers.CharField(max_length=32, required=False, allow_blank=True)
    address = serializers.CharField(max_length=300, required=False, allow_blank=True)
    is_org = serializers.BooleanField(required=False)
    contact_person = serializers.CharField(max_length=150, required=False, allow_blank=True)
    note = serializers.CharField(max_length=300, required=False, allow_blank=True)
    specialty = serializers.ChoiceField(choices=SPECIALTIES, required=False, allow_blank=True)
    avatar_url = _avatar_field()
    is_verified = serializers.BooleanField(required=False)

    def validate_username(self, value):
        if User.objects.filter(username__iexact=value).exists():
            raise serializers.ValidationError("A user with this username already exists.")
        return value


class UserUpdateSerializer(serializers.Serializer):
    """Explicit writable fields only (no mass assignment)."""

    full_name = serializers.CharField(max_length=150, required=False, allow_blank=True)
    phone = serializers.CharField(max_length=32, required=False, allow_blank=True)
    address = serializers.CharField(max_length=300, required=False, allow_blank=True)
    is_org = serializers.BooleanField(required=False)
    contact_person = serializers.CharField(max_length=150, required=False, allow_blank=True)
    note = serializers.CharField(max_length=300, required=False, allow_blank=True)
    specialty = serializers.ChoiceField(choices=SPECIALTIES, required=False, allow_blank=True)
    avatar_url = _avatar_field()
    role = serializers.ChoiceField(choices=[r.value for r in Role], required=False)
    is_active = serializers.BooleanField(required=False)
    is_verified = serializers.BooleanField(required=False)


class MeUpdateSerializer(serializers.Serializer):
    """What a person may change about their own account: name, phone and photo. Never role or verification."""

    full_name = serializers.CharField(max_length=150, required=False, allow_blank=True)
    phone = serializers.CharField(max_length=32, required=False, allow_blank=True)
    avatar_url = _avatar_field()
    avatar_id = serializers.IntegerField(
        min_value=1, required=False, help_text="Id of an image the caller uploaded to `POST /files/`."
    )


class LoginSerializer(serializers.Serializer):
    username = serializers.CharField(max_length=150)
    password = serializers.CharField(trim_whitespace=False, max_length=256)


class PasswordChangeSerializer(serializers.Serializer):
    old_password = serializers.CharField(trim_whitespace=False, max_length=256)
    new_password = serializers.CharField(trim_whitespace=False, max_length=256)


class RefreshSerializer(serializers.Serializer):
    refresh = serializers.CharField(max_length=256, trim_whitespace=False)


class TokenPairSerializer(serializers.Serializer):
    token = serializers.CharField(help_text="Short-lived access token; send as `Authorization: Bearer <token>`.")
    refresh = serializers.CharField(help_text="Long-lived, single-use token for `POST /auth/refresh/`.")


class LoginResponseSerializer(TokenPairSerializer):
    user = LoginUserSerializer()
