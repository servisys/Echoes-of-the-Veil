"""Settings of the iPhone and iPad game, and a check of what Godot made of them.

ios-project.py before COPY ID NAME SITE VERSION SHORT BUILD   on a disposable copy
ios-project.py after  XCODE-FOLDER ID                         on the exported project
"""
from pathlib import Path
import plistlib
import re
import sys

TEAM = 'LOCAL_ONLY'

def before(copy, name_id, name, site, version, short, build):
    assert not (copy / '.git').exists(), 'Use a disposable copy'
    assert re.fullmatch(r'https?://[a-z0-9.:-]+', site)
    file = copy / 'project.godot'
    text = file.read_text()
    def put(section, line):
        nonlocal text
        key = line.split('=')[0] + '='
        text = ''.join(l for l in text.splitlines(True) if not l.startswith(key))
        assert text.count(f'[{section}]\n') == 1, section
        text = text.replace(f'[{section}]\n', f'[{section}]\n{line}\n')
    put('application', f'config/version="{version}"')
    put('application', f'config/account_site="{site}"')
    # The main scene stays world.tscn: no update in pieces, see ARCHITECTURE.
    put('application', 'boot_splash/image.ios="res://app/splash.png"')
    # Both ways of lying down.
    put('display', 'window/handheld/orientation=4')
    # 120 pictures a second would only heat the phone.
    put('display', 'window/ios/allow_high_refresh_rate=false')
    # As in the browser of the same phones.
    put('rendering', 'limits/opengl/max_lights_per_object.ios=4')
    put('rendering', 'driver/depth_prepass/enable.ios=false')
    put('rendering', 'environment/defaults/default_clear_color.ios=Color(0.0627, 0.0824, 0.1333, 1)')
    file.write_text(text)
    file = copy / 'export_presets.cfg'
    text = file.read_text()
    start = text.index('[preset.2.options]')
    end = text.index('\n[preset.3]')
    options = {
        'application/export_project_only': 'true', 'application/app_store_team_id': f'"{TEAM}"',
        'application/bundle_identifier': f'"{name_id}"', 'application/short_version': f'"{short}"', 'application/version': f'"{build}"',
        # Xcode signs for the store when it exports, not when it compiles.
        'application/code_sign_identity_release': '"Apple Development"',
        'application/min_ios_version': '"15.0"', 'application/targeted_device_family': '2', 'architectures/arm64': 'true',
        'storyboard/use_custom_bg_color': 'true', 'storyboard/custom_bg_color': 'Color(0.0627, 0.0824, 0.1333, 1)',
    }
    text = text[:start] + '[preset.2.options]\n' + ''.join(f'{k}={v}\n' for k, v in options.items()) + text[end:]
    file.write_text(text)
    (copy / 'build').mkdir(exist_ok=True)
    (copy / 'build' / 'ios-name').write_text(name)

def after(base, name_id):
    project = base / 'Echoes.xcodeproj' / 'project.pbxproj'
    pbx = project.read_text()
    assert f'PRODUCT_BUNDLE_IDENTIFIER = {name_id};' in pbx
    assert 'Echoes.pck' in pbx and (base / 'Echoes.pck').stat().st_size > 0
    for platform in ('ios-arm64', 'ios-arm64_x86_64-simulator'):
        assert (base / 'Echoes.xcframework' / platform / 'libgodot.a').stat().st_size > 0
    # The team is given on the Mac.
    pbx = re.sub(rf'^\s*(DevelopmentTeam|DEVELOPMENT_TEAM) = "?{TEAM}"?;\n', '', pbx, flags=re.M)
    assert TEAM not in pbx
    project.write_text(pbx)
    info = base / 'Echoes' / 'Echoes-Info.plist'
    data = plistlib.loads(info.read_bytes())
    data['CFBundleDisplayName'] = (base.parent / 'ios-name').read_text()
    data['CFBundleDevelopmentRegion'] = 'it'
    # The engine names the microphone, so Apple wants a reason; nobody is ever asked.
    data['NSMicrophoneUsageDescription'] = 'Il gioco non usa il microfono.'
    # Godot leaves these empty, and Apple refuses an empty reason. Nothing names them.
    for key in ('NSCameraUsageDescription', 'NSPhotoLibraryUsageDescription'):
        if not data.get(key):
            data.pop(key, None)
    for key in ('UISupportedInterfaceOrientations', 'UISupportedInterfaceOrientations~ipad'):
        assert set(data[key]) == {'UIInterfaceOrientationLandscapeLeft', 'UIInterfaceOrientationLandscapeRight'}, key
    assert data['UIFileSharingEnabled'] is False
    info.write_bytes(plistlib.dumps(data))
    # ios-mac.sh writes its own.
    (base / 'Echoes' / 'export_options.plist').unlink()
    for plist in [*base.rglob('*.plist'), base / 'PrivacyInfo.xcprivacy']:
        plistlib.loads(plist.read_bytes())
    print('PASS Xcode project inputs, no compilation performed')

{'before': lambda a: before(Path(a[0]), *a[1:]), 'after': lambda a: after(Path(a[0]), *a[1:])}[sys.argv[1]](sys.argv[2:])
