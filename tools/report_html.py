#!/usr/bin/env python3
"""Render plain-text command output as a simple HTML page for a screenshot.
usage: report_html.py <title> <out.html> <file.txt> [<file.txt> ...]"""
import html
import sys

title, out, *files = sys.argv[1:]
parts = [f"<h2>{html.escape(title)}</h2>"]
for f in files:
    parts.append(f"<h3>{html.escape(f.split('/')[-1])}</h3><pre>{html.escape(open(f, encoding='utf-8', errors='replace').read())}</pre>")
open(out, "w", encoding="utf-8").write(
    "<html><body style='font-family:system-ui;margin:24px;background:#fff'>"
    "<style>pre{background:#f4f4f4;padding:12px;font-size:13px;white-space:pre-wrap}</style>"
    + "".join(parts) + "</body></html>")
