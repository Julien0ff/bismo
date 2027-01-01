#!/usr/bin/env python3
"""Essais du ménage : python3 theme/stockage/essais.py"""
import json, os, tempfile, time, unittest
from pathlib import Path
import menage as m

JOUR = 86400


class Base(unittest.TestCase):
    def setUp(self):
        self.t = tempfile.TemporaryDirectory(); self.r = Path(self.t.name); self.maison = self.r / "maison"
        for d in ("Images", "Documents", "Telechargements", ".cache", ".local/share/Trash/files", ".local/share/Trash/info"):
            (self.maison / d).mkdir(parents=True)
        self.d = m.Dossiers(self.maison, [self.maison / "Images", self.maison / "Documents"], self.maison / "Telechargements")
        self.jetes = []

    def tearDown(self): self.t.cleanup()

    def pose(self, nom, contenu=b"x", age=0):
        f = self.maison / nom; f.parent.mkdir(parents=True, exist_ok=True); f.write_bytes(contenu)
        q = time.time() - age * JOUR; os.utime(f, (q, q)); return f

    def jeter(self, choix): return m.jeter(self.d, choix, lambda f: (self.jetes.append(f), f.unlink()))


class Doubles(Base):
    def test_garde_le_plus_ancien(self):
        g = b"a" * 2_000_000
        vieux = self.pose("Images/photo.jpg", g, 30); copie = self.pose("Telechargements/photo (1).jpg", g, 2)
        self.pose("Documents/autre.bin", b"b" * 2_000_000)
        r = m.doubles(self.d)
        self.assertEqual([(x["chemin"], x["garde"]) for x in r], [(str(copie), str(vieux))])

    def test_meme_debut_ne_suffit_pas(self):
        self.pose("Images/a", b"a" * 2_000_000 + b"1"); self.pose("Images/b", b"a" * 2_000_000 + b"2")
        self.assertEqual(m.doubles(self.d), [])

    def test_liens_ignores(self):
        f = self.pose("Images/a", b"a" * 2_000_000); os.link(f, self.maison / "Images/b"); os.symlink(f, self.maison / "Images/c")
        self.assertEqual(m.doubles(self.d), [])

    def test_projets_et_caches_ignores(self):
        g = b"a" * 2_000_000
        self.pose("Documents/projet/.git/HEAD"); self.pose("Documents/projet/a", g); self.pose("Documents/.cache/a", g); self.pose("Images/a", g)
        self.assertEqual(m.doubles(self.d), [])

    def test_la_copie_gardee_doit_exister(self):
        g = b"a" * 2_000_000
        vieux = self.pose("Images/p", g, 9); copie = self.pose("Images/q", g, 1)
        c = m.doubles(self.d); vieux.unlink()
        self.assertEqual(self.jeter(c)["refuses"], [str(copie)]); self.assertTrue(copie.exists())

    def test_la_copie_gardee_a_change(self):
        g = b"a" * 2_000_000
        vieux = self.pose("Images/p", g, 9); copie = self.pose("Images/q", g, 1)
        c = m.doubles(self.d); vieux.write_bytes(b"c" * 2_000_000)
        self.assertEqual(self.jeter(c)["refuses"], [str(copie)]); self.assertTrue(copie.exists())


class Fichiers(Base):
    def vieux(self): return m.vieux(self.d, time.time() + 70 * JOUR)

    def test_vieux_telechargements(self):
        v = self.pose("Telechargements/installe.iso", b"x" * 3_000_000, 200); self.pose("Telechargements/recent.iso", b"x" * 3_000_000, -69); self.pose("Telechargements/petit", b"x", 200)
        self.assertEqual([x["chemin"] for x in self.vieux()], [str(v)])

    def test_pris_hier_avec_une_vieille_date(self):
        self.pose("Telechargements/installe.iso", b"x" * 3_000_000, 4000); self.assertEqual(m.vieux(self.d), [])

    def test_gros(self):
        g = self.pose("Documents/film.mkv"); os.truncate(g, 600_000_000); self.pose("Documents/petit", b"x")
        self.assertEqual([x["chemin"] for x in m.gros(self.d)], [str(g)])

    def test_jeter_refuse_hors_des_dossiers(self):
        dehors = self.r / "important"; dehors.write_bytes(b"x"); cache = self.pose(".config/reglage", b"x")
        lien = self.maison / "Images/lien"; os.symlink(self.r, lien)
        for f in (dehors, cache, lien / "important", self.maison / "Images" / ".." / ".config/reglage", self.maison / "Images"):
            s = os.stat(f); r = self.jeter([dict(chemin=str(f), taille=s.st_size, date=str(s.st_mtime_ns))])
            self.assertEqual(r["faits"], 0, f)
        self.assertTrue(dehors.exists() and cache.exists())

    def test_jeter_refuse_un_fichier_change(self):
        f = self.pose("Telechargements/a", b"x" * 3_000_000, 200); c = self.vieux(); f.write_bytes(b"neuf")
        self.assertEqual(self.jeter(c)["faits"], 0); self.assertTrue(f.exists())

    def test_la_date_survit_a_la_fenetre(self):
        # le JavaScript de la fenêtre arrondit les grands nombres : la date doit voyager en texte
        self.pose("Telechargements/a", b"x" * 3_000_000, 200)
        c = json.loads(json.dumps(self.vieux()), parse_int=lambda n: int(float(n)))
        self.assertEqual(self.jeter(c)["faits"], 1)

    def test_jeter(self):
        f = self.pose("Telechargements/a", b"x" * 3_000_000, 200)
        r = self.jeter(self.vieux()); self.assertEqual((r["faits"], r["octets"]), (1, 3_000_000)); self.assertEqual(self.jetes, [f])


class Cache(Base):
    def test_ne_touche_que_le_vieux_cache(self):
        v = self.pose(".cache/app/vieux", b"x" * 5000, 10); n = self.pose(".cache/app/neuf", b"x", 0)
        garde = self.pose("Images/photo", b"x", 99); os.symlink(self.maison / "Images", self.maison / ".cache/lien")
        fl = self.pose(".var/app/org.x/cache/b", b"x" * 5000, 10); don = self.pose(".var/app/org.x/data/b", b"x", 99)
        self.assertGreaterEqual(m.cache(self.d), 8000)
        m.vider_cache(self.d)
        self.assertEqual([f.exists() for f in (v, fl, n, garde, don)], [False, False, True, True, True])


class Apps(unittest.TestCase):
    def test_lire_flatpak(self):
        t = "org.gimp.GIMP\tGIMP\t1,2\u202fGB\tsystem\norg.kde.krita\tKrita\t340.5 MB\tuser\n"
        self.assertEqual([(a["id"], a["nom"], a["taille"], a["ou"]) for a in m.lire_flatpak(t)],
                         [("org.gimp.GIMP", "GIMP", 1_200_000_000, "system"), ("org.kde.krita", "Krita", 340_500_000, "user")])

    def test_inutilisees(self):
        n = time.time(); a = [dict(id=i, pose=n - p * JOUR, vu=v and n - v * JOUR) for i, p, v in (("vieux", 300, 200), ("servie", 300, 3), ("neuve", 5, None), ("jamais", 200, None))]
        self.assertEqual([x["id"] for x in m.inutilisees(a)], ["vieux", "jamais"])

    def test_identifiant(self):
        for i in ("--all", "a", "org.x;rm", "../x.y.z", ""): self.assertFalse(m.identifiant(i), i)
        self.assertTrue(m.identifiant("org.gimp.GIMP") and m.identifiant("io.github.foo_bar.App-2"))


class Virus(unittest.TestCase):
    def test_lecture(self):
        self.assertEqual(m.lire_scan("/home/a/b: c.exe: Win.Test.EICAR_HDB-1 FOUND"), ("trouve", "/home/a/b: c.exe", "Win.Test.EICAR_HDB-1"))
        self.assertEqual(m.lire_scan("/home/a/b.pdf: OK"), ("sain", "/home/a/b.pdf", ""))
        self.assertEqual(m.lire_scan("/home/a/b: Access denied. ERROR")[0], "rate")
        self.assertIsNone(m.lire_scan("----------- SCAN SUMMARY -----------"))


if __name__ == "__main__":
    unittest.main()
