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
