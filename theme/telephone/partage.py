"""La galerie à distance et le partage de fichiers, sans rien savoir du réseau ni du bureau. Essais : essais.py"""
import hashlib, hmac, json, os, re, secrets, stat, threading, time
from pathlib import Path

def entier(x, maxi=1 << 62): return type(x) is int and 0 <= x <= maxi

class Ordres:
    """Ce que le PC attend du téléphone. Le téléphone vient chercher sa file quand on le réveille."""
    def __init__(self): self.verrou, self.files = threading.Lock(), {}
    def ajouter(self, i, ordre):
        with self.verrou:
            f = self.files.setdefault(i, [])
            if ordre not in f: f.append(ordre)
    def prendre(self, i):
        with self.verrou: return self.files.pop(i, [])

class Galerie:
    """La liste des photos du téléphone et leurs vignettes. Un simple cache : les photos restent sur le téléphone."""
    def __init__(self, dossier): self.dossier, self.verrou, self.attente, self.listes = Path(dossier), threading.Lock(), {}, {}
    def _d(self, i): return self.dossier / i
    def lire(self, i):
        with self.verrou:
            if i not in self.listes:
                try: self.listes[i] = json.loads((self._d(i) / "liste.json").read_text())
                except (OSError, ValueError): self.listes[i] = []
            return self.listes[i]
    def recevoir(self, i, lot):
        photos = []
        for p in lot["photos"]:
            if not (entier(p["id"]) and isinstance(p["nom"], str) and entier(p["taille"]) and entier(p["date"])): raise ValueError("photo")
            photos.append({"id": p["id"], "nom": p["nom"][:255], "taille": p["taille"], "date": p["date"]})
        with self.verrou:
            if lot["debut"]: self.attente[i] = []
            a = self.attente.setdefault(i, []); a += photos
            if len(a) > 200000: del self.attente[i]; raise ValueError("trop de photos")
            if not lot["fin"]: return False
            l = sorted(self.attente.pop(i), key=lambda p: (-p["date"], -p["id"])); self.listes[i] = l
            d = self._d(i); d.mkdir(parents=True, exist_ok=True, mode=0o700); tmp = d / "liste.part"; tmp.write_text(json.dumps(l, ensure_ascii=False)); tmp.replace(d / "liste.json")
            garder = {self.vignette(i, p).name for p in l}
            for f in d.glob("*.jpg"):
                if f.name not in garder: f.unlink(missing_ok=True)
        return True
    def vignette(self, i, p): return self._d(i) / f"{p['id']}-{p['taille']}-{p['date']}.jpg"
    def _par_id(self, i): return {p["id"]: p for p in self.lire(i)}
    def manquantes(self, i, ids):
        l = self._par_id(i); return [k for k in ids if k in l and not self.vignette(i, l[k]).exists()]
    def poser(self, i, k, image):
        p = self._par_id(i).get(k)
        if not p or not image.startswith(b"\xff\xd8\xff"): raise ValueError("vignette")
        f = self.vignette(i, p); tmp = f.with_suffix(".part"); tmp.write_bytes(image); tmp.replace(f); return f
    def oublier(self, i):
        with self.verrou: self.listes.pop(i, None); self.attente.pop(i, None)
        for f in self._d(i).glob("*") if self._d(i).is_dir() else []: f.unlink(missing_ok=True)

def signature(f): s = f.stat(follow_symlinks=False); return s.st_ino, s.st_size, s.st_mtime_ns

class Envois:
    """Les fichiers à retirer du PC une fois arrivés. Au moindre doute, l'original reste."""
    DUREE = 6 * 3600
    def __init__(self, jeter): self.jeter, self.verrou, self.en_cours = jeter, threading.Lock(), {}
    def preparer(self, i, f):
        f = Path(f)
        try: avant = signature(f); ordinaire = stat.S_ISREG(f.stat(follow_symlinks=False).st_mode)
        except OSError: raise ValueError("introuvable")
        if not ordinaire: raise ValueError("pas un fichier")
        with open(f, "rb") as x: sha = hashlib.file_digest(x, "sha256").hexdigest()
        if signature(f) != avant: raise ValueError("fichier en cours d'écriture")
        jeton = secrets.token_hex(16); t = time.monotonic()
        with self.verrou:
            self.en_cours = {k: v for k, v in self.en_cours.items() if t - v[4] < self.DUREE}
            self.en_cours[jeton] = (i, f, avant, sha, t)
        return {"quoi": "fichier", "jeton": jeton, "nom": f.name, "taille": avant[1], "sha": sha}
    def chemin(self, i, jeton):
        with self.verrou: e = self.en_cours.get(jeton)
        return e[1] if e and e[0] == i else None
    def recu(self, i, jeton, sha):
        with self.verrou:
            e = self.en_cours.get(jeton)
            if not e or e[0] != i or not isinstance(sha, str) or not sha.isascii() or not hmac.compare_digest(sha, e[3]): return False
            del self.en_cours[jeton]
        try:
            if signature(e[1]) != e[2]: return False
        except OSError: return False
        self.jeter(e[1]); return True

def propre(nom):
    """Un nom sans dossier, sans caractère de contrôle, pas caché, et assez court pour le disque."""
    n = re.sub(r"[\x00-\x1f\x7f/\\]", "", nom).lstrip(". ") or "fichier"
    s = Path(n).suffix if len(Path(n).suffix.encode()) <= 20 else ""; t = n[:len(n) - len(s)] if s else n
    return t.encode()[:200].decode(errors="ignore") + s

def ranger(lire, taille, dossier, nom, sha=None, date=None):
    """Écrit à côté, vérifie, puis pose sous son vrai nom sans jamais en écraser un autre."""
    dossier = Path(dossier); nom = propre(nom); tmp = dossier / f".{secrets.token_hex(8)}.part"; h = hashlib.sha256()
    try:
        with open(tmp, "xb") as f:
            reste = taille
            while reste:
                b = lire(min(reste, 1 << 18))
                if not b: raise ConnectionError("coupé")
                f.write(b); h.update(b); reste -= len(b)
            f.flush(); os.fsync(f.fileno()) # le téléphone va peut-être supprimer l'original
        if sha is not None and not hmac.compare_digest(h.hexdigest(), sha): raise ValueError("abîmé en route")
        if date: os.utime(tmp, (date / 1000, date / 1000))
        f, k, p = dossier / nom, 2, Path(nom)
        while True:
            try: os.link(tmp, f); return f
            except FileExistsError: f = dossier / f"{p.stem} ({k}){p.suffix}"; k += 1
    finally: tmp.unlink(missing_ok=True)
