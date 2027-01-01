#!/usr/bin/python3
"""Essais du partage de bismo-lien, sans téléphone ni réseau : python3 theme/telephone/essais.py"""
import hashlib, importlib.machinery, importlib.util, os, shlex, sys, tempfile, unittest
from pathlib import Path

boite = tempfile.TemporaryDirectory()
for v, d in (("XDG_CONFIG_HOME", "config"), ("XDG_DATA_HOME", "data"), ("XDG_CACHE_HOME", "cache")): os.environ[v] = str(Path(boite.name) / d)
sys.dont_write_bytecode = True
c = importlib.machinery.SourceFileLoader("partage", str(Path(__file__).with_name("partage.py")))
partage = importlib.util.module_from_spec(importlib.util.spec_from_loader("partage", c)); c.exec_module(partage)
c = importlib.machinery.SourceFileLoader("cable", str(Path(__file__).with_name("cable.py")))
cable = importlib.util.module_from_spec(importlib.util.spec_from_loader("cable", c)); c.exec_module(cable)
A, B = "a" * 32, "b" * 32
sha = lambda b: hashlib.sha256(b).hexdigest()

class Ordres(unittest.TestCase):
    def test_chacun_les_siens_et_une_seule_fois(self):
        o = partage.Ordres(); o.ajouter(A, {"quoi": "liste"}); o.ajouter(B, {"quoi": "vignettes", "ids": [1]})
        self.assertEqual(o.prendre(A), [{"quoi": "liste"}]); self.assertEqual(o.prendre(A), [])
        self.assertEqual(o.prendre(B), [{"quoi": "vignettes", "ids": [1]}])
    def test_pas_de_doublon(self):
        o = partage.Ordres(); o.ajouter(A, {"quoi": "liste"}); o.ajouter(A, {"quoi": "liste"})
        self.assertEqual(len(o.prendre(A)), 1)

class Galerie(unittest.TestCase):
    def setUp(self): self.g = partage.Galerie(Path(tempfile.mkdtemp(dir=boite.name)))
    def photo(self, i, **k): return {"id": i, "nom": f"{i}.jpg", "taille": 10, "date": i} | k
    def test_lots_visibles_seulement_a_la_fin(self):
        self.g.recevoir(A, {"debut": True, "fin": False, "photos": [self.photo(1)]}); self.assertEqual(self.g.lire(A), [])
        self.g.recevoir(A, {"debut": False, "fin": True, "photos": [self.photo(2)]})
        self.assertEqual([p["id"] for p in self.g.lire(A)], [2, 1]) # la plus récente d'abord
    def test_refuse_ce_qui_est_mal_forme(self):
        for p in ({"id": "../x"}, {"id": True}, {"nom": 3}, {"taille": -1}):
            with self.assertRaises(ValueError): self.g.recevoir(A, {"debut": True, "fin": True, "photos": [self.photo(1, **p)]})
    def test_une_photo_modifiee_change_de_vignette(self):
        self.g.recevoir(A, {"debut": True, "fin": True, "photos": [self.photo(1)]}); self.g.poser(A, 1, b"\xff\xd8\xffx")
        self.assertEqual(self.g.manquantes(A, [1, 99]), [])
        self.g.recevoir(A, {"debut": True, "fin": True, "photos": [self.photo(1, taille=11)]})
        self.assertEqual(self.g.manquantes(A, [1]), [1])
    def test_vignette_inconnue_ou_pas_une_image(self):
        self.g.recevoir(A, {"debut": True, "fin": True, "photos": [self.photo(1)]})
        for i, b in ((2, b"\xff\xd8\xff"), (1, b"<html>")):
            with self.assertRaises(ValueError): self.g.poser(A, i, b)

class Envois(unittest.TestCase):
    def setUp(self):
        self.d = Path(tempfile.mkdtemp(dir=boite.name)); self.jetes = []; self.e = partage.Envois(self.jetes.append)
        self.f = self.d / "devoir.txt"; self.f.write_bytes(b"bonjour")
    def test_jete_apres_confirmation(self):
        o = self.e.preparer(A, self.f); self.assertEqual((o["nom"], o["taille"], o["sha"]), ("devoir.txt", 7, sha(b"bonjour")))
        self.assertEqual(self.e.chemin(A, o["jeton"]), self.f); self.assertEqual(self.jetes, [])
        self.assertTrue(self.e.recu(A, o["jeton"], o["sha"])); self.assertEqual(self.jetes, [self.f])
        self.assertFalse(self.e.recu(A, o["jeton"], o["sha"])); self.assertEqual(len(self.jetes), 1)
    def test_garde_si_mauvaise_empreinte(self):
        o = self.e.preparer(A, self.f); self.assertFalse(self.e.recu(A, o["jeton"], sha(b"autre"))); self.assertEqual(self.jetes, [])
    def test_garde_si_modifie_entre_temps(self):
        o = self.e.preparer(A, self.f); self.f.write_bytes(b"bonsoir"); os.utime(self.f, ns=(1, 1))
        self.assertFalse(self.e.recu(A, o["jeton"], o["sha"])); self.assertEqual(self.jetes, [])
    def test_un_autre_telephone_ne_peut_rien(self):
        o = self.e.preparer(A, self.f); self.assertIsNone(self.e.chemin(B, o["jeton"]))
        self.assertFalse(self.e.recu(B, o["jeton"], o["sha"])); self.assertEqual(self.jetes, [])
    def test_ni_dossier_ni_lien(self):
        l = self.d / "lien"; l.symlink_to(self.f)
        for x in (self.d, l, self.d / "absent"):
            with self.assertRaises(ValueError): self.e.preparer(A, x)

class Ranger(unittest.TestCase):
    def setUp(self): self.d = Path(tempfile.mkdtemp(dir=boite.name))
    def lecteur(self, b):
        import io; return io.BytesIO(b).read
    def test_jamais_par_dessus(self):
        for _ in range(2): partage.ranger(self.lecteur(b"abc"), 3, self.d, "x.txt", sha(b"abc"))
        self.assertEqual(sorted(f.name for f in self.d.iterdir()), ["x (2).txt", "x.txt"])
    def test_coupe_ou_abime_ne_laisse_rien(self):
        for b, n, s in ((b"ab", 3, None), (b"abd", 3, sha(b"abc"))):
            with self.assertRaises((ConnectionError, ValueError)): partage.ranger(self.lecteur(b), n, self.d, "x.txt", s)
        self.assertEqual(list(self.d.iterdir()), [])
    def test_noms_dangereux(self):
        for n in ("../../.bashrc", "/etc/passwd", "a\x00b\n.txt", "..", "é" * 300 + ".jpg"):
            f = partage.ranger(self.lecteur(b"a"), 1, self.d, n); self.assertEqual(f.parent, self.d); self.assertFalse(f.name.startswith("."))
    def test_fichier_vide(self): self.assertEqual(partage.ranger(self.lecteur(b""), 0, self.d, "vide.txt", sha(b"")).stat().st_size, 0)

class Cable(unittest.TestCase):
    def test_reconnait_un_telephone(self):
        self.assertEqual(cable.marque_usb("04e8", "SAMSUNG_Android", [("06/01/01", "MTP")]), "samsung")
        self.assertEqual(cable.marque_usb("abcd", "Truc", [("ff/ff/00", "MTP")]), "autre")
        self.assertEqual(cable.marque_usb("18d1", "Pixel 9", []), "google")
        self.assertEqual(cable.marque_usb("05ac", "iPhone", [("06/01/01", "PTP")]), "iphone")
    def test_marque_par_le_nom(self):
        self.assertEqual(cable.marque_usb("0e8d", "Redmi Note", [("06/01/01", "MTP")], "Xiaomi"), "xiaomi")
        self.assertEqual(cable.marque_usb("0e8d", "A015", [("ff/42/01", "ADB Interface")], "Nothing"), "autre") # vu sur un CMF Phone 1
        self.assertIsNone(cable.marque_usb("04e8", "Portable SSD T7", [("08/06/50", "")], "Samsung"))
    def test_ignore_le_reste(self):
        for v, p, i in (("04e8", "Portable SSD T7", [("08/06/50", "")]), ("05ac", "Magic Keyboard", [("03/01/01", "")]), ("046d", "Souris", [("03/01/02", "")]), ("04e8", "", [])): self.assertIsNone(cable.marque_usb(v, p, i))
    def test_lit_adb(self):
        t = "List of devices attached\nR5CX  device usb:1-2 product:a\nABC unauthorized usb:1-3 transport_id:2\nemulator-5554 device product:sdk\nZZZ no permissions (user not in plugdev); see [http://x] usb:1-4\n"
        self.assertEqual(cable.appareils(t), [("R5CX", "device"), ("ABC", "unauthorized"), ("ZZZ", "no permissions")])
        self.assertIn(("emulator-5554", "device"), cable.appareils(t, True))
    def test_etapes(self):
        e = cable.etape
        self.assertEqual([e([], []), e(["samsung"], []), e(["samsung"], [("A", "unauthorized")]), e(["samsung"], [("A", "device")]), e(["iphone"], []), e(["google"], [("A", "no permissions")])], ["brancher", "debogage", "autoriser", "pret", "iphone", "droits"])
    def test_app_deja_la(self):
        self.assertEqual(cable.complete("Unable to find package: x"), (0, False))
        self.assertEqual(cable.complete("versionCode=20270102 minSdk=29"), (20270102, False))
        self.assertEqual(cable.complete("me.thefoxy.bismo/.Ecoute filter 1\n versionCode=20270102 minSdk=29"), (20270102, True))
    def test_refus(self):
        for s, m in (("Failure [INSTALL_FAILED_UPDATE_INCOMPATIBLE: x]", "autre"), ("Failure [INSTALL_FAILED_USER_RESTRICTED: Install canceled by user]", "interdit"), ("Failure [INSTALL_FAILED_VERIFICATION_FAILURE]", "protege"), ("adb: device 'A' not found", "debranche"), ("?", "rate")): self.assertEqual(cable.refus(s), m)
    def test_fiche(self):
        b = {"code": 20270102, "sha256": "a" * 64, "fichier": "v2027.1/bismo-connect-complet-2027.1.2.apk"}; self.assertTrue(cable.fiche_valable(b))
        for k, v in (("code", "1"), ("sha256", "x"), ("fichier", "../../x.apk"), ("fichier", "https://ailleurs/x.apk"), ("fichier", "v2027.1/../x.apk")): self.assertFalse(cable.fiche_valable(b | {k: v}))
        self.assertFalse(cable.fiche_valable([]))
    def test_citer(self):
        for s in ("bismo://lier?i=a&s=b", "a'; reboot; '", "$(reboot)`x`"): self.assertEqual(shlex.split(cable.citer(s)), [s])

unittest.main()
