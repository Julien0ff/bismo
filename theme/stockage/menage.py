"""Le ménage de Bismo : cherche ce qui prend de la place, et ne touche qu'à ce qu'on lui a montré.

Rien ici ne supprime pour de bon un fichier de la personne : tout passe par la corbeille.
Juste avant de jeter, chaque fichier est revérifié : même endroit, même taille, même date, et pour un double, l'autre copie encore là et identique.
"""
import hashlib, os, re, stat, time
from pathlib import Path

JOUR = 86400
VIEUX, INUTILE = 60, 90      # jours
MINI, GROS = 1_000_000, 500_000_000


class Dossiers:
    def __init__(self, maison, perso, telechargements):
        self.maison, self.telechargements = Path(maison), Path(telechargements)
        self.perso = [Path(p) for p in perso]
        self.tous = self.perso + [self.telechargements]


def parcourir(racine):
    """Les vrais fichiers, sans suivre de lien, ni entrer dans un dossier caché, un projet de code ou un autre disque."""
    try: disque = os.lstat(racine).st_dev
    except OSError: return
    pile = [str(racine)]
    while pile:
        try: ici = list(os.scandir(pile.pop()))
        except OSError: continue
        if any(e.name == ".git" for e in ici): continue
        for e in ici:
            if e.name.startswith("."): continue
            try: s = e.stat(follow_symlinks=False)
            except OSError: continue
            if stat.S_ISDIR(s.st_mode) and s.st_dev == disque: pile.append(e.path)
            elif stat.S_ISREG(s.st_mode): yield e.path, s


def fiche(chemin, s, **plus): return dict(chemin=chemin, nom=os.path.basename(chemin), taille=s.st_size, date=str(s.st_mtime_ns), **plus)


def uniques(dossiers):
    """Un dossier rangé dans un autre ne compte qu'une fois."""
    vus = set()
    for d in dossiers:
        for f, s in parcourir(d):
            if f not in vus: vus.add(f); yield f, s


def empreinte(chemin, limite=None):
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        reste = limite
        while bloc := f.read(1 << 20 if reste is None else min(1 << 20, reste)):
            h.update(bloc)
            if reste is not None: reste -= len(bloc)
    return h.hexdigest()


def groupes(liste, cle):
    g = {}
    for x in liste:
        try: g.setdefault(cle(x), []).append(x)
        except OSError: pass
    return [v for v in g.values() if len(v) > 1]


def doubles(d):
    tailles, inodes = [], set()
    for f, s in uniques(d.tous):
        if s.st_size >= MINI and (s.st_dev, s.st_ino) not in inodes: inodes.add((s.st_dev, s.st_ino)); tailles.append((f, s))
    r = []
    for meme in groupes(tailles, lambda x: x[1].st_size):
        for debut in groupes(meme, lambda x: empreinte(x[0], 65536)):
            for pareils in groupes(debut, lambda x: empreinte(x[0])):
                pareils.sort(key=lambda x: (x[1].st_mtime_ns, x[0]))
                r += [fiche(f, s, garde=pareils[0][0]) for f, s in pareils[1:]]
    return sorted(r, key=lambda x: -x["taille"])


def vieux(d, maintenant=None):
    """Compte aussi la date d'arrivée sur ce disque (ctime) : un fichier pris hier peut porter une date d'il y a dix ans."""
    avant = (maintenant or time.time()) - VIEUX * JOUR
    return sorted((fiche(f, s) for f, s in parcourir(d.telechargements) if max(s.st_mtime, s.st_ctime) < avant and s.st_size >= MINI), key=lambda x: -x["taille"])


def gros(d): return sorted((fiche(f, s) for f, s in uniques(d.tous) if s.st_size >= GROS), key=lambda x: -x["taille"])[:200]


def permis(d, chemin):
    """Le fichier est-il bien dans un dossier de la personne, sans détour par un lien ni dossier caché ?"""
    p = Path(chemin)
    if not p.is_absolute() or ".." in p.parts: return False
    try: reel = p.parent.resolve(strict=True) / p.name
    except OSError: return False
    for r in (x.resolve() for x in d.tous):
        if r in reel.parents: return not any(x.startswith(".") for x in reel.relative_to(r).parts)
    return False


def jeter(d, choix, corbeille):
    faits = octets = 0; refuses = []
    for c in choix:
        f = str(c.get("chemin", ""))
        try:
            s = os.lstat(f)
            bon = permis(d, f) and stat.S_ISREG(s.st_mode) and (s.st_size, str(s.st_mtime_ns)) == (c["taille"], c["date"])
            if bon and c.get("garde"):
                g = os.lstat(c["garde"])
                bon = stat.S_ISREG(g.st_mode) and (g.st_dev, g.st_ino) != (s.st_dev, s.st_ino) and g.st_size == s.st_size and empreinte(c["garde"]) == empreinte(f)
            if not bon: raise OSError
            corbeille(Path(f)); faits += 1; octets += s.st_size
        except Exception: refuses.append(f)
    return dict(faits=faits, octets=octets, refuses=refuses)


# ---- caches : ce que les apps refabriquent seules. On laisse la dernière journée, elles s'en servent peut-être.
def caches(d):
    for r in [d.maison / ".cache", *(d.maison / ".var/app").glob("*/cache")]:
        if not r.is_symlink() and r.is_dir(): yield r


def vieux_cache(d):
    avant = time.time() - JOUR
    for r in caches(d):
        for ici, dossiers, fichiers in os.walk(r):
            for n in fichiers:
                f = os.path.join(ici, n)
                try: s = os.lstat(f)
                except OSError: continue
                if stat.S_ISREG(s.st_mode) and s.st_mtime < avant: yield f, s


def cache(d): return sum(s.st_blocks * 512 or s.st_size for _, s in vieux_cache(d))


def vider_cache(d):
    n = 0
    for f, s in list(vieux_cache(d)):
        try: os.unlink(f); n += s.st_blocks * 512 or s.st_size
        except OSError: pass
    return n


def poids(racine):
    """La place vraiment prise sur le disque, liens durs comptés une fois."""
    t, vus = 0, set()
    for ici, dossiers, fichiers in os.walk(racine):
        for n in fichiers:
            try: s = os.lstat(os.path.join(ici, n))
            except OSError: continue
            if s.st_nlink > 1:
                if (s.st_dev, s.st_ino) in vus: continue
                vus.add((s.st_dev, s.st_ino))
            t += s.st_blocks * 512
    return t


# ---- apps
def identifiant(i): return bool(re.fullmatch(r"[A-Za-z_][\w-]*(\.[A-Za-z_][\w-]*){2,}", i or "", re.ASCII))


def octets(t):
    m = re.fullmatch(r"([\d.,]+)\s*([kKMGT]?)(i?)B?\w*", re.sub(r"\s", " ", t or "").strip())
    if not m: return 0
    return round(float(m[1].replace(",", ".")) * (1024 if m[3] else 1000) ** " KMGT".index(m[2].upper() or " "))


def lire_flatpak(texte):
    r = []
    for l in texte.splitlines():
        c = l.split("\t")
        if len(c) == 4 and identifiant(c[0]): r.append(dict(id=c[0], nom=c[1] or c[0], taille=octets(c[2]), ou="user" if c[3] == "user" else "system"))
    return r


def inutilisees(apps):
    avant = time.time() - INUTILE * JOUR
    return [a for a in apps if max(a.get("vu") or 0, a.get("pose") or time.time()) < avant]


# ---- antivirus
def lire_scan(l):
    if l.endswith(" FOUND"): f, _, v = l[:-6].rpartition(": "); return ("trouve", f, v)
    if l.endswith(": OK") or l.endswith(": Empty file"): return ("sain", l.rpartition(": ")[0], "")
    if l.endswith(" ERROR"): return ("rate", l.partition(": ")[0], "")
    return None
