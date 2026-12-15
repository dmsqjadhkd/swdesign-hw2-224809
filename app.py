import os
from flask import Flask, jsonify

app = Flask(__name__)
VERSION = os.getenv("APP_VERSION", "dev")

SEATS = [
    {"id": "A1", "floor": 1, "available": True},
    {"id": "A2", "floor": 1, "available": False},
    {"id": "B1", "floor": 2, "available": True},
    {"id": "B2", "floor": 2, "available": True},
]

@app.get("/health")
def health():
    return jsonify(status="ok", version=VERSION)

@app.get("/seats")
def seats():
    return jsonify([{"id": s["id"]} for s in SEATS if s["available"]])
