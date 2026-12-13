#!/usr/bin/env bash
# Development certificate only. Never supply a store keystore to this script.
set -euo pipefail
cd "$(dirname "$0")/.."
signer="${APKSIGNER:-apksigner}"
key="${GODOT_DEBUG_KEYSTORE:-${XDG_DATA_HOME:-$HOME/.local/share}/godot/keystores/debug.keystore}"
godot --headless --export-release Android
"$signer" sign --ks "$key" --ks-pass pass:android --out build/Echoes-Android-dev.apk build/Echoes.apk
"$signer" verify --verbose build/Echoes-Android-dev.apk
python3 - <<'PY'
from zipfile import ZipFile
from pathlib import Path
with ZipFile('build/Echoes-Android-dev.apk') as apk:
    required = {'assets/project.binary', 'assets/world.tscn.remap', 'AndroidManifest.xml'}
    required.update('assets/'+script.name+'c' for script in Path('.').glob('*.gd'))
    required.update(f'lib/{abi}/libgodot_android.so' for abi in ('arm64-v8a','x86_64'))
    assert not (required-set(apk.namelist())), required-set(apk.namelist())
    assert apk.testzip() is None
    assert not any(name.startswith(('assets/tests/', 'assets/docs/')) for name in apk.namelist())
print('PASS APK contents')
PY
