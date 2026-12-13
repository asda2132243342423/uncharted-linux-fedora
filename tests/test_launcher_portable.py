"""Check Podman host folder selection without starting a container or a display."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


class PortableFolderTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.script = self.root / 'app/Play-Linux.sh'
        self.script.parent.mkdir()
        shutil.copy(Path(__file__).resolve().parents[1] / 'Play-Linux.sh', self.script)
        for name in ('Uncharted.sh', 'run.py', 'scripts', 'launcher', 'out/bb-probe', 'out/gpu/libbbgpu.so'):
            path = self.script.parent / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.touch()
        self.saved = self.root / 'config/uncharted-launcher/podman-game-dir'
        self.first = self.root / 'Drake & Co $1'
        self.second = self.root / 'Zweite Sammlung'
        for path in (self.first, self.second):
            path.mkdir()
            (path / 'eboot.bin').touch()
        self.stub('podman', 'if [ "$1" = run ]; then printf "%s\\n" "$@"; fi')
        self.stub('zenity', 'if [ "$1" = --error ]; then exit 0; fi\n'
                  'echo called >> "$HOME/picks"\nexitcode=${CANCEL:-0}\n'
                  'echo "$PICK"\nexit "$exitcode"')

    def stub(self, name, body):
        path = self.root / name
        path.write_text('#!/bin/sh\n' + body + '\n')
        path.chmod(0o700)

    def launch(self, *args, **env):
        return subprocess.run([self.script, *args], capture_output=True, text=True, timeout=10,
                              env=dict(HOME=str(self.root), PATH=f"{self.root}:/usr/bin:/bin",
                                       XDG_CONFIG_HOME=str(self.root / 'config'), DISPLAY=':99', **env))

    def test_remember_and_recover(self):
        for pick in (self.first, self.second):
            self.assertIn(f'{self.first}:/games/CUSA02320:ro', self.launch(PICK=str(pick)).stdout)
        self.assertEqual(self.saved.stat().st_mode & 0o777, 0o600)
        self.assertEqual((self.root / 'picks').read_text(), 'called\n')
        (self.first / 'eboot.bin').unlink()
        result = self.launch(PICK=str(self.second))
        self.assertIn(f'{self.second}:/games/CUSA02320:ro', result.stdout)
        self.assertEqual(self.saved.read_text().strip(), str(self.second))

    def test_change_and_override(self):
        self.launch(PICK=str(self.first))
        result = self.launch(BB_GAME_DIR=str(self.second))
        self.assertIn(f'{self.second}:/games/CUSA02320:ro', result.stdout)
        self.assertEqual(self.saved.read_text().strip(), str(self.first))
        result = self.launch('--choose-game', '--play', PICK=str(self.second))
        self.assertEqual(self.saved.read_text().strip(), str(self.second))
        self.assertNotIn('--choose-game', result.stdout)
        self.assertIn('--play', result.stdout)

    def test_invalid_or_cancelled_selection(self):
        self.launch(PICK=str(self.first))
        self.assertEqual(self.launch('--choose-game', CANCEL='1').returncode, 0)
        self.assertNotEqual(self.launch('--choose-game', PICK=str(self.root)).returncode, 0)
        self.assertEqual(self.saved.read_text().strip(), str(self.first))

    def test_no_picker_for_diagnostics(self):
        for option in ('--controller-info', '--vulkan-only'):
            self.assertIn(option, self.launch(option).stdout)
        self.assertFalse((self.root / 'picks').exists())
        self.assertFalse(self.saved.exists())
