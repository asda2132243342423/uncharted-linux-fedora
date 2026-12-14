"""Run under Xvfb with python3 tests/linux_window.py."""
import sys
import tempfile
import tkinter as tk
from tkinter import filedialog, messagebox, ttk

from paths import ROOT
sys.path.insert(0, str(ROOT / 'launcher'))
import uncharted_launcher as launcher

with tempfile.TemporaryDirectory() as temp:
    launcher.CONFIG_FILE = launcher.Path(temp) / 'settings.json'
    root = tk.Tk()
    errors = []
    root.report_callback_exception = lambda *exc: errors.append(exc)
    app = launcher.Launcher(root, tk, ttk, filedialog, messagebox)
    for page in app.pages:
        app.show(page)
        root.update()
        assert app.pages[page].winfo_ismapped(), page
    app.show('play')
    root.update()
    assert len(app.cards) == 3
    app._card_hover('u2')
    image = app.card_images['u2'][1][False, True]
    app._card_hover(None)
    app._card_hover('u2')
    assert image is not None and image is app.card_images['u2'][1][False, True]
    app._card_hover(None)
    assert 'Linux' in root.title()
    banner_rows = []
    for item in app.hero.find_all():
        if app.hero.type(item) == 'text' and app.hero.itemcget(item, 'anchor') == 'sw':
            banner_rows.append(app.hero.bbox(item))
    assert len(banner_rows) == 3, banner_rows
    banner_rows.sort(key=lambda rect: rect[1])
    for upper, lower in zip(banner_rows, banner_rows[1:]):
        assert upper[3] <= lower[1], (upper, lower)
    brand = next(widget for widget in app.side.winfo_children()
                 if widget.winfo_class() == 'Label' and widget.cget('text') == 'UNCHARTED')
    assert brand.winfo_width() >= brand.winfo_reqwidth(), 'Sidebar title clipped'
    assert app.play_button.canvas.winfo_ismapped()
    assert app.stop_button.canvas.winfo_ismapped()
    assert root.winfo_width() <= root.winfo_screenwidth()
    assert root.winfo_height() <= root.winfo_screenheight()
    assert not errors, errors
    print('Opened', list(app.pages), root.geometry())
    if len(sys.argv) > 1:
        from PIL import ImageGrab
        ImageGrab.grab().crop((0, 0, root.winfo_width(), root.winfo_height())).save(sys.argv[1])
    root.destroy()
