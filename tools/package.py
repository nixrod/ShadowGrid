"""Build the install ZIP and matching CurseForge changelog without network access."""
from pathlib import Path
import argparse
import re
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def build(output, tag=None, preview=None):
    toc = (ROOT / 'ShadowGrid.toc').read_text(encoding='utf-8')
    version = re.search(r'^## Version: (\d+\.\d+\.\d+)$', toc, re.M)[1]
    if tag and tag != 'v' + version:
        raise SystemExit(f'{tag} does not match ShadowGrid.toc version {version}')
    changes = (ROOT / 'CHANGELOG.md').read_text(encoding='utf-8').split('\n## ')[1]
    heading, _, notes = changes.partition('\n')
    if heading != version or not notes.strip():
        raise SystemExit('Add a changelog entry for ' + version)

    files = ['ShadowGrid.toc', 'Bindings.xml', 'README.txt', 'LICENSE']
    files += [line.strip() for line in toc.splitlines() if line.strip() and not line.startswith('#')]
    if len(files) != len(set(files)) or any(Path(f).name != f or not (ROOT / f).is_file() for f in files):
        raise SystemExit('Expected unique addon files in the repository root')
    contents = {name: (ROOT / name).read_bytes() for name in files}
    if preview:
        if tag or not re.fullmatch(r'(alpha|beta)\.[1-9][0-9]*', preview):
            raise SystemExit('Use alpha.N or beta.N without a release tag')
        # Only the manifest changes. All Lua and bindings match a stable build of this commit.
        version = f'{version}-{preview}'
        contents['ShadowGrid.toc'] = re.sub(
            r'^## Version: .*$', f'## Version: {version}', toc, flags=re.M
        ).encode('utf-8')
        notes = f'**ShadowGrid {version}** — Test build for feedback.\n\n' + notes.strip()

    output.mkdir(parents=True, exist_ok=True)
    archive = output / f'ShadowGrid-{version}.zip'
    with zipfile.ZipFile(archive, 'w') as package:
        for name in files:
            entry = zipfile.ZipInfo('ShadowGrid/' + name)
            entry.external_attr = 0o100644 << 16
            package.writestr(entry, contents[name], zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(archive) as check:
        if check.testzip() or any(check.read('ShadowGrid/' + name) != contents[name] for name in files):
            raise SystemExit('Failed to verify ZIP contents')
    (output / 'Changelog.md').write_text(notes.strip() + '\n', encoding='utf-8')
    return archive


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=ROOT / 'dist')
    parser.add_argument('--tag', help='Require an exact match to the release tag')
    parser.add_argument('--preview', help='Stamp a test build, e.g. alpha.12 or beta.3')
    args = parser.parse_args()
    print(build(args.output, args.tag, args.preview))
