"""Client-facing rules of the order flow: verification, order numbers, time and pin, cancel reason, notifications."""

import pytest

from apps.notifications.models import Notification
from tests.conftest import api_as

pytestmark = pytest.mark.django_db
URL = "/api/v1/tasks/"


def order(user, **extra):
    return api_as(user).post(URL, {"title": "Prune the trees", **extra}, format="json")


def test_orders_get_increasing_numbers(owner, client_user):
    first, second = order(owner).data, order(client_user).data
    assert first["number"] >= 1001 and second["number"] == first["number"] + 1


def test_unverified_client_cannot_order_until_verified(owner, client_user):
    client_user.is_verified = False
    client_user.save()
    r = order(client_user)
    assert r.status_code == 403 and r.data["error"]["code"] == "profile_not_verified"
    patched = api_as(owner).patch(f"/api/v1/users/{client_user.pk}/", {"is_verified": True}, format="json")
    assert patched.status_code == 200 and patched.data["is_verified"] is True
    assert Notification.objects.filter(user=client_user, kind="profile.verified").count() == 1
    assert order(client_user).status_code == 201


def test_client_cannot_verify_themselves(client_user):
    client_user.is_verified = False
    client_user.save()
    r = api_as(client_user).patch("/api/v1/auth/me/", {"is_verified": True, "full_name": "Dilshod"}, format="json")
    assert r.status_code == 200 and r.data["full_name"] == "Dilshod"
    client_user.refresh_from_db()
    assert client_user.is_verified is False  # the body field was ignored


def test_me_answers_only_what_the_app_needs(client_user):
    r = api_as(client_user).get("/api/v1/auth/me/")
    assert r.status_code == 200
    assert set(r.data) == {"id", "username", "full_name", "phone", "avatar_url", "role"}


def test_task_list_is_slim_and_the_detail_has_everything(owner, client_user):
    task = order(client_user, due_date="2026-11-24", due_time="10:00", address="Chilonzor").data
    row = api_as(client_user).get(URL).data["results"][0]
    # A client's card draws only these.
    assert set(row) == {
        "id",
        "number",
        "title",
        "status",
        "due_date",
        "due_time",
        "agreed_value",
        "currency",
        "address",
        "created_at",
    }
    staff_row = api_as(owner).get(URL).data["results"][0]
    assert {"description", "assignees", "client", "priority"} <= set(staff_row)
    assert not {"creator", "attachments", "latitude", "remind_at", "version", "updated_at"} & set(staff_row)
    detail = api_as(client_user).get(f"{URL}{task['id']}/").data
    assert {"creator", "attachments", "latitude", "longitude", "description", "version"} <= set(detail)


def test_order_keeps_time_and_map_pin(client_user):
    r = order(client_user, due_date="2026-11-24", due_time="10:00", latitude="41.311081", longitude="69.240562")
    assert r.status_code == 201
    assert r.data["due_time"] == "10:00:00" and r.data["latitude"] == "41.311081"
    assert order(client_user, latitude="41.3").status_code == 400  # a pin needs both coordinates


def test_client_creating_an_order_notifies_themselves_and_the_company(owner, assistant, client_user):
    task_id = order(client_user).data["id"]
    assert Notification.objects.filter(user=client_user, kind="task.created", task_id=task_id).exists()
    assert Notification.objects.filter(user__in=[owner, assistant], kind="task.client_order").count() == 2


def test_client_cancels_their_open_order_only_with_a_reason(client_user):
    task_id = order(client_user).data["id"]
    url = f"{URL}{task_id}/transition/"
    assert api_as(client_user).post(url, {"to_status": "CANCELED"}, format="json").status_code == 400
    r = api_as(client_user).post(url, {"to_status": "CANCELED", "reason": "Moving to another day"}, format="json")
    assert r.status_code == 200 and r.data["status"] == "CANCELED"
    history = api_as(client_user).get(f"{URL}{task_id}/history/").data
    assert history[-1]["reason"] == "Moving to another day"


def test_client_is_told_when_the_company_confirms_the_order(owner, worker, client_user):
    task_id = order(client_user).data["id"]
    r = api_as(owner).post(f"{URL}{task_id}/transition/", {"to_status": "OPEN"}, format="json")
    assert r.status_code == 200
    assert Notification.objects.filter(user=client_user, kind="task.confirmed", task_id=task_id).exists()


def test_phone_of_the_assignee_is_for_the_client_not_for_colleagues(owner, worker, worker2, client_user):
    worker.phone = "+998 90 111 22 33"
    worker.save()
    task_id = order(client_user).data["id"]
    api_as(owner).post(f"{URL}{task_id}/transition/", {"to_status": "OPEN"}, format="json")
    api_as(owner).put(f"{URL}{task_id}/assignees/", {"worker_ids": [worker.pk, worker2.pk]}, format="json")
    seen_by_client = api_as(client_user).get(f"{URL}{task_id}/").data["assignees"]
    assert {a["phone"] for a in seen_by_client} == {"+998 90 111 22 33", ""}
    seen_by_worker = api_as(worker2).get(f"{URL}{task_id}/").data["assignees"]
    assert all("phone" not in a for a in seen_by_worker)


def test_about_text_is_public_and_seeded():
    from rest_framework.test import APIClient

    r = APIClient().get("/api/v1/legal/about/")
    assert r.status_code == 200 and r.data["title"]


def test_auto_accept_opens_the_order_at_once(owner, client_user):
    from apps.legal.models import CompanySettings

    CompanySettings.objects.update_or_create(pk=1, defaults={"auto_accept_orders": True})
    response = api_as(client_user).post("/api/v1/tasks/", {"title": "Maysa", "due_date": "2030-01-01"}, format="json")
    assert response.status_code == 201
    assert response.data["status"] == "OPEN"
