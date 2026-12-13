# SPDX-License-Identifier: GPL-2.0-or-later
"""Capture launcher documentation on a dedicated Xvfb screen, with no game mounted."""
import sys
import tempfile
from pathlib import Path
import tkinter as tk
from tkinter import filedialog, messagebox, ttk

from PIL import ImageGrab

root_dir = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root_dir / 'launcher'))
import uncharted_launcher as launcher

if len(sys.argv) != 2 or not sys.argv[1].startswith(':'):
    raise SystemExit('Pass the dedicated Xvfb display, for example :92')
target = root_dir / 'docs' / 'linux'
target.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory() as temp:
    launcher.CONFIG_FILE = Path(temp) / 'settings.json'
    launcher.launcher_settings = lambda: dict(launcher.APP_DEFAULTS, ui_language='en')
    launcher.controller_probe_path = lambda: None
    root = tk.Tk(screenName=sys.argv[1])
    root.geometry('1200x870+0+0')
    app = launcher.Launcher(root, tk, ttk, filedialog, messagebox)
    root.geometry('1200x870+0+0')
    for page in ('play', 'display'):
        app.show(page)
        root.update()
        app._card_hover(None)
        root.update_idletasks()
        assert root.winfo_width() == 1200 and root.winfo_height() == 870
        ImageGrab.grab(bbox=(0, 0, 1200, 870), xdisplay=sys.argv[1]).save(target / (page + '.png'))
    root.destroy()
