#!/usr/bin/env python3

from flask import Flask, request, jsonify
from datetime import datetime
import logging

app = Flask(__name__)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s"
)

@app.route("/health", methods=["GET"])
def health():
    return jsonify({
        "status": "healthy",
        "service": "alert-receiver"
    }), 200


@app.route("/alerts", methods=["POST"])
def receive_alerts():
    data = request.get_json(silent=True) or {}

    for alert in data.get("alerts", []):
        name = alert.get("labels", {}).get("alertname", "Unknown")
        status = alert.get("status", "unknown")
        severity = alert.get("labels", {}).get("severity", "unknown")
        summary = alert.get("annotations", {}).get("summary", "")

        logging.warning(
            "ALERT | Name=%s | Status=%s | Severity=%s | Summary=%s",
            name,
            status,
            severity,
            summary
        )

    return jsonify({
        "received": True,
        "timestamp": datetime.now().isoformat()
    }), 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001)
