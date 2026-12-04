"""Who may see which tasks. One place, used by REST, WebSocket rooms, files and reports."""

from django.db.models import Q

from apps.core.policies import Role, is_staff_role

from .models import Status, Task, TaskAssignment


def visible_tasks(user):
    """Queryset of tasks `user` may read. Unknown or foreign ids simply are not in it (-> 404). A worker also reads
    every open task nobody holds, so that they can take it."""
    if not getattr(user, "is_authenticated", False) or not user.is_active:
        return Task.objects.none()
    if is_staff_role(user):
        return Task.objects.all()
    if user.role == Role.CLIENT:
        return Task.objects.filter(Q(client=user) | Q(creator=user))
    mine = Q(assignments__worker=user, assignments__unassigned_at__isnull=True)
    taken = TaskAssignment.objects.filter(unassigned_at__isnull=True).values("task_id")
    free = Q(status=Status.OPEN) & ~Q(pk__in=taken)
    return Task.objects.filter(mine | free).distinct()


def involved_tasks(user):
    """The tasks `user` takes part in: as `visible_tasks`, but without the free tasks a worker has not taken."""
    if getattr(user, "role", None) == Role.WORKER and user.is_active:
        return Task.objects.filter(assignments__worker=user, assignments__unassigned_at__isnull=True).distinct()
    return visible_tasks(user)


def can_discuss_task(user, task_id) -> bool:
    """Chat and comments: only for those taking part, and only once the order is confirmed (staff always)."""
    tasks = involved_tasks(user).filter(pk=task_id)
    if not is_staff_role(user):
        tasks = tasks.exclude(status=Status.REVIEW)
    return tasks.exists()


def can_view_task(user, task_id) -> bool:
    return visible_tasks(user).filter(pk=task_id).exists()
