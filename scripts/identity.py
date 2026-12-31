#!/usr/bin/env python3
"""Compares the lines written by tests/identity.gd: python3 scripts/identity.py log...

Says how far each pair of classes (or of ways of living, with --specs) is from
one another, and how often a fight is recognised by its numbers alone, when the
fight itself is left out of what has been learnt."""
import sys, math, collections
specs = "--specs" in sys.argv
rows = []
for path in [a for a in sys.argv[1:] if not a.startswith("--")]:
    for l in open(path, encoding="utf8"):
        if l.startswith("ID|"):
            _, who, spec, row, seed, won, time, v = l.strip().split("|")
            rows.append((who + (":" + spec if specs else ""), row, seed, won, float(time), [float(x) for x in v.split()]))
names = ["azioni","fuori_pausa","lancio","cammina","distanza","arma","compagnia","tempo","pagata","evitata","creature","segni","risposta","ripete","tasti","risorsa","scatto","bersagli","alle_spalle","attesa","sale_scende"]
n = len(rows[0][5])
mean = [sum(r[5][i] for r in rows)/len(rows) for i in range(n)]
dev = [max(.05, math.sqrt(sum((r[5][i]-mean[i])**2 for r in rows)/len(rows))) for i in range(n)]
# Different duels ask for different things: compared within the same one.
def norm(v): return [(v[i]-mean[i])/dev[i] for i in range(n)]
groups = collections.defaultdict(list)
for r in rows: groups[(r[0], r[1])].append((r[2], norm(r[5])))
def centre(l): return [sum(v[i] for v in l)/len(l) for i in range(n)]
def dist(a, b): return math.sqrt(sum((x-y)**2 for x, y in zip(a, b))/n)
whos = sorted({r[0] for r in rows}); rounds = sorted({r[1] for r in rows})
good = tot = 0; wrong = collections.Counter()
for who, row, seed, *_ , v in rows:
    best = min(whos, key=lambda w: dist(norm(v), centre([x for s, x in groups[(w, row)] if not (w == who and s == seed)] or [[9]*n])))
    tot += 1; good += best == who
    if best != who: wrong[(who, best)] += 1
print("perse:", [r[:3] for r in rows if r[3] == "0"])
print("riconosciute dai soli numeri: %d su %d (a caso %d)" % (good, tot, round(tot/len(whos))))
print("scambiate:", dict(wrong))
mid = {w: [centre([x for _, x in groups[(w, r)]]) for r in rounds] for w in whos}
pairs = []
for i, a in enumerate(whos):
    for b in whos[i+1:]:
        if specs and a.split(":")[0] != b.split(":")[0]: continue
        pairs.append((sum(dist(x, y) for x, y in zip(mid[a], mid[b]))/len(rounds), a, b))
pairs.sort()
print("distanza media fra coppie %.2f, la minore %.2f" % (sum(p[0] for p in pairs)/len(pairs), pairs[0][0]))
for p in pairs[:14]: print("  %.2f  %s  %s" % p)
inside = [dist(x, y) for l in groups.values() for i, (_, x) in enumerate(l) for _, y in l[i+1:]]
if inside: print("la stessa classe due volte: %.2f" % (sum(inside)/len(inside)))
print("quello che la distingue di più:")
for w in whos:
    v = centre(mid[w]); top = sorted(range(n), key=lambda i: -abs(v[i]))[:4]
    print("  %-16s %s" % (w, ", ".join("%s %s%.1f" % (names[i], "+" if v[i] > 0 else "−", abs(v[i])) for i in top)))
