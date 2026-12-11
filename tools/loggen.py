#!/usr/bin/env python3
"""Sends a failed-login event to Splunk HEC every few seconds (local stand-in for real hosts)."""
import json
import os
import time
import urllib.request

URL = os.environ.get("HEC_URL", "http://splunk:8088/services/collector/event")
TOKEN = os.environ["HEC_TOKEN"]
INTERVAL = int(os.environ.get("INTERVAL", "10"))


def send(event):
    body = json.dumps({"event": event, "host": "jump-sim", "source": "loggen", "sourcetype": "linux_secure",
                       "index": "platform"}).encode()
    req = urllib.request.Request(URL, body, {"Authorization": f"Splunk {TOKEN}"})
    with urllib.request.urlopen(req, timeout=10) as resp:
        return resp.status


if __name__ == "__main__":
    while True:
        try:
            send("Failed password for invalid user admin from 203.0.113.9 port 4222 ssh2")
        except OSError as exc:
            print(json.dumps({"level": "warn", "msg": str(exc)}), flush=True)
        time.sleep(INTERVAL)
