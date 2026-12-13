"""Validate the exported Xcode inputs and clear the local placeholder before use."""
from pathlib import Path
import plistlib
import re

base = Path(__file__).resolve().parents[1] / "build" / "ios"
project = base / "Echoes.xcodeproj" / "project.pbxproj"
options = base / "Echoes" / "export_options.plist"
pbx = project.read_text()
assert "org.servisys.echoesoftheveil.dev" in pbx
assert "Echoes.pck" in pbx and (base / "Echoes.pck").stat().st_size > 0
for platform in ("ios-arm64", "ios-arm64_x86_64-simulator"):
    path = base / "Echoes.xcframework" / platform / "libgodot.a"
    assert path.stat().st_size > 0
for plist in [*base.rglob("*.plist"), base / "PrivacyInfo.xcprivacy"]:
    plistlib.loads(plist.read_bytes())
project.write_text(re.sub(r"^\s*(DevelopmentTeam|DEVELOPMENT_TEAM) = LOCAL_ONLY;$", "", pbx, flags=re.M))
data = plistlib.loads(options.read_bytes())
if data.get("teamID") == "LOCAL_ONLY":
    del data["teamID"]
    options.write_bytes(plistlib.dumps(data))
print("PASS Xcode project inputs, no compilation performed")
