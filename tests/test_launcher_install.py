"""Install a stand-in AppImage into a private data directory."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


class MenuInstallTest(unittest.TestCase):
    def test_install_and_update(self):
        source = Path(__file__).resolve().parents[1] / 'packaging/linux'
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp)
            app = path / 'download.AppImage'
            data = path / 'user data'
            env = dict(os.environ, XDG_DATA_HOME=str(data), APPIMAGE=str(app))
            installed = data / 'uncharted-linux/Uncharted.AppImage'
            desktop = data / 'applications/uncharted-linux.desktop'
            save = data / 'uncharted-native/user/save'
            save.parent.mkdir(parents=True)
            save.write_text('existing')
            for version in ('one', 'two'):
                app.write_text(version)
                subprocess.run([source / 'AppRun', '--install'], env=env, check=True, capture_output=True)
                self.assertEqual(installed.read_text(), version)
                self.assertTrue(os.access(installed, os.X_OK))
                self.assertEqual(save.read_text(), 'existing')
                entry = desktop.read_text()
                self.assertIn(f'Exec="{installed}" --appimage-extract-and-run\n', entry)
                self.assertIn('--choose-game', entry)
                if shutil.which('desktop-file-validate'):
                    subprocess.run(['desktop-file-validate', desktop], check=True)
