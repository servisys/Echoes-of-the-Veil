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
    if not re.fullmatch(r'wss://[a-zA-Z0-9][a-zA-Z0-9.-]{0,252}:(19347|443)(/[a-z0-9-]{1,40})?', endpoint):
        raise ValueError("Expected wss://hostname:19347, or :443 and a path behind a proxy")
    secret = secrets.token_hex(32)
    return f'{endpoint}#{seat}-{secret}\n', hashlib.sha256(secret.encode()).hexdigest()


def write_roster(folder, seats, profiles):
    lines = ['[seats]'] + [f'{i}="{seats[i]}"' for i in range(1, 5)]
    lines += ['', '[profiles]'] + [f'{i}={profiles[i]}' for i in range(1, 5)]
    replace(folder/'roster.cfg', '\n'.join(lines)+'\n')


def generate(endpoint, folder):
    validate_folder(folder)
    invites = {i: make_invite(endpoint, i) for i in range(1, 5)}
    folder.mkdir(mode=0o700)
    for i, (invite, _) in invites.items():
        replace(folder/f'invite-{i}.txt', invite)
    write_roster(folder, {i: value[1] for i, value in invites.items()}, {i: i for i in range(1, 5)})


def update(folder, seat, endpoint, profile=None):
    validate_folder(folder)
    if folder.stat().st_mode & 0o077:
        raise ValueError("The invitation directory must be private (mode 700)")
    with (folder/'.roster.lock').open('a') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        roster = configparser.ConfigParser(interpolation=None)
        roster.read(folder/'roster.cfg')
        if set(roster.sections()) not in ({'seats'}, {'seats', 'profiles'}) or set(roster['seats']) != set('1234'):
            raise ValueError("Invalid roster structure")
        profiles = {i: i for i in range(1, 5)}
        if 'profiles' in roster:
            if set(roster['profiles']) != set('1234'):
                raise ValueError("Incomplete profile mapping")
            for i in profiles:
                value = roster['profiles'][str(i)]
                if not re.fullmatch(r'[1-9][0-9]{0,8}', value):
                    raise ValueError("Invalid profile number")
                profiles[i] = int(value)
            if len(set(profiles.values())) != 4:
                raise ValueError("Repeated profile number")
        if profile is not None:
            if not endpoint or not 1 <= profile <= 999999999 or profile in profiles.values():
                raise ValueError("Choose an unassigned profile from 1 to 999999999")
            profiles[seat] = profile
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
        write_roster(folder, seats, profiles)
        if not endpoint:
            replace(folder/f'invite-{seat}.txt', 'REVOKED\n')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('endpoint', nargs='?')
    parser.add_argument('directory', type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--renew', type=int, choices=range(1, 5))
    mode.add_argument('--revoke', type=int, choices=range(1, 5))
    mode.add_argument('--assign', type=int, nargs=2, metavar=('SEAT', 'PROFILE'))
    args = parser.parse_args()
    folder = args.directory.expanduser().resolve()
    if args.revoke:
        if args.endpoint:
            parser.error("Use --revoke SEAT DIRECTORY")
        update(folder, args.revoke, None)
    elif not args.endpoint:
        parser.error("An endpoint is required to issue invitations")
    elif args.assign:
        seat, profile = args.assign
        if seat not in range(1, 5):
            parser.error("Choose seat 1 to 4")
        update(folder, seat, args.endpoint, profile)
    elif args.renew:
        update(folder, args.renew, args.endpoint)
    else:
        generate(args.endpoint, folder)
