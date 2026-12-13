# Runtime

Godot 4.7.2 Compatibility. world.tscn mounts world.gd on Borgo. valley.gd supplies deterministic obstacles, camera clipping and procedural scenery. path.gd owns solo progression and shared class damage rules. world.gd handles local combat, quest state, HUD and controls. The campaign writes bell.cfg via a sibling temporary file.

## Local cooperative sessions

An explicit launch mode installs party.gd at Borgo/Party before loading any solo state. One headless host owns all four seats. Clients request a seat, send actions reliably and update movement at 20 Hz. The host resolves identity from the sending peer and limits input to a finite horizontal unit vector. Movement expires after 350 ms. Simulation uses the physics tick, with snapshots at 20 Hz. Hosts persist classes, victories, oaths and prisms in party.cfg. Transient combat and party state reset on restart. The crypt lives in a separate coordinate range. Its hold timer advances only while distinct pads are occupied.

Use bash tests/party.sh with port 19347 free. It creates isolated Godot data, starts two clients against a loopback host, restarts the server and checks restored player data. The slot number is a local profile selector. Remote deployment would require authenticated identities, transport security, abuse controls, backups and load testing.

## Short interruptions

The loopback host creates a random 24-byte proof per seat. Only the assigned peer receives it, outside shared snapshots. A disconnect removes the player from simulation, clears movement and transient participation, and reserves the seat for 20 seconds. A returning client in the same process can reclaim its position, health, facing and cooldowns. Readiness, held lights and party leadership do not resume. After expiry or a server restart, joining an available seat restores only persisted progress at the village. This temporary reservation does not authenticate remote accounts.
