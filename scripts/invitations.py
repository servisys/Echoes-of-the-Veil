"""Generate private invites and atomically replace or revoke one seat on Linux."""
import argparse
import configparser
import fcntl
import hashlib
import os
from pathlib import Path
import re
import secrets
import tempfile


def replace(path, text):
    with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as f:
        try:
            f.write(text)
            f.flush()
            os.fsync(f.fileno())
            os.replace(f.name, path)
        finally:
            Path(f.name).unlink(missing_ok=True)


def validate_folder(folder):
    if Path(__file__).resolve().parents[1] in (folder, *folder.parents):
        raise ValueError("Choose a directory outside the game repository")


def make_invite(endpoint, seat):
    if not re.fullmatch(r'wss://[a-zA-Z0-9][a-zA-Z0-9.-]{0,252}:19347', endpoint):
        raise ValueError("Expected wss://hostname:19347")
    secret = secrets.token_hex(32)
    return f'{endpoint}#{seat}-{secret}\n', hashlib.sha256(secret.encode()).hexdigest()


def write_roster(folder, seats):
    lines = ['[seats]'] + [f'{i}="{seats[i]}"' for i in range(1, 5)]
    replace(folder/'roster.cfg', '\n'.join(lines)+'\n')


def generate(endpoint, folder):
    validate_folder(folder)
    invites = {i: make_invite(endpoint, i) for i in range(1, 5)}
    folder.mkdir(mode=0o700)
    for i, (invite, _) in invites.items():
        replace(folder/f'invite-{i}.txt', invite)
    write_roster(folder, {i: value[1] for i, value in invites.items()})


def update(folder, seat, endpoint):
    validate_folder(folder)
    if folder.stat().st_mode & 0o077:
        raise ValueError("The invitation directory must be private (mode 700)")
    with (folder/'.roster.lock').open('a') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        roster = configparser.ConfigParser(interpolation=None)
        roster.read(folder/'roster.cfg')
        if roster.sections() != ['seats'] or set(roster['seats']) != set('1234'):
            raise ValueError("Invalid roster structure")
        seats = {}
        for i in range(1, 5):
            match = re.fullmatch(r'"(disabled|[0-9a-f]{64})"', roster['seats'][str(i)])
            if not match or (match[1] != 'disabled' and match[1] in seats.values()):
                raise ValueError("Invalid roster entry")
            seats[i] = match[1]
        if endpoint:
            invitation, seats[seat] = make_invite(endpoint, seat)
            replace(folder/f'invite-{seat}.txt', invitation)
        else:
            seats[seat] = "disabled"
        write_roster(folder, seats)
        if not endpoint:
            replace(folder/f'invite-{seat}.txt', 'REVOKED\n')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('endpoint', nargs='?')
    parser.add_argument('directory', type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--renew', type=int, choices=range(1, 5))
    mode.add_argument('--revoke', type=int, choices=range(1, 5))
    args = parser.parse_args()
    folder = args.directory.expanduser().resolve()
    if args.revoke:
        if args.endpoint:
            parser.error("Use --revoke SEAT DIRECTORY")
        update(folder, args.revoke, None)
    elif not args.endpoint:
        parser.error("An endpoint is required to issue invitations")
    elif args.renew:
        update(folder, args.renew, args.endpoint)
    else:
        generate(args.endpoint, folder)
