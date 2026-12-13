"""Generate four private seat invitations and a verifier file outside the project."""
import hashlib
import pathlib
import re
import secrets
import sys

def generate(endpoint, folder):
    if not re.fullmatch(r'wss://[a-zA-Z0-9][a-zA-Z0-9.-]{0,252}:19347', endpoint):
        raise ValueError('Expected wss://hostname:19347')
    if pathlib.Path(__file__).resolve().parents[1] in (folder, *folder.parents):
        raise ValueError("Choose a new directory outside the game repository")
    folder.mkdir(mode=0o700)
    lines = ['[seats]']
    for seat in range(1, 5):
        secret = secrets.token_hex(32)
        lines.append(f'{seat}="{hashlib.sha256(secret.encode()).hexdigest()}"')
        (folder/f'invite-{seat}.txt').write_text(f'{endpoint}#{seat}-{secret}\n')
    (folder/'roster.cfg').write_text('\n'.join(lines)+'\n')

if __name__ == '__main__':
    generate(sys.argv[1],pathlib.Path(sys.argv[2]).expanduser().resolve())
