from app import app

def client():
    return app.test_client()

def test_health():
    r = client().get("/health")
    assert r.status_code == 200
    assert r.get_json()["status"] == "ok"

def test_seats_only_available():
    ids = [s["id"] for s in client().get("/seats").get_json()]
    assert "A2" not in ids
    assert "A1" in ids

def test_floor_flag(monkeypatch):
    monkeypatch.setenv("FEATURE_FLOOR", "true")
    assert "floor" in client().get("/seats").get_json()[0]
    monkeypatch.setenv("FEATURE_FLOOR", "false")
    assert "floor" not in client().get("/seats").get_json()[0]
