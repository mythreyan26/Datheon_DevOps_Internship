"""Unit tests. Redis and Postgres are replaced with tiny fakes,
so these tests run anywhere (including GitHub Actions) with no services."""
import app as app_module


class FakeRedis:
    def __init__(self):
        self.count = 0

    def incr(self, key):
        self.count += 1
        return self.count

    def ping(self):
        return True


class FakeConn:
    def run(self, sql):
        if sql.startswith("SELECT COUNT"):
            return [[7]]
        return []

    def close(self):
        pass


class BrokenRedis:
    def incr(self, key):
        raise ConnectionError("redis is down")

    def ping(self):
        raise ConnectionError("redis is down")


def make_client(monkeypatch, cache=None, db=None):
    fake_cache = cache or FakeRedis()
    fake_db = db or FakeConn()
    monkeypatch.setattr(app_module, "get_redis", lambda: fake_cache)
    monkeypatch.setattr(app_module, "get_db", lambda: fake_db)
    return app_module.create_app().test_client()


def test_home(monkeypatch):
    res = make_client(monkeypatch).get("/")
    assert res.status_code == 200
    assert "Datheon" in res.get_json()["message"]


def test_health(monkeypatch):
    res = make_client(monkeypatch).get("/health")
    assert res.status_code == 200
    assert res.get_json() == {"status": "ok"}


def test_ready_ok(monkeypatch):
    assert make_client(monkeypatch).get("/ready").status_code == 200


def test_ready_fails_when_redis_down(monkeypatch):
    res = make_client(monkeypatch, cache=BrokenRedis()).get("/ready")
    assert res.status_code == 503
    assert "redis" in res.get_json()["problems"]


def test_visit_counts(monkeypatch):
    client = make_client(monkeypatch)
    client.get("/visit")
    data = client.post("/visit").get_json()
    assert data["redis_counter"] == 2
    assert data["database_total"] == 7


def test_visit_when_backend_down(monkeypatch):
    res = make_client(monkeypatch, cache=BrokenRedis()).get("/visit")
    assert res.status_code == 503
