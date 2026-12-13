"""Synthetic transaction tests. From repo root: python tests/test_transaction.py.

Requires Python 3 and PowerShell 7 (pwsh on PATH, PWSH env, or --pwsh).
Only copies in a temporary directory bypass the WinForms folder picker.
"""
import argparse
import os
from pathlib import Path
import struct
import subprocess
import tempfile
import zipfile
import zlib

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--pwsh", default=os.environ.get("PWSH", "pwsh"), help="PowerShell 7 executable")
parser.add_argument("--script", type=Path, default=Path(__file__).resolve().parents[1] / "Manga_compressor" / "Manga_compressor-logic.ps1", help="script under test")
args = parser.parse_args()
pwsh = args.pwsh
source = args.script.resolve()
success_messages = ("All archives were created successfully!", "Все архивы успешно созданы!", "Created:", "Готово:")
existing_name = 'Manga-tom-1.cbz'
protected = 'Keep.cbz'
race_bytes = b'external export appeared after output path was reserved'

def png(red):
    def chunk(tag, data):
        return struct.pack('>I', len(data)) + tag + data + struct.pack('>I', zlib.crc32(tag + data))
    return (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', 1, 1, 8, 2, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress(bytes([0, red, 0, 0])))
            + chunk(b'IEND', b''))
pages = [png(x) for x in (11, 22, 33)]

def fixture(root):
    root.mkdir()
    with zipfile.ZipFile(root / 'Vol. 1 chapter 1.cbz', 'w') as archive:
        archive.writestr('page10.png', pages[1])
        archive.writestr('page2.png', pages[0])
    folder = root / 'Vol. 2 chapter 2'
    folder.mkdir()
    (folder / '1.png').write_bytes(pages[2])
    directory = root / 'CBZ_Export'
    directory.mkdir()
    for name in (existing_name, protected):
        with zipfile.ZipFile(directory / name, 'w') as archive:
            archive.writestr('keep.png', pages[0])
    return directory

def names(directory):
    return {p.name for p in directory.iterdir()}

def source_contents(root):
    return {p.name: p.read_bytes() for p in (root / 'Vol. 1 chapter 1.cbz', root / 'Vol. 2 chapter 2/1.png')}

def expect_album(path, payload):
    with zipfile.ZipFile(path) as archive:
        expected = [f'{idx:07}.png' for idx in range(1, len(payload) + 1)]
        assert archive.namelist() == expected, archive.namelist()
        assert [archive.read(name) for name in expected] == payload
        assert archive.testzip() is None

def run(root, test_copy, mode):
    env = dict(os.environ, MANGA_TEST_ROOT=str(root), TERM='dumb', NO_COLOR='1')
    result = subprocess.run([pwsh, '-NoProfile', '-File', test_copy], input=f'{mode}\nManga\n\n',
                            capture_output=True, encoding='utf-8', errors='replace', timeout=30, env=env)
    return result.returncode, result.stdout + result.stderr

def once(content, old, new):
    assert content.count(old) == 1, old
    return content.replace(old, new)

def harness(path, tmp, name, fault=None):
    text = once(path.read_text(encoding='utf-8'), '    $root = Select-MangaFolder', '    $root = $env:MANGA_TEST_ROOT')
    if fault == 'write':
        anchor = '                    $inputStream.CopyTo($pageOutputStream)'
        text = once(text, anchor,
                    '                    if ($completed -eq 0 -and $Chapters[0].Volume -eq 2) { throw [System.IO.IOException]::new("Synthetic second volume I/O failure") }\n' + anchor)
    elif fault == 'publish':
        anchor = '            [System.IO.File]::Move($stagedJob.StagedPath, $stagedJob.OutputPath)'
        text = once(text, anchor,
                    '            if ($stagedJob.OutputPath.EndsWith("-tom-2.cbz")) { [System.IO.File]::WriteAllText($stagedJob.OutputPath, "' + race_bytes.decode() + '") }\n' + anchor)
    outfile = tmp / name
    outfile.write_text(text, encoding='utf-8')
    return outfile

parse = """$t = $null; $e = $null; [void][System.Management.Automation.Language.Parser]::ParseFile($env:PS_TEST_FILE, [ref]$t, [ref]$e); if ($e.Count) { $e | Out-String | Write-Error; exit 1 }"""
subprocess.run([pwsh, '-NoProfile', '-Command', parse], env=dict(os.environ, PS_TEST_FILE=str(source)),
               timeout=30, check=True)
print('PASS: unchanged candidate file parsed by PowerShell')
with tempfile.TemporaryDirectory() as temp:
    tmp = Path(temp)
    candidate = harness(source, tmp, 'candidate.ps1')
    good = tmp / 'good'
    directory = fixture(good)
    expected = names(directory)
    existing = {p.name: p.read_bytes() for p in directory.iterdir()}
    inputs = source_contents(good)
    code, output = run(good, candidate, 1)
    assert code == 0, output
    expect_album(directory / 'Manga.cbz', pages)
    code, output = run(good, candidate, 2)
    assert code == 0, output
    expect_album(directory / 'Manga-tom-1_2.cbz', pages[:2])
    expect_album(directory / 'Manga-tom-2.cbz', pages[2:])
    assert names(directory) == expected | {'Manga.cbz','Manga-tom-1_2.cbz','Manga-tom-2.cbz'}
    assert all((directory / k).read_bytes() == v for k,v in existing.items()) and source_contents(good) == inputs
    print('PASS: healthy merge/split, natural order, unique names, existing exports and inputs unchanged')

    bad_after = tmp / 'bad_after'
    directory = fixture(bad_after)
    existing = {p.name: p.read_bytes() for p in directory.iterdir()}
    inputs = source_contents(bad_after)
    write_fault = harness(source, tmp, 'candidate-write-fault.ps1', 'write')
    code, output = run(bad_after, write_fault, 2)
    assert code == 1 and 'Synthetic second volume I/O failure' in output and not any(message in output for message in success_messages), output
    assert names(directory) == set(existing), names(directory)
    assert all((directory / k).read_bytes() == v for k,v in existing.items()) and source_contents(bad_after) == inputs
    print('PASS: later-volume write failure leaves no new files or staging directory and preserves exports/inputs')

    raced = tmp / 'raced'
    directory = fixture(raced)
    existing = {p.name: p.read_bytes() for p in directory.iterdir()}
    inputs = source_contents(raced)
    publish_fault = harness(source, tmp, 'candidate-publish-fault.ps1', 'publish')
    code, output = run(raced, publish_fault, 2)
    assert code == 1 and not any(message in output for message in success_messages), output
    assert names(directory) == set(existing) | {'Manga-tom-2.cbz'}, names(directory)
    assert (directory / 'Manga-tom-2.cbz').read_bytes() == race_bytes
    assert all((directory / k).read_bytes() == v for k,v in existing.items()) and source_contents(raced) == inputs
    print('PASS: late destination collision rolls back earlier move, preserves competing file and existing exports/inputs')
