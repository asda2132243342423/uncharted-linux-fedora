# SPDX-License-Identifier: GPL-2.0-or-later
import os
from pathlib import Path
import signal
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

from paths import ROOT
sys.path.insert(0, str(ROOT / 'launcher'))
sys.path.insert(0, str(ROOT))
import linux_desktop
import uncharted_launcher as launcher
import run


@unittest.skipUnless(sys.platform.startswith('linux'), 'Linux launcher')
class LinuxLauncherTests(unittest.TestCase):
    def test_render_sizes(self):
        for height, size in [('720', '1280x720'), ('900', '1600x900'), ('1080', '')]:
            self.assertIn(height, dict(launcher.RENDER_HEIGHTS))
            self.assertEqual(launcher.game_resolution({'render_height': height}), size)

    def test_linux_metadata(self):
        with mock.patch('content_profile.prepare') as profile, mock.patch('trophies.prepare') as trophies:
            env = {'BB_LANGUAGE': '4', 'BB_GAME_DIR_U2': '/game'}
            run.prepare_metadata(Path('/game'), Path('/out'), 'u2', env)
            profile.assert_called_once_with(Path('/game'), Path('/out'), 'full')
            trophies.assert_called_once_with(Path('/game'), 'u2', Path('/out/trophy'), 4, True)

    def test_stop_process_group(self):
        with subprocess.Popen(['sleep', '30'], start_new_session=True) as process:
            try:
                self.assertTrue(launcher.LinuxJob(process).terminate())
                self.assertEqual(process.wait(timeout=2), -signal.SIGTERM)
            finally:
                process.kill()

    def test_desktop_shortcut(self):
        with tempfile.TemporaryDirectory() as temp, mock.patch.dict(os.environ, HOME=temp, PATH=''):
            entry = linux_desktop.create_entry({'shortcut_name': 'Test\nExec=invalid'}, ROOT, Path(temp))
            self.assertTrue(os.access(entry, os.X_OK))
            lines = entry.read_text().splitlines()
            self.assertIn(f'Exec="{ROOT}/Uncharted.sh"', lines)
            self.assertNotIn('Exec=invalid', lines)
            self.assertTrue((Path(temp) / 'shortcut.png').is_file())

    def test_native_switch_and_restart(self):
        with tempfile.TemporaryDirectory(prefix='Linux port ') as temp:
            folder = Path(temp)
            out = folder / 'out'
            out.mkdir()
            for exe in run.EXECUTABLES.values():
                (folder / exe).touch()
            probe = out / 'bb-probe'
            probe.write_text("""#!/usr/bin/env python3
import os
from pathlib import Path
log = Path('calls')
with log.open('a') as f:
    print(os.environ['BB_EXE'], os.environ.get('BB_GPU_MERGE', 'default'), file=f)
stage = len(log.read_text().splitlines())
if stage in (1, 3):
    number = 2 if stage == 1 else 3
    Path(os.environ['BB_LOADEXEC_FILE']).write_text(f'/app0/big{number}-ps4_Shipping.elf\\n')
    raise SystemExit(101)
raise SystemExit(102 if stage == 2 else 17)
""")
            probe.chmod(0o755)
            with mock.patch.dict(os.environ, {'BB_GAME_DIR': temp, 'PATH': os.environ['PATH']}, clear=True), \
                    mock.patch.object(run, 'PORT', folder), mock.patch.object(run, 'prepare'), \
                    mock.patch.object(run, 'prepare_metadata', return_value=None), mock.patch.object(run.cheats, 'build', return_value=None), \
                    mock.patch.object(sys, 'argv', ['run.py']), mock.patch.object(launcher, 'PORT_DIR', folder):
                self.assertEqual(launcher.controller_probe_path(), probe)
                previous = Path.cwd()
                try:
                    self.assertEqual(run.main(), 17)
                finally:
                    os.chdir(previous)
            self.assertEqual((folder / 'calls').read_text().splitlines(),
                             [f'{run.EXECUTABLES[key]} {mode}' for key, mode in
                              [('u1', '0'), ('u2', '0'), ('u2', '0'), ('u3', 'default')]])
