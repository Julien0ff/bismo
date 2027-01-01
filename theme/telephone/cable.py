"""Le téléphone branché en USB : où il en est, et ce que répond Android. Rien ici ne lance de commande, tout s'essaie (essais.py)."""
import re

APP = "me.thefoxy.bismo"
ECOUTE = f"{APP}/{APP}.Ecoute"
# fabricants, par leur numéro USB : sert à donner le bon chemin dans les réglages
MARQUES = {"04e8": "samsung", "18d1": "google", "2717": "xiaomi", "22d9": "oppo", "2a70": "oppo", "12d1": "autre", "339b": "autre", "22b8": "autre", "0fce": "autre", "05ac": "iphone"}
MARQUE_ANDROID = {"samsung": "samsung", "google": "google", "xiaomi": "xiaomi", "redmi": "xiaomi", "poco": "xiaomi", "oppo": "oppo", "oneplus": "oppo", "realme": "oppo"}


def marque_usb(vendeur, produit, interfaces, fabricant=""):
    """La marque d'un appareil USB si c'est un téléphone, sinon None. Une clé, une souris ou un casque du même fabricant n'en est pas un."""
    m = MARQUE_ANDROID.get(fabricant.strip().lower()) or MARQUES.get(vendeur) # le nom d'abord : beaucoup de téléphones portent le numéro de leur puce (MediaTek, Qualcomm)
    if m == "iphone": return "iphone" if re.search(r"iphone|ipad", produit, re.I) else None
    echange = any(c in ("06/01/01", "ff/42/01") or n.upper().startswith("MTP") for c, n in interfaces)
    if echange: return m or "autre"
    # branché « pour charger seulement », un téléphone n'annonce parfois rien d'utile
    return m if m and re.search(r"android|galaxy|pixel|phone|redmi|poco|xiaomi|oneplus", produit, re.I) else None


def appareils(texte, essai=False):
    """La réponse de « adb devices -l » : [(numéro, état)]. Seulement ce qui est au bout d'un câble."""
    r = []
    for l in texte.splitlines():
        m = re.match(r"(\S+)\s+(device|unauthorized|offline|authorizing|connecting|recovery|sideload|no permissions)\b(.*)", l)
        if m and (essai or " usb:" in m[3]): r.append((m[1], m[2]))
    return r


def etape(usb, adb):
    """Ce que la personne doit faire maintenant."""
    if any(e == "device" for _, e in adb): return "pret"
    if any(e == "no permissions" for _, e in adb): return "droits"
    if adb: return "autoriser"
    if "iphone" in usb: return "iphone"
    return "debogage" if usb else "brancher"


def complete(paquet):
    """D'après « dumpsys package » : (numéro de version, sait lire les notifications), ou (0, False) si l'app n'y est pas."""
    m = re.search(r"versionCode=(\d+)", paquet)
    return (int(m[1]), f"{APP}/.Ecoute" in paquet or ECOUTE in paquet) if m else (0, False)


def refus(sortie):
    """Pourquoi Android n'a pas voulu installer."""
    for motif, mot in (("UPDATE_INCOMPATIBLE|SIGNATURES_DO_NOT_MATCH", "autre"), ("USER_RESTRICTED|INSTALL_CANCELED|ABORTED", "interdit"), ("VERIFICATION_FAILURE", "protege"),
                       ("INSUFFICIENT_STORAGE", "place"), ("OLDER_SDK", "vieux"), ("VERSION_DOWNGRADE", "recent"), ("no devices|not found|device offline|closed", "debranche")):
        if re.search(motif, sortie, re.I): return mot
    return "rate"


def fiche_valable(f):
    return isinstance(f, dict) and isinstance(f.get("code"), int) and re.fullmatch("[0-9a-f]{64}", str(f.get("sha256", ""))) and re.fullmatch(r"v[0-9]{4}\.[0-9]+(\.[0-9]+)?/[A-Za-z0-9._-]+\.apk", str(f.get("fichier", ""))) is not None and ".." not in f["fichier"]


def citer(s):
    """Un texte sans danger pour le shell du téléphone."""
    return "'" + s.replace("'", "'\\''") + "'"
