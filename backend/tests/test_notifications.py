import pytest

from tests.conftest import api_as

pytestmark = pytest.mark.django_db


def test_owner_announces_to_one_audience(owner, worker, client_user):
    result = api_as(owner).post(
        "/api/v1/notifications/announce/",
        {"audience": "clients", "title": "Ish vaqti", "body": "Ertaga 9:00 da"},
        format="json",
    )
    assert result.status_code == 200 and result.data["recipients"] == 1
    assert api_as(client_user).get("/api/v1/notifications/").data["results"][0]["body"] == "Ertaga 9:00 da"
    assert (
        api_as(worker)
        .post("/api/v1/notifications/announce/", {"audience": "all", "title": "x", "body": "y"}, format="json")
        .status_code
        == 403
    )


def test_inbox_row_describes_its_task(owner, worker, client_user, django_assert_max_num_queries):
    task = api_as(client_user).post("/api/v1/tasks/", {"title": "Prune the trees"}, format="json").data
    row = api_as(owner).get("/api/v1/notifications/").data["results"][0]
    assert row["kind"] == "task.client_order"
    assert row["task_info"] == {
        "number": task["number"],
        "title": "Prune the trees",
        "client": "client",
        "worker": "",
        "reason": "",
        "has_figures": False,
    }
    api_as(owner).post("/api/v1/notifications/announce/", {"audience": "all", "title": "x", "body": "y"}, format="json")
    assert api_as(worker).get("/api/v1/notifications/").data["results"][0]["task_info"] is None
    for n in range(5):
        api_as(client_user).post("/api/v1/tasks/", {"title": f"Order {n}"}, format="json")
    api = api_as(owner)
    with django_assert_max_num_queries(9):  # does not grow with the number of rows
        api.get("/api/v1/notifications/")
