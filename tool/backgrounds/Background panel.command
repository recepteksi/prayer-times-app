#!/usr/bin/env bash
# Double-click in Finder: opens the background photo panel in the browser.
cd "$(dirname "$0")/../.." && exec python3 tool/backgrounds/panel.py
