# SPDX-License-Identifier: GPL-2.0-or-later
"""Linux desktop integration for the collection launcher."""
from pathlib import Path
import shutil
import subprocess


def create_entry(settings, port, config):
    from PIL import Image
    desktop = Path.home() / 'Desktop'
    if shutil.which('xdg-user-dir'):
        location = subprocess.check_output(['xdg-user-dir', 'DESKTOP'], text=True).strip()
        if Path(location).is_absolute():
            desktop = Path(location)
    desktop.mkdir(parents=True, exist_ok=True)
    config.mkdir(parents=True, exist_ok=True)
    icon = config / 'shortcut.png'
    with Image.open(settings.get('shortcut_icon') or port / 'launcher/uncharted.ico') as image:
        image.thumbnail((256, 256))
        image.save(icon)
    name = ' '.join(settings['shortcut_name'].splitlines()).strip() or 'Uncharted'
    command = str(port / 'Uncharted.sh')
    if any(c in command + str(icon) for c in '\n\r'):
        raise ValueError('The installation path contains a line break.')
    command = ''.join(('\\' + ch if ch in '\\`"$' else ch) for ch in command).replace('%', '%%')
    entry = desktop / 'uncharted-linux.desktop'
    def escape(value):
        return str(value).replace('\\', '\\\\')
    entry.write_text(f'[Desktop Entry]\nType=Application\nName={escape(name)}\n'
                     f'Exec="{escape(command)}"\nIcon={escape(icon)}\nCategories=Game;\n', encoding='utf-8')
    entry.chmod(0o755)
    return entry
