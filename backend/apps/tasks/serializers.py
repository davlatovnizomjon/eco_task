from drf_spectacular.utils import extend_schema_field
from rest_framework import serializers

from apps.accounts.models import User
from apps.accounts.serializers import UserBriefSerializer
from apps.core.policies import Cap, Role, can
from apps.files.serializers import AttachmentSerializer
from apps.projects.models import Project

from .models import Currency, Priority, Status, Task, TaskComment, TaskHistory


class AssigneeSerializer(UserBriefSerializer):
    """A person responsible for a task, with the phone number the client may call."""

    class Meta(UserBriefSerializer.Meta):
        fields = [*UserBriefSerializer.Meta.fields, "phone"]
        read_only_fields = fields


class TaskSerializer(serializers.ModelSerializer):
    """Read model. The money fields (`agreed_value`, `currency` and the finish figures) are dropped for anyone who may
    not see money: assistants and workers who are not on the task. Its active workers do see them."""

    #: Money fields hidden together.
    MONEY_FIELDS = ("agreed_value", "currency", "client_paid", "expense_amount", "finish_currency", "profit")

    creator = UserBriefSerializer(read_only=True)
    client = UserBriefSerializer(read_only=True)
    assignees = serializers.SerializerMethodField()
    attachments = serializers.SerializerMethodField()
    profit = serializers.SerializerMethodField()
    client_phone = serializers.SerializerMethodField()

    class Meta:
        model = Task
        fields = [
            "id", "number", "title", "description", "creator", "client", "project", "assignees", "status", "priority",
            "start_date", "due_date", "due_time", "completed_at", "agreed_value", "currency", "failure_reason",
            "client_name", "client_is_org", "address", "latitude", "longitude", "remind_at", "attachments",
            "approved_by",
            "approved_at", "version", "created_at", "updated_at", "client_paid", "expense_amount", "finish_note",
            "finish_currency", "profit", "client_phone",
        ]  # fmt: skip
        read_only_fields = fields

    @extend_schema_field(serializers.CharField())
    def get_client_phone(self, task):
        """The client account's number, for the staff who call them; hidden from workers."""
        if task.client is None or self.context["request"].user.role == Role.WORKER:
            return ""
        return task.client.phone

    @extend_schema_field(serializers.DecimalField(max_digits=14, decimal_places=2, allow_null=True))
    def get_profit(self, task):
        """What the client paid minus the expense; empty until the worker entered the client's payment."""
        if task.client_paid is None:
            return None
        return f"{task.client_paid - (task.expense_amount or 0):.2f}"

    @extend_schema_field(AssigneeSerializer(many=True))
    def get_assignees(self, task):
        workers = [a.worker for a in task.assignments.all() if a.unassigned_at is None]
        data = AssigneeSerializer(workers, many=True).data
        # A phone number is for the people who work with the order (staff and its client), not for colleagues.
        if self.context["request"].user.role == Role.WORKER:
            for row in data:
                row.pop("phone")
        return data

    @extend_schema_field(AttachmentSerializer(many=True))
    def get_attachments(self, task):
        return AttachmentSerializer(task.attachments.all(), many=True).data

    def to_representation(self, task):
        data = super().to_representation(task)
        user = self.context["request"].user
        on_task = user.role == Role.WORKER and any(
            a.worker_id == user.pk and a.unassigned_at is None for a in task.assignments.all()
        )
        sees_money = can(user, Cap.VIEW_FINANCE) or (user.role == Role.CLIENT and task.client_id == user.pk) or on_task
        if not sees_money:
            for field in self.MONEY_FIELDS:
                data.pop(field, None)
        return data


class TaskListSerializer(TaskSerializer):
    """Slim read model of one row of a task LIST: only what a list card draws. Everything else (creator, project,
    coordinates, reminders, attachments, approval, version, update time) comes from the detail endpoint. A client's card
    draws just the code, status, title, deadline, address and price, so the description, people and priority are dropped
    for them too. The price follows the same visibility rule as [TaskSerializer]."""

    #: Fields a client's order card does not draw.
    CLIENT_SKIPS = ("description", "client", "assignees", "priority", "client_name", "client_is_org")

    class Meta(TaskSerializer.Meta):
        fields = [
            "id", "number", "title", "description", "client", "assignees", "status", "priority", "due_date",
            "due_time", "agreed_value", "currency", "client_name", "client_is_org", "address", "created_at",
        ]  # fmt: skip
        read_only_fields = fields

    def get_assignees(self, task):
        # A list row shows the faces only: no phone numbers (they are read on the detail page).
        data = super().get_assignees(task)
        for row in data:
            row.pop("phone", None)
        return data

    def to_representation(self, task):
        data = super().to_representation(task)
        if self.context["request"].user.role == Role.CLIENT:
            for field in self.CLIENT_SKIPS:
                data.pop(field, None)
        return data


class TaskCreateSerializer(serializers.Serializer):
    title = serializers.CharField(max_length=200)
    description = serializers.CharField(required=False, allow_blank=True, max_length=10000)
    priority = serializers.ChoiceField(choices=Priority.choices, required=False)
    start_date = serializers.DateField(required=False, allow_null=True)
    due_date = serializers.DateField(required=False, allow_null=True)
    due_time = serializers.TimeField(required=False, allow_null=True)
    client = serializers.PrimaryKeyRelatedField(
        queryset=User.objects.filter(role=Role.CLIENT, is_active=True), required=False, allow_null=True
    )
    project = serializers.PrimaryKeyRelatedField(queryset=Project.objects.all(), required=False, allow_null=True)
    agreed_value = serializers.DecimalField(
        max_digits=14, decimal_places=2, min_value=0, required=False, allow_null=True
    )
    currency = serializers.ChoiceField(choices=Currency.choices, required=False)
    client_name = serializers.CharField(max_length=200, required=False, allow_blank=True)
    client_is_org = serializers.BooleanField(required=False)
    address = serializers.CharField(max_length=300, required=False, allow_blank=True)
    latitude = serializers.DecimalField(
        max_digits=9, decimal_places=6, min_value=-90, max_value=90, required=False, allow_null=True
    )
    longitude = serializers.DecimalField(
        max_digits=9, decimal_places=6, min_value=-180, max_value=180, required=False, allow_null=True
    )
    remind_at = serializers.DateTimeField(required=False, allow_null=True)
    worker_ids = serializers.ListField(child=serializers.IntegerField(), required=False, max_length=50)
    attachment_ids = serializers.ListField(child=serializers.IntegerField(), required=False, max_length=15)

    def validate(self, attrs):
        start, due = attrs.get("start_date"), attrs.get("due_date")
        if start and due and due < start:
            raise serializers.ValidationError("due_date cannot be before start_date.")
        if (attrs.get("latitude") is None) != (attrs.get("longitude") is None) and (
            "latitude" in attrs or "longitude" in attrs
        ):
            raise serializers.ValidationError("latitude and longitude go together.")
        return attrs


class TaskUpdateSerializer(TaskCreateSerializer):
    title = serializers.CharField(max_length=200, required=False)
    version = serializers.IntegerField(required=False, min_value=1)
    worker_ids = None  # assignments have their own endpoint


class TransitionSerializer(serializers.Serializer):
    to_status = serializers.ChoiceField(choices=Status.choices)
    reason = serializers.CharField(required=False, allow_blank=True, max_length=2000)
    # The worker's finishing figures; accepted only when moving to COMPLETED.
    client_paid = serializers.DecimalField(required=False, max_digits=14, decimal_places=2, min_value=0)
    expense_amount = serializers.DecimalField(required=False, max_digits=14, decimal_places=2, min_value=0)
    finish_note = serializers.CharField(required=False, allow_blank=True, max_length=2000)
    finish_currency = serializers.ChoiceField(required=False, choices=Currency.choices)
    version = serializers.IntegerField(required=False, min_value=1)


class AssigneesSerializer(serializers.Serializer):
    worker_ids = serializers.ListField(child=serializers.IntegerField(), max_length=50)


class HistorySerializer(serializers.ModelSerializer):
    actor = UserBriefSerializer(read_only=True)

    class Meta:
        model = TaskHistory
        fields = ["id", "from_status", "to_status", "actor", "reason", "created_at"]
        read_only_fields = fields


class CommentSerializer(serializers.ModelSerializer):
    author = UserBriefSerializer(read_only=True)

    class Meta:
        model = TaskComment
        fields = ["id", "author", "body", "is_internal", "created_at"]
        read_only_fields = ["id", "author", "created_at"]
