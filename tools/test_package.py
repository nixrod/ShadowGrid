"""Run with python3 -B tools/test_package.py from the repository root."""
from pathlib import Path
import tempfile
import unittest
from zipfile import ZipFile

from package import ROOT, build


class PackageTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.output = Path(temp.name)
        self.toc = (ROOT / 'ShadowGrid.toc').read_bytes()
        self.version = self.toc.split(b'## Version: ')[1].splitlines()[0].decode()

    def test_preview_differs_only_in_manifest_version(self):
        with ZipFile(build(self.output, tag='v' + self.version)) as stable:
            for suffix in ('alpha.7', 'beta.12'):
                with self.subTest(suffix=suffix):
                    version = f'{self.version}-{suffix}'
                    archive = build(self.output, preview=suffix)
                    self.assertEqual(archive.name, f'ShadowGrid-{version}.zip')
                    self.assertIn(version, (self.output / 'Changelog.md').read_text())
                    with ZipFile(archive) as preview:
                        self.assertEqual(preview.namelist(), stable.namelist())
                        for name in stable.namelist():
                            expected = stable.read(name)
                            if name == 'ShadowGrid/ShadowGrid.toc':
                                self.assertEqual(expected, self.toc)
                                expected = expected.replace(
                                    f'## Version: {self.version}'.encode(),
                                    f'## Version: {version}'.encode())
                            self.assertEqual(preview.read(name), expected)
        self.assertEqual((ROOT / 'ShadowGrid.toc').read_bytes(), self.toc)

    def test_invalid_channels_and_mixed_release_inputs(self):
        for suffix in ('release.1', 'alpha', 'beta.0', 'alpha.-1', '../../beta.1'):
            with self.subTest(suffix=suffix), self.assertRaises(SystemExit):
                build(self.output, preview=suffix)
        with self.assertRaises(SystemExit):
            build(self.output, tag='v' + self.version, preview='alpha.1')
        with self.assertRaises(SystemExit):
            build(self.output, tag='v' + self.version + '-beta.1')


if __name__ == '__main__':
    unittest.main()
