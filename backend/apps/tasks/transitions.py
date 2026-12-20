"""Pure transition table: which moves exist, and who may perform each. No database access here."""

from apps.core.policies import Cap, Role, can

from .models import Status

S = Status
# The life of a task: a client's order starts in REVIEW until the company confirms it; it is then OPEN until a worker
# takes it, IN_PROGRESS while being done, and ends COMPLETED, FAILED or CANCELED.
#
# (from, to) -> actor kinds allowed. "assignee" = active assigned worker, "taker" = any active worker while nobody is
# assigned, "approver" = APPROVE_TASK holder, "client_creator" = the client who owns the task.
RULES: dict[tuple[str, str], set[str]] = {
    (S.REVIEW, S.OPEN): {"approver"},  # the company confirms a client's order
    (S.REVIEW, S.CANCELED): {"approver", "client_creator"},
    (S.OPEN, S.IN_PROGRESS): {"assignee", "taker", "approver"},
    (S.OPEN, S.FAILED): {"approver", "assignee"},  # a worker may report "could not do it" with a reason
    (S.OPEN, S.CANCELED): {"approver", "client_creator"},
    (S.IN_PROGRESS, S.COMPLETED): {"approver", "assignee"},
    (S.IN_PROGRESS, S.FAILED): {"approver", "assignee"},
    (S.IN_PROGRESS, S.CANCELED): {"approver"},
}
REASON_REQUIRED = {(S.OPEN, S.FAILED), (S.IN_PROGRESS, S.FAILED)}


def actor_kinds(user, task, is_assignee: bool) -> set[str]:
    kinds: set[str] = set()
    if user.role == Role.WORKER and user.is_active:
        if is_assignee:
            kinds.add("assignee")
        elif not task.assignments.filter(unassigned_at__isnull=True).exists():
            kinds.add("taker")
    if can(user, Cap.APPROVE_TASK):
        kinds.add("approver")
    if user.role == Role.CLIENT and task.client_id == user.pk:
        kinds.add("client_creator")
    return kinds


def allowed(user, task, is_assignee: bool, to_status: str) -> bool:
    needed = RULES.get((task.status, to_status))
    return bool(needed and needed & actor_kinds(user, task, is_assignee))
