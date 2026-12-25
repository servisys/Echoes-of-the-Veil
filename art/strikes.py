"""Sounds of the fights, cut and layered from real recordings (all CC0).

No oscillators and no generated noise: every layer is a ready CC0 file, nearly
all recorded by somebody (Freesound, OpenGameArt), only trimmed, sped up or
slowed down, filtered and mixed. Kenney's impacts add weight and metal below. A
blow is one file with its layers already inside, so the phone plays one voice
instead of four.

    python3 art/strikes.py GSE CDOGS MOBS PI [START OF THE NAMES TO MAKE]

GSE    public/sounds of npm game-sound-effects 0.2.6
CDOGS  usr/share/games/cdogs-sdl of Debian cdogs-sdl-data 2.0.0+dfsg-1
MOBS   sounds of Debian minetest-mod-mobs-redo
PI     samples of Debian sonic-pi-samples
Needs numpy, scipy and ffmpeg. Sources and authors are in assets/ASSETS.md.
"""
import subprocess, sys
from pathlib import Path
import numpy as np
from scipy.signal import butter, sosfilt, resample

RATE = 44100
OUT = Path(__file__).resolve().parent.parent/"assets/sounds"
ROOT = dict(zip(("g", "c", "m", "p"), map(Path, sys.argv[1:5])))
ONLY = sys.argv[5] if len(sys.argv) > 5 else ""
cache = {}

def read(name):
    if name not in cache:
        root, path = name.split(":")
        raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(ROOT[root]/path), "-ac", "1", "-ar", str(RATE),
            "-f", "f32le", "-"], capture_output=True, check=True).stdout
        x = np.frombuffer(raw, np.float32).astype(float)
        cache[name] = x/np.abs(x).max()
    return cache[name]

def layer(name, gain=0., speed=1., at=0., cut=None, low=None, high=None, fade=.03):
    """cut: seconds of the source to keep. Without it silence before the onset goes."""
    x = read(name)
    if cut:
        x = x[int(cut[0]*RATE):int(cut[1]*RATE)]
    else:
        x = x[max(0, np.argmax(np.abs(x) > .06)-90):]
    if speed != 1.:
        x = resample(x, int(len(x)/speed))
    if high:
        x = sosfilt(butter(2, high, "high", fs=RATE, output="sos"), x)
    if low:
        x = sosfilt(butter(2, low, "low", fs=RATE, output="sos"), x)
    x = x/np.abs(x).max()
    n = min(len(x), int(fade*RATE))
    x[-n:] *= np.cos(np.linspace(0, np.pi/2, n))**2
    m = min(len(x), 60 if not cut else 440)
    x[:m] *= np.linspace(0, 1, m)
    return int(at*RATE), x*10**(gain/20)

def loudness(x):
    w = int(.05*RATE)
    return np.sqrt(np.convolve(x*x, np.ones(w)/w, "same").max())

def bake(name, layers, level=-13., air=.0):
    if not name.startswith(ONLY):
        return
    size = max(at+len(x) for at, x in layers)
    y = np.zeros(size+int(.25*RATE if air else 0))
    for at, x in layers:
        y[at:at+len(x)] += x
    if air:
        # A few early reflections from walls and ground, so it stands in a place.
        dry = y.copy()
        for ms, amount in ((17, .5), (29, -.38), (43, .3), (67, -.2), (101, .14), (149, -.09)):
            k = int(ms*RATE/1000)
            y[k:] += air*amount*sosfilt(butter(1, 4200, "low", fs=RATE, output="sos"), dry)[:-k]
    y = sosfilt(butter(2, 38, "high", fs=RATE, output="sos"), y)
    y *= 10**(level/20)/loudness(y)
    # Round the peaks off instead of clipping them.
    y = np.where(np.abs(y) > .6, np.sign(y)*(.6+.36*np.tanh((np.abs(y)-.6)/.36)), y)
    end = len(y)-np.argmax(np.abs(y[::-1]) > .0015)
    y = y[:end]
    n = min(len(y), int(.02*RATE))
    y[-n:] *= np.linspace(1, 0, n)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "1", "-i", "-",
        "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", "4",
        str(OUT/f"{name}.ogg")], input=y.astype(np.float32).tobytes(), check=True)

G, R, I = "g:opengameart/", "g:rpg-audio/", "g:impact-sounds/"
S = "c:sounds/"
SWASH, SWING = "p:perc_swash.flac", "m:mobs_swing.ogg"
SPLAT, TOOTH = "c:missions/Sand.cdogscpn/sounds/splat.ogg", "c:missions/Sand.cdogscpn/sounds/wurmtooth_flesh.ogg"
knife = lambda i: S+f"hits/knife_flesh/{i}.ogg"

# The weapon through the air.
whole = (0., .33)
bake("swing_0", [layer(SWASH, 0, 1.08, 0., whole), layer(R+"knifeSlice.mp3", -19, 1.3, .0, (.05, .4), high=2500)], -15)
bake("swing_1", [layer(SWASH, 0, .94, 0., whole)], -15)
bake("swing_2", [layer(SWASH, 0, .82, 0., whole), layer(SWING, -7, 1., .03, whole)], -15)
bake("swing_3", [layer(SWING, 0, .9, 0., whole), layer(SWASH, -2, .88, .02, whole)], -15)

# A blade into a body: the edge, the cut, the wet, the weight behind it.
wet = [G+f"squish-{i}.mp3" for i in (4, 3, 5, 4, 3)]
chop = [R+"chop.mp3", G+"chop_food-1.mp3", R+"chop.mp3", G+"chop_food-3.mp3", G+"wood_chop-5.mp3"]
for i in range(5):
    bake(f"flesh_{i}", [layer(knife((0, 2, 4, 6, 8)[i]), -9, .92, high=900, fade=.1),
        layer(chop[i], -11, .8+.05*i, .012, low=5200),
        layer(wet[i], -2, (.78, .7, .82, .7, .76)[i], .02, low=6500, fade=.08),
        layer(I+f"impactPunch_medium_00{i}.mp3", -4, .8, .008)], -13, .35)
# The deciding blow goes to the bone.
for i in range(3):
    bake(f"deep_{i}", [layer(knife((1, 5, 7)[i]), -9, .8, high=800, fade=.12),
        layer(SPLAT, -1, (.86, .78, .94)[i], .01, low=7000, fade=.2),
        layer(wet[i+1], -10, .62, .07, low=5000, fade=.1),
        layer(S+f"footsteps/bones/{(0, 3, 5)[i]}.ogg", -7, .55, .03, low=6000),
        layer(I+f"impactPunch_heavy_00{i}.mp3", -1, .9)], -12, .4)
# Mace and hammer: no edge, bones give way.
for i in range(3):
    bake(f"crush_{i}", [layer(I+f"impactPunch_heavy_00{i+2}.mp3", 0, .95),
        layer(G+"ground_slam-1.mp3", -7, (.9, 1.05, .8)[i], low=2500),
        layer((G+"twig_snap-1.mp3", S+"knuckles.ogg", G+"twig_snap-2.mp3")[i], -10, .62, .0 if i != 2 else .0, ((.10, .3), (.2, .4), (.38, .56))[i], low=6000),
        layer(wet[i], -5, .6, .03, low=4200, fade=.1)], -12, .4)
for i in range(2):
    bake(f"sever_{i}", [layer(TOOTH, 0, (.82, .72)[i], low=8000, fade=.15),
        layer(G+"twig_snap-2.mp3", -6, (.7, .6)[i], .03, (.36, .59), low=6500),
        layer(wet[i*2], -11, .6, .09, low=5000, fade=.1),
        layer(G+"splash-2.mp3", -9, .8, .16, low=5000, fade=.2),
        layer(I+f"impactPunch_heavy_00{i}.mp3", -3, .85)], -13, .35)
# Something liquid falls on the ground.
bake("gush_0", [layer(G+"splash-3.mp3", 0, .9, 0., (.45, 1.5), low=5500, fade=.6), layer(wet[1], -15, .55, .0, low=3500)], -17)
bake("gush_1", [layer(G+"splash-2.mp3", 0, .7, 0., low=5000, fade=.3), layer(G+"splash-1.mp3", -4, .75, .22, low=5000, fade=.3), layer(wet[3], -15, .5, .08, low=3500)], -17)

# Fists, shafts and hilts on cloth and leather.
for i in range(3):
    bake(f"blow_body_{i}", [layer(I+f"impactPunch_medium_00{i+1}.mp3", 0, .85),
        layer(R+"dropLeather.mp3", -3, (1., 1.15, .88)[i], 0., (.08, .42)),
        layer(G+"slap-1.mp3", -13, .7, low=4000),
        layer(R+f"cloth{i+1}.mp3", -14, 1.1, .02)], -10, .3)
# Steel on steel, and on armour.
MINING = [I+f"impactMining_00{i}.mp3" for i in range(5)]
clash = [[layer(MINING[2], 0, 1.2, high=250), layer(knife(6), -3, .6, 0., (.11, .245), high=700, fade=.12),
        layer(MINING[3], -4, .6, .012, high=300), layer(G+"hammer-5.mp3", -10, .9, high=600)],
    [layer(MINING[4], 0, .8, high=250), layer(knife(5), -6, .7, 0., (.05, .245), high=700, low=5000, fade=.12),
        layer(MINING[4], -4, .6, .012, high=300), layer(G+"lever-1.mp3", -10, .9, high=600)],
    [layer(MINING[3], 0, 1.05, high=250), layer(knife(4), -6, .6, 0., (.11, .245), high=700, low=8000, fade=.12),
        layer(MINING[0], -4, .6, .012, high=300)]]
for i in range(3):
    bake(f"parry_{i}", clash[i], -12, .3)
    bake(f"blow_metal_{i}", [layer(MINING[(4, 2, 3)[i]], 0, (.8, .75, .85)[i], low=6000),
        layer(knife((0, 7, 2)[i]), -8, .6, 0., (.05, .245), high=600, low=4500, fade=.12),
        layer(R+"dropLeather.mp3", -9, .9, .02, (.08, .42)),
        layer(I+f"impactPunch_heavy_00{i}.mp3", -2, 1.05)], -11, .3)
# A body goes down: knees, then the rest, with its clothes and buckles.
for i in range(3):
    bake(f"fall_{i}", [layer(I+f"impactPunch_heavy_00{i}.mp3", -4, 1.1),
        layer(R+"dropLeather.mp3", -2, (.8, .72, .88)[i], 0., (.06, .42)),
        layer(I+f"impactPunch_heavy_00{i+1}.mp3", 0, .8, (.17, .2, .14)[i]),
        layer(I+f"footstep_grass_00{i}.mp3", -9, .7, .18),
        layer(R+f"cloth{i+1}.mp3", -10, .8, .05), layer(R+"beltHandle1.mp3", -17, .9, .16)], -10, .35)
# A great blow meets the ground.
for i in range(3):
    bake(f"slam_{i}", [layer(I+f"impactPunch_heavy_00{i+1}.mp3", 0, .7),
        layer(G+f"ground_slam-{(1, 3, 1)[i]}.mp3", -3, (.75, .8, .62)[i], low=3500, fade=.1),
        layer(G+"ice-1.mp3", -7, (1.1, .95, 1.25)[i], .02, (.46, 1.1), low=3800, fade=.35),
        layer(S+f"footsteps/gravel/{i}.ogg", -9, .7, .09)], -11, .5)

# The Echo: something of glass breaks far down, and air rushes in.
shards = [G+"ground_slam-2.mp3", G+"ground_slam-4.mp3", G+"ice-3.mp3"]
for i in range(3):
    bake(f"echo_{i}", [layer(shards[i], 0, (.8, .85, .8)[i], 0., ((0, .44), (.05, .4), (.38, .97))[i], fade=.2),
        layer(I+f"impactGlass_heavy_00{i}.mp3", -10, .7)], -13, .8)
for i in range(2):
    bake(f"surge_{i}", [layer(G+"ice-2.mp3", 0, (.85, .7)[i], 0., (.45, 1.5), low=9000, fade=.5),
        layer(shards[i], -2, (.75, .65)[i], .02, low=8000, fade=.2),
        layer(G+"thunder-1.mp3", -3, 1.1, .03, (0., 1.1), low=(420, 340)[i], fade=.6),
        layer(G+"whoosh-1.mp3", -13, .7, 0., (0., 1.), low=5000, fade=.6),
        layer(SWASH, -9, .7, 0., whole)], -12, .6)

# Voices. The dead of the valley.
for i in range(4):
    bake(f"moan_{i}", [layer(S+f"chars/alert/zombie/{(0, 1, 3, 4)[i]}.ogg", 0, (.86, .8, .9, .84)[i], fade=.1)], -15, .5)
    bake(f"pain_{i}", [layer(S+f"chars/die/zombie/{(0, 1, 2, 3)[i]}.ogg", 0, (.9, .86, .94, 1.12)[i], fade=.1)], -14, .5)
for i in range(3):
    bake(f"dying_{i}", [layer((S+"chars/die/zombie/3.ogg", S+"chars/die/zombie/4.ogg", G+"zombie-3.mp3")[i], 0, (.78, .82, .8)[i], fade=.2)], -14, .6)
# The living.
for i in range(2):
    bake(f"man_pain_{i}", [layer((S+"chars/alert/man/0.ogg", "g:freesound/gasp-1.mp3")[i], 0, (.95, .9)[i], fade=.08)], -15, .4)
for i in range(3):
    bake(f"man_dying_{i}", [layer(S+f"chars/die/man/{(3, 6, 7)[i]}.ogg", 0, (.94, .92, .96)[i], fade=.15)], -14, .6)
for i in range(2):
    bake(f"woman_pain_{i}", [layer((S+"chars/die/woman/1.ogg", G+"breath-2.mp3")[i], 0, (.92, .85)[i], fade=.1)], -16, .5)
    bake(f"woman_dying_{i}", [layer(S+f"chars/die/woman/{(3, 4)[i]}.ogg", 0, .9, fade=.2)], -14, .7)
for i in range(2):
    bake(f"gasp_{i}", [layer(G+f"breath-{(2, 1)[i]}.mp3", 0, (.8, .85)[i], fade=.12)], -17, .7)
# Wolves.
for i in range(3):
    bake(f"growl_{i}", [layer(S+f"chars/alert/dog/{(0, 1, 3)[i]}.ogg", 0, (.72, .7, .62)[i], fade=.08)], -14, .5)
for i in range(2):
    bake(f"yelp_{i}", [layer((G+"dog-2.mp3", S+"chars/alert/dog/1.ogg")[i], 0, (.98, 1.12)[i], fade=.1)], -14, .5)
bake("howl_0", [layer("g:freesound/wolf_howl-2.mp3", 0, .97, 0., (0., 3.6), fade=1.2)], -11, .7)
# Great throats: grave digger, bell keeper, herald, king.
for i in range(3):
    bake(f"roar_{i}", [layer(G+f"roar-{(4, 5, 3)[i]}.mp3", 0, (.85, .8, .9)[i], 0., ((0, .81), (0, .76), (.1, 1.5))[i], fade=.2)], -13, .7)
bake("roar_dying_0", [layer(G+"roar-3.mp3", 0, .75, 0., (.1, 2.4), fade=1.)], -13, .8)
# A heart, for the thirst.
beat = layer(G+"heartbeat-2.mp3", 0, 1., 0., (.2, 1.42), fade=.1)[1]
bake("heart_0", [(0, beat), (int(1.25*RATE), beat)], -10)
