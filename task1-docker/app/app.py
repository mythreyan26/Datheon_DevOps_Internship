"""A tiny visit-counter API used for the Datheon DevOps internship.

It talks to two things so we have a real "full stack" to containerize:
  * Redis      -> a fast counter
  * PostgreSQL -> a permanent record of every visit
"""
import os

import pg8000.native
import redis
from flask import Flask, jsonify


def get_redis():
    return redis.Redis(
        host=os.getenv("REDIS_HOST", "localhost"),
        port=int(os.getenv("REDIS_PORT", "6379")),
        decode_responses=True,
        socket_connect_timeout=2,
    )


def get_db():
    return pg8000.native.Connection(
        user=os.getenv("DB_USER", "postgres"),
        password=os.getenv("DB_PASSWORD", "postgres"),
        host=os.getenv("DB_HOST", "localhost"),
        port=int(os.getenv("DB_PORT", "5432")),
        database=os.getenv("DB_NAME", "postgres"),
        timeout=3,
    )


def create_app():
    app = Flask(__name__)

    @app.get("/")
    def home():
        return jsonify(
            message="Hello from the Datheon DevOps internship API",
            endpoints=["/health", "/ready", "/visit"],
        )

    @app.get("/health")
    def health():
        # "Is the app itself alive?" - used by the Docker HEALTHCHECK.
        return jsonify(status="ok")

    @app.get("/ready")
    def ready():
        # "Can the app reach Redis and Postgres?"
        problems = {}
        try:
            get_redis().ping()
        except Exception as err:
            problems["redis"] = type(err).__name__
        try:
            conn = get_db()
            conn.run("SELECT 1")
            conn.close()
        except Exception as err:
            problems["database"] = type(err).__name__
        if problems:
            return jsonify(status="not ready", problems=problems), 503
        return jsonify(status="ready")

    @app.route("/visit", methods=["GET", "POST"])
    def visit():
        try:
            quick_count = get_redis().incr("visits")
            conn = get_db()
            try:
                conn.run(
                    "CREATE TABLE IF NOT EXISTS visits ("
                    "id SERIAL PRIMARY KEY, visited_at TIMESTAMP DEFAULT NOW())"
                )
                conn.run("INSERT INTO visits DEFAULT VALUES")
                saved_total = conn.run("SELECT COUNT(*) FROM visits")[0][0]
            finally:
                conn.close()
        except Exception as err:
            return jsonify(error="backend unavailable", detail=type(err).__name__), 503
        return jsonify(redis_counter=quick_count, database_total=saved_total)

    return app


app = create_app()
