package me.thefoxy.bismo

import android.app.PendingIntent
import android.content.ClipData
import android.content.ClipboardManager
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.BatteryManager
import android.provider.MediaStore
import android.provider.OpenableColumns
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLConnection
import java.net.URLEncoder
import java.security.MessageDigest
import android.os.SystemClock
import java.util.concurrent.Executors
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.TimeUnit
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec
import javax.net.ssl.HttpsURLConnection

/** Ce que contient le QR code affiché par le PC. */
data class Invitation(val pc: Pc, val secret: ByteArray) {
    companion object {
        private fun b64(s: String) = android.util.Base64.decode(s, android.util.Base64.URL_SAFE or android.util.Base64.NO_PADDING or android.util.Base64.NO_WRAP)
        fun lire(texte: String?): Invitation? = runCatching {
            val u = Uri.parse(texte); if (u.scheme != "bismo" || u.host != "lier") return null
            fun q(k: String) = u.getQueryParameter(k)!!
            val e = b64(q("e")).hexa(); val s = b64(q("s")); val id = q("i").let { if (it.length == 22) b64(it).hexa() else it }
            require(e.length in 32..64 && s.size >= 16 && Regex("[a-zA-Z0-9_-]{32,38}").matches(id))
            val adresses = q("a").split(",").filter { Regex("[0-9.]{7,15}").matches(it) }; require(adresses.isNotEmpty())
            Invitation(Pc(id, (u.getQueryParameter("n") ?: "PC").replace('_', ' ').take(32), e, adresses, u.getQueryParameter("p")?.toInt() ?: 1716, 1714), s)
        }.getOrNull()
    }
}

/** Le cœur : tient la connexion avec le PC et distribue ce qui passe. */
object Central {
    private val c: Context get() = Bismo.app
    @Volatile var liaison: Liaison? = null; private set
    private val reveil = LinkedBlockingQueue<Unit>(1)
    private val envois = Executors.newSingleThreadExecutor()
    private val bricoles = Executors.newCachedThreadPool()
    @Volatile var devant = false; set(v) { field = v; if (v) reveiller() }
    @Volatile private var reponse: LinkedBlockingQueue<Boolean>? = null
    private var pressePosee = ""

    // ---- rester relié
    fun reveiller() { reveil.offer(Unit) }
    private var fil: Thread? = null
    @Synchronized fun demarrer() {
        if (fil?.isAlive == true || Etat.pc == null) return
        fil = Thread({
            var pause = 3L
            while (Etat.pc != null) {
                if (liaison?.ouverte == true) { pause = 3; reveil.poll(if (devant) 15 else 300, TimeUnit.SECONDS); verifier(); continue }
                val pc = Etat.pc ?: break
                if (Etat.lien != Lien.CHERCHE && devant) Etat.lien = Lien.CHERCHE
                val l = joindre(pc)
                if (l == null) {
                    // une fois tout essayé, on le dit : le PC est éteint ou sur un autre réseau
                    if (pause > 3 || !devant) Etat.lien = Lien.AUCUN
                    if (reveil.poll(if (devant) minOf(pause, 8L) else pause, TimeUnit.SECONDS) != null) pause = 3 else pause = minOf(pause * 2, 120)
                }
            }
        }, "lien").apply { isDaemon = true; start() }
    }
    private fun joindre(pc: Pc): Liaison? {
        for (a in pc.adresses) try {
            val l = Liaison(pc, a, ::recevoir, ::coupee)
            liaison = l; l.ecouter()
            if (pc.adresses.first() != a || l.nomPc != pc.nom) garder(pc.copy(nom = l.nomPc, adresses = listOf(a) + (pc.adresses - a)))
            Etat.lien = Lien.RELIE; bonjour(l); return l
        } catch (e: Exception) { noter("pas joint sur $a : $e") }
        return null
    }
    private fun garder(pc: Pc) { Reglages.pc = pc; Etat.pc = pc }
    /** Le PC a été vu sur le réseau à cette adresse. */
    fun vu(id: String, adresse: String) {
        val pc = Etat.pc ?: return; if (pc.id != id || liaison?.ouverte == true) return
        if (pc.adresses.firstOrNull() != adresse) garder(pc.copy(adresses = (listOf(adresse) + pc.adresses).distinct().take(6)))
        reveiller()
    }
    /** Une connexion morte ne prévient pas toujours : on demande des nouvelles. */
    private fun verifier() {
        val l = liaison ?: return
        repeat(2) { if (runCatching { demander(l.pc, l.adresse, "GET", "/etat") }.isSuccess) return; if (!l.ouverte) return }
        noter("le PC ne répond plus"); l.fermer()
    }
    private fun coupee(l: Liaison) { if (liaison === l) { liaison = null; Etat.lien = Lien.AUCUN; Etat.musique = null; Etat.batteriePc = -1; reponse?.offer(false); reveiller() } }

    // ---- la première fois
    /** null si c'est fait, sinon ce qui a raté, prêt à être lu. */
    fun lier(i: Invitation): String? {
        val moi = Cle.certificat().empreinte()
        val mac = Mac.getInstance("HmacSHA256").apply { init(SecretKeySpec(i.secret, "HmacSHA256")) }.doFinal("bismo-lien-1|${Reglages.id}|$moi".toByteArray()).hexa()
        var adresse: String? = null
        for (a in i.pc.adresses) try {
            demander(i.pc, a, "POST", "/lier", JSONObject().put("id", Reglages.id).put("nom", Reglages.nom).put("empreinte", moi).put("preuve", mac), avecCle = false); adresse = a; break
        } catch (e: Refus) { return t("Ce code a déjà servi ou il est trop vieux. Affiches-en un nouveau sur le PC.", "This code was already used or is too old. Show a new one on your PC.") } catch (e: Exception) { noter("lier $a", e) }
        if (adresse == null) return t("Je ne trouve pas le PC. Vérifie que le téléphone est sur le même Wi-Fi que lui.", "I can’t find the PC. Make sure your phone is on the same Wi-Fi.")
        liaison?.fermer()
        val attend = LinkedBlockingQueue<Boolean>(); reponse = attend
        try {
            val pc = i.pc.copy(adresses = listOf(adresse) + (i.pc.adresses - adresse))
            val l = essayer(3) { Liaison(pc, adresse, ::recevoir, ::coupee) }; liaison = l; l.ecouter()
            l.envoyer(paquet("pair", "pair" to true, "timestamp" to System.currentTimeMillis() / 1000))
            if (attend.poll(20, TimeUnit.SECONDS) != true) { l.fermer(); return t("Le PC n’a pas accepté. Vérifie que les deux sont à la même heure, puis réessaie.", "The PC didn’t accept. Check both clocks match, then try again.") }
            garder(pc.copy(nom = l.nomPc, empreinte = l.empreinte)); Etat.lien = Lien.RELIE; bonjour(l); LienService.lancer(c); return null
        } catch (e: Exception) { noter("lier", e); return t("La liaison s’est coupée. Réessaie.", "The connection dropped. Try again.") } finally { reponse = null }
    }
    /** KDE Connect refuse deux connexions à moins d'une demi-seconde, et coupe celles qui traînent. */
    private fun <T> essayer(fois: Int, quoi: () -> T): T { repeat(fois - 1) { try { return quoi() } catch (e: IOException) { noter("encore : $e"); Thread.sleep(700) } }; return quoi() }
    fun oublier(prevenir: Boolean = true) {
        val l = liaison; if (prevenir) l?.envoyer(paquet("pair", "pair" to false))
        Reglages.pc = null; Etat.pc = null; Etat.lien = Lien.AUCUN; Etat.aRetirer = emptyList(); Etat.presse = ""
        bricoles.execute { Thread.sleep(400); l?.fermer() }
        c.stopService(Intent(c, LienService::class.java)); reveiller()
    }

    // ---- ce qui arrive
    private fun bonjour(l: Liaison) {
        batterie(); l.envoyer(paquet("mpris.request", "requestPlayerList" to true)); Photos.reveiller(); LienService.rafraichir()
    }
    private fun recevoir(l: Liaison, p: Paquet) {
        val b = p.corps
        if (p.type == "kdeconnect.pair") { val r = reponse; if (r != null) r.offer(b.optBoolean("pair")) else if (!b.optBoolean("pair") && Etat.pc?.id == l.pc.id) oublier(false); return }
        if (Etat.pc?.id != l.pc.id && reponse == null) return
        when (p.type.removePrefix("kdeconnect.")) {
            "battery" -> Etat.batteriePc = b.optInt("currentCharge", -1)
            "mpris" -> musique(l, b)
            "clipboard", "clipboard.connect" -> b.optString("content").takeIf { it.isNotEmpty() && it != "null" }?.let { s ->
                // à chaque connexion, le PC redonne son presse-papiers : un texte déjà reçu ne remplace pas ce qui a été copié depuis
                val vu = s.hashCode() == Reglages.presse; Etat.presse = s
                if (p.type.endsWith("connect") && (b.optLong("timestamp") == 0L || vu)) return
                Reglages.presse = s.hashCode(); copier(s)
            }
            "findmyphone.request" -> Sonnerie.basculer(c)
            "share.request" -> bricoles.execute { recevoirPartage(l, p) }
            "notification.request" -> if (b.optBoolean("request")) Ecoute.toutEnvoyer() else b.optString("cancel").takeIf { it.isNotEmpty() }?.let(Ecoute::retirer)
            "notification.reply" -> Ecoute.repondre(b.optString("requestReplyId"), b.optString("message"))
            "notification.action" -> Ecoute.agir(b.optString("key"), b.optString("action"))
        }
    }
    private fun copier(s: String) = android.os.Handler(c.mainLooper).post { pressePosee = s; c.getSystemService(ClipboardManager::class.java).setPrimaryClip(ClipData.newPlainText("PC", s)) }.let {}
    private fun musique(l: Liaison, b: JSONObject) {
        b.optJSONArray("playerList")?.let { a ->
            val noms = List(a.length()) { a.getString(it) }
            if (Etat.musique?.lecteur !in noms) Etat.musique = null
            noms.forEach { l.envoyer(paquet("mpris.request", "player" to it, "requestNowPlaying" to true, "requestVolume" to true)) }; return
        }
        val nom = b.optString("player"); if (nom.isEmpty()) return
        val avant = Etat.musique
        val joue = b.optBoolean("isPlaying", avant?.takeIf { it.lecteur == nom }?.joue ?: false)
        // plusieurs lecteurs : on montre celui qui joue
        if (avant != null && avant.lecteur != nom && !joue) return
        val a = avant?.takeIf { it.lecteur == nom } ?: Musique(nom, "", "", false)
        val m = a.copy(titre = b.optString("title", a.titre).ifEmpty { a.titre }, artiste = if (b.has("artist")) b.optString("artist") else a.artiste, joue = joue, volume = b.optInt("volume", a.volume))
        Etat.musique = m.takeIf { it.titre.isNotEmpty() }
    }
    private fun recevoirPartage(l: Liaison, p: Paquet) {
        val b = p.corps
        if (b.has("filename")) poser(b.getString("filename"), p.taille) { f, avance -> if (p.taille > 0) l.recevoirContenu(p, avance, f) }
        else if (b.has("text")) { val s = b.getString("text"); Etat.presse = s; copier(s); Notifs.montrer(c, t("Texte reçu du PC", "Text from your PC"), s, null)
        } else if (b.has("url")) { val u = Uri.parse(b.getString("url")); if (u.toString() == "bismo://ordres") Photos.reveiller() else if (u.scheme == "http" || u.scheme == "https") Notifs.montrer(c, t("Page envoyée par le PC", "Page from your PC"), u.toString(), Intent(Intent.ACTION_VIEW, u)) }
    }
    /** Range un fichier dans Téléchargements, puis Bismo. Coupé en route, il n'en reste rien. */
    private fun poser(brut: String, taille: Long, ecrire: (OutputStream, (Long) -> Unit) -> Unit): Boolean {
        val nom = brut.substringAfterLast('/').ifEmpty { "fichier" }; val type = URLConnection.guessContentTypeFromName(nom) ?: "application/octet-stream"; val r = c.contentResolver
        val uri = r.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, ContentValues().apply { put(MediaStore.Downloads.DISPLAY_NAME, nom); put(MediaStore.Downloads.MIME_TYPE, type); put(MediaStore.Downloads.RELATIVE_PATH, "Download/Bismo"); put(MediaStore.Downloads.IS_PENDING, 1) }) ?: return false
        try {
            r.openFileDescriptor(uri, "w")!!.use { d -> val f = FileOutputStream(d.fileDescriptor); ecrire(f) { Etat.transfert = Transfert(nom, false, it.toFloat() / maxOf(1, taille)) }; f.flush(); d.fileDescriptor.sync() } // le PC va peut-être retirer l'original
            r.update(uri, ContentValues().apply { put(MediaStore.Downloads.IS_PENDING, 0) }, null, null)
            android.os.Handler(c.mainLooper).post { Etat.recus.add(0, Recu(nom, uri.toString(), type, taille)); while (Etat.recus.size > 30) Etat.recus.removeAt(30); Reglages.recus = Etat.recus.toList() }
            Notifs.montrer(c, nom, t("Reçu du PC", "Received from your PC"), ouvrir(uri, type)); return true
        } catch (e: Exception) { noter("réception", e); r.delete(uri, null, null); Etat.message = t("« $nom » n’est pas arrivé en entier.", "“$nom” didn’t arrive completely."); return false } finally { Etat.transfert = null }
    }
    /** Un fichier que le PC retirera de chez lui : on ne confirme que si l'empreinte est la bonne. */
    fun recevoirFichier(l: Liaison, o: JSONObject) {
        val jeton = o.getString("jeton"); val sha = o.getString("sha"); val taille = o.getLong("taille")
        val la = poser(o.getString("nom"), taille) { f, avance ->
            val h = MessageDigest.getInstance("SHA-256"); var n = 0L
            demander(l.pc, l.adresse, "GET", "/fichier/$jeton", patience = 60_000, lire = { e -> val m = ByteArray(64 shl 10); while (true) { val k = e.read(m); if (k < 0) break; f.write(m, 0, k); h.update(m, 0, k); n += k; avance(n) } })
            if (n != taille || h.digest().hexa() != sha) throw IOException("abîmé en route")
        }
        if (la) runCatching { demander(l.pc, l.adresse, "POST", "/fichier/$jeton/recu", JSONObject().put("sha", sha)) }.onFailure { noter("confirmer", it) }
    }
    fun ouvrir(uri: Uri, type: String) = Intent(Intent.ACTION_VIEW).setDataAndType(uri, type).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)

    // ---- ce qui part
    /**
     * Souris et clavier. KDE Connect ouvre sa télécommande au premier geste et la bloque pour de bon s'il est occupé à cet instant,
     * comme juste après la connexion : on attend qu'il soit au calme, puis qu'elle soit ouverte. Rien ne se perd, tout attend dans la file.
     */
    fun telecommande(vararg champs: Pair<String, Any?>) {
        val touche = champs.any { it.first == "key" || it.first == "specialKey" }
        if (liaison == null && !touche) return
        gestes.execute {
            // ce qu'on tape pendant que la liaison revient n'est pas perdu ; au-delà, il arriverait par surprise
            var n = 0; while (touche && liaison == null && Etat.pc != null && n++ < 80 && SystemClock.elapsedRealtime() - abandon > 3000) Thread.sleep(100)
            val l = liaison ?: run { if (touche) abandon = SystemClock.elapsedRealtime(); return@execute }
            if (prete !== l) {
                Thread.sleep((2500 - (SystemClock.elapsedRealtime() - l.depuis)).coerceIn(0, 2500))
                l.envoyer(paquet("mousepad.request", "dx" to 0, "dy" to 0)); Thread.sleep(700); prete = l
            }
            l.envoyer(paquet("mousepad.request", *champs))
        }
    }
    private val gestes = Executors.newSingleThreadExecutor()
    private var prete: Liaison? = null
    private var abandon = -10_000L

    fun dire(type: String, vararg champs: Pair<String, Any?>) { liaison?.envoyer(paquet(type, *champs)) }
    fun musiqueAction(a: String) { Etat.musique?.let { dire("mpris.request", "player" to it.lecteur, "action" to a) } }
    fun batterie(i: Intent? = c.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))) {
        i ?: return
        val n = i.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) * 100 / maxOf(1, i.getIntExtra(BatteryManager.EXTRA_SCALE, 100)); val branche = i.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0) != 0
        dire("battery", "currentCharge" to n, "isCharging" to branche, "thresholdEvent" to if (n <= 15 && !branche) 1 else 0)
    }
    fun envoyerTexte(s: String): Boolean { val l = liaison ?: return false; l.envoyer(paquet("clipboard", "content" to s)); return true }
    /** Envoie ce qui est dans le presse-papiers du téléphone. Android ne le laisse lire que quand l'app est à l'écran. */
    fun envoyerPresse(): Boolean {
        val s = c.getSystemService(ClipboardManager::class.java).primaryClip?.takeIf { it.itemCount > 0 }?.getItemAt(0)?.coerceToText(c)?.toString()
        if (s.isNullOrEmpty()) { Etat.message = t("Tu n’as rien copié pour l’instant.", "You haven’t copied anything yet."); return false }
        return envoyerTexte(s).also { if (it) Etat.message = t("C’est sur le PC, prêt à coller.", "It’s on your PC, ready to paste.") }
    }
    /** Avec « retirer », le PC vérifie chaque fichier avant qu'on touche à l'original. */
    fun envoyerFichiers(uris: List<Uri>, retirer: Boolean = false, fini: (Int) -> Unit = {}) {
        envois.execute {
            val la = ArrayList<Uri>()
            for (u in uris) try { envoyerUn(u, retirer); la += u } catch (e: Exception) { noter("envoi", e) }
            val ok = la.size; Etat.transfert = null
            Etat.message = if (ok == uris.size) (if (ok == 1) t("C’est dans Téléchargements, sur le PC.", "It’s in Downloads, on your PC.") else t("$ok fichiers sont dans Téléchargements, sur le PC.", "$ok files are in Downloads, on your PC.")) else t("${uris.size - ok} fichier(s) ne sont pas partis. Réessaie près du PC.", "${uris.size - ok} file(s) weren’t sent. Try again near your PC.")
            if (retirer && ok > 0) Photos.retirer(la).let { if (it.isNotEmpty()) Etat.aRetirer = Etat.aRetirer + it }
            fini(ok)
        }
    }
    private fun envoyerUn(u: Uri, verifie: Boolean) {
        val l = liaison ?: throw IOException("pas relié"); val r = c.contentResolver
        var nom = "fichier"; var taille = -1L
        r.query(u, arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE), null, null, null)?.use { if (it.moveToFirst()) { it.getString(0)?.let { n -> nom = n }; if (!it.isNull(1)) taille = it.getLong(1) } }
        val ouvrir: () -> InputStream = { Photos.ouvrir(u) }
        if (verifie) {
            val h = MessageDigest.getInstance("SHA-256"); var n = 0L
            ouvrir().use { e -> val m = ByteArray(64 shl 10); while (true) { val k = e.read(m); if (k < 0) break; h.update(m, 0, k); n += k } }
            Etat.transfert = Transfert(nom, true, 0f)
            demander(l.pc, l.adresse, "PUT", "/fichiers/" + code(nom), entetes = mapOf("X-Sha256" to h.digest().hexa()), taille = n, patience = 120_000, avance = { Etat.transfert = Transfert(nom, true, it.toFloat() / maxOf(1, n)) }, source = ouvrir); return
        }
        var copie: File? = null
        if (taille <= 0) { copie = File.createTempFile("envoi", null, c.cacheDir); ouvrir().use { e -> copie.outputStream().use { e.copyTo(it) } }; taille = copie.length() }
        try {
            val corps = JSONObject().put("filename", nom).put("numberOfFiles", 1).put("totalPayloadSize", taille)
            if (taille == 0L) l.envoyer(Paquet("kdeconnect.share.request", corps))
            else l.envoyerContenu("kdeconnect.share.request", corps, taille, avance = { Etat.transfert = Transfert(nom, true, it.toFloat() / taille) }, source = { copie?.inputStream() ?: ouvrir() })
        } finally { copie?.delete() }
    }

    // ---- bismo-lien, notre petit serveur sur le PC
    class Refus : IOException("refusé")
    fun demander(pc: Pc, adresse: String, methode: String, chemin: String, corps: Any? = null, avecCle: Boolean = true, entetes: Map<String, String> = emptyMap(), taille: Long = -1, patience: Int = 20_000, avance: (Long) -> Unit = {}, lire: ((InputStream) -> Unit)? = null, source: (() -> InputStream)? = null): String {
        val h = (URL("https://$adresse:${pc.portLien}$chemin").openConnection() as HttpsURLConnection).apply {
            sslSocketFactory = Cle.fabrique(pc.empreinte, avecCle)
            hostnameVerifier = peuImporte // le nom ne compte pas : l'empreinte du certificat est déjà vérifiée
            connectTimeout = 4000; readTimeout = patience; requestMethod = methode; entetes.forEach { (k, v) -> setRequestProperty(k, v) }
        }
        try {
            if (source != null) { h.doOutput = true; h.setFixedLengthStreamingMode(taille); source().use { e -> h.outputStream.use { s -> val m = ByteArray(64 shl 10); var n = 0L; while (true) { val k = e.read(m); if (k < 0) break; s.write(m, 0, k); n += k; avance(n) } } } }
            else if (corps != null) { h.doOutput = true; h.outputStream.use { it.write(corps.toString().toByteArray()) } }
            if (h.responseCode == HttpURLConnection.HTTP_FORBIDDEN) throw Refus()
            if (h.responseCode !in 200..299) throw IOException("réponse ${h.responseCode}")
            if (lire != null) { h.inputStream.use(lire); return "" }
            return h.inputStream.use { it.readBytes().decodeToString() }
        } catch (e: IOException) { h.disconnect(); throw e }
    }
    private val peuImporte = javax.net.ssl.HostnameVerifier { _, _ -> true }
    fun code(s: String): String = URLEncoder.encode(s, "UTF-8").replace("+", "%20")
}
