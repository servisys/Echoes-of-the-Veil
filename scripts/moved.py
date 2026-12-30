"""Leave a sign at the old address of the game, once it lives elsewhere.
Usage: moved.py SITE https://NEW.HOST/

SITE is a copy of what is published at the old address. Its page becomes
gioco.html, still playable, and index.html sends on whoever arrives; those who
have characters there may first take them along. Nothing else changes."""
from pathlib import Path
import re
import sys

site, address = Path(sys.argv[1]), sys.argv[2]
assert re.fullmatch(r'https://[a-z0-9.-]+/', address), address
page = site/'index.html'
if 'name="veil-moved"' not in page.read_text():
    page.rename(site/'gioco.html')
assert (site/'gioco.html').is_file()
sign = Path(__file__).with_name('moved.html').read_text()
assert sign.count('ADDRESS') == 3
page.write_text(sign.replace('ADDRESS', address))
