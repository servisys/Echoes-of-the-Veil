2026-12-13 • Godot 4.7.2 stable, Linux headless. tests/journey.gd PASS for both bell endings crossed with both ferry fates, incorrect puzzle reset, combat, spirit discovery, inventory, talents, reload and reward idempotence. Test relocates hero between encounters. Web release export succeeded.

Chromium WebGL software rendering, 844×390 touch emulation at 8ba5bc9. Verified village and opening Patto by tap. Subsequent build adds a camera-relative waypoint and interaction sound. Re-exported Web and checked ZIP integrity. Both journey and traversal pass after changes. Traversal simulates 60 Hz joystick movement and action inputs through three enemies and across the bridge without teleportation. No physical mobile device tests yet.

bash tests/party.sh starts one loopback server and two headless Godot clients in a fresh XDG_DATA_HOME. First run caught slot one spawning outside Mira range. Moved spawn north. Both clients then passed class selection, readiness, rally, movement, Sentinel damage and shared credit. Both restored job and victory on a fresh host process. Solo journey and traversal passed again.

Extended tests/party.sh through the abbey oath, crypt entry, all three simultaneous pad pairs, reward, exit and restart. Both native clients passed including persistent prisms. Web release export passed with party.gd and crypt assets.
Chromium 680×340 emulated touch joined slot 1 via HTTP fragment #1, rendered the group HUD, and saved job=0 on the local host after a tap on Classe.
