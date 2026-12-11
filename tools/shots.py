#!/usr/bin/env python3
"""Headless screenshots with Playwright (runs inside the Playwright container).
usage: shots.py <kind> <out.png> [args...]
  html    <out> <file.html>              render a local HTML file
  argocd  <out> <base-url> <password>    ArgoCD applications page
  splunk  <out> <base-url> <password> <search>   Splunk search results
  url     <out> <url>                    public page
"""
import sys
import urllib.parse

from playwright.sync_api import sync_playwright


def main():
    kind, out, *args = sys.argv[1:]
    with sync_playwright() as p:
        browser = p.chromium.launch()
        ctx = browser.new_context(viewport={"width": 1440, "height": 900}, ignore_https_errors=True)
        page = ctx.new_page()
        if kind == "html":
            page.goto("file:///repo/" + args[0])
        elif kind == "url":
            page.goto(args[0], wait_until="networkidle")
        elif kind == "argocd":
            base, pw = args
            page.goto(base + "/login", wait_until="networkidle")
            page.wait_for_timeout(6000)
            inputs = page.locator("input")
            inputs.nth(0).fill("admin")
            inputs.nth(1).fill(pw)
            page.keyboard.press("Enter")
            page.wait_for_timeout(8000)
            page.goto(base + "/applications", wait_until="domcontentloaded")
            page.wait_for_timeout(8000)
        elif kind == "splunk":
            base, pw, search = args
            page.goto(base + "/en-US/account/login", wait_until="networkidle")
            page.fill('input[name="username"]', "admin")
            page.fill('input[name="password"]', pw)
            page.keyboard.press("Enter")
            page.wait_for_timeout(5000)
            q = urllib.parse.quote(search)
            page.goto(f"{base}/en-US/app/lz_platform/search?q={q}&earliest=-24h&latest=now", wait_until="domcontentloaded")
            page.wait_for_timeout(20000)
            btn = page.get_by_text("Got it", exact=False)
            if btn.count():
                btn.first.click(timeout=5000)
            page.wait_for_timeout(2000)
        page.screenshot(path=out)
        browser.close()


if __name__ == "__main__":
    main()
