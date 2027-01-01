package me.thefoxy.bismo

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import org.json.JSONArray
import org.json.JSONObject
import java.io.BufferedInputStream
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.io.InputStream
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.Socket
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.MessageDigest
import java.security.Principal
import java.security.PrivateKey
import java.security.cert.CertificateException
import java.security.cert.X509Certificate
import java.security.spec.ECGenParameterSpec
import java.util.concurrent.Executors
import javax.net.ssl.SSLContext
import javax.net.ssl.SSLEngine
import javax.net.ssl.SSLSocket
import javax.net.ssl.X509ExtendedKeyManager
import javax.net.ssl.X509ExtendedTrustManager
import javax.security.auth.x500.X500Principal

// Le langage de KDE Connect, version 8 : une ligne de JSON par message, dans une connexion chiffrée.
class Paquet(val type: String, val corps: JSONObject = JSONObject(), val taille: Long = 0, val port: Int = 0) {
    fun ligne(): ByteArray {
        val o = JSONObject().put("id", System.currentTimeMillis()).put("type", type).put("body", corps)
        if (taille > 0) o.put("payloadSize", taille).put("payloadTransferInfo", JSONObject().put("port", port))
        return (o.toString() + "\n").toByteArray()
    }
    companion object {
        fun lire(s: String): Paquet? = runCatching {
            val o = JSONObject(s)
            Paquet(o.getString("type"), o.optJSONObject("body") ?: JSONObject(), o.optLong("payloadSize"), o.optJSONObject("payloadTransferInfo")?.optInt("port") ?: 0)
        }.getOrNull()
    }
}
fun paquet(type: String, vararg champs: Pair<String, Any?>) = Paquet("kdeconnect.$type", JSONObject().apply { champs.forEach { put(it.first, it.second) } })

fun X509Certificate.empreinte(): String = MessageDigest.getInstance("SHA-256").digest(encoded).hexa()
fun ByteArray.hexa() = joinToString("") { "%02x".format(it) }

/** Notre identité : la clé est fabriquée dans la puce du téléphone et n'en sort jamais. */
object Cle {
    private const val NOM = "bismo-lien"
    private val coffre by lazy { KeyStore.getInstance("AndroidKeyStore").apply { load(null) } }

    @Synchronized fun certificat(): X509Certificate {
        (coffre.getCertificate(NOM) as? X509Certificate)?.let { return it }
        KeyPairGenerator.getInstance(KeyProperties.KEY_ALGORITHM_EC, "AndroidKeyStore").apply {
            initialize(KeyGenParameterSpec.Builder(NOM, KeyProperties.PURPOSE_SIGN or KeyProperties.PURPOSE_VERIFY)
                .setAlgorithmParameterSpec(ECGenParameterSpec("secp256r1"))
                .setDigests(KeyProperties.DIGEST_NONE, KeyProperties.DIGEST_SHA256, KeyProperties.DIGEST_SHA384, KeyProperties.DIGEST_SHA512)
                .setCertificateSubject(X500Principal("CN=${Reglages.id}, OU=Bismo Connect, O=Bismo")).build())
        }.generateKeyPair()
        return coffre.getCertificate(NOM) as X509Certificate
    }

    /** N'accepte qu'un seul certificat : celui dont l'empreinte était dans le QR code. */
    fun contexte(empreinte: String, avecCle: Boolean = true): SSLContext = prets.getOrPut("$empreinte$avecCle") { fabriquer(empreinte, avecCle) }
    /** Toujours le même objet pour un PC : sans ça, Android rouvre une connexion chiffrée à chaque demande. */
    fun fabrique(empreinte: String, avecCle: Boolean): javax.net.ssl.SSLSocketFactory = fabriques.getOrPut("$empreinte$avecCle") { contexte(empreinte, avecCle).socketFactory }
    private val fabriques = java.util.concurrent.ConcurrentHashMap<String, javax.net.ssl.SSLSocketFactory>()
    private val prets = java.util.concurrent.ConcurrentHashMap<String, SSLContext>()
    private fun fabriquer(empreinte: String, avecCle: Boolean): SSLContext {
        val cert = certificat(); val cle = coffre.getKey(NOM, null) as PrivateKey
        val km = object : X509ExtendedKeyManager() {
            override fun getClientAliases(t: String?, i: Array<Principal>?) = arrayOf(NOM)
            override fun getServerAliases(t: String?, i: Array<Principal>?) = arrayOf(NOM)
            override fun chooseClientAlias(t: Array<String>?, i: Array<Principal>?, s: Socket?) = NOM
            override fun chooseServerAlias(t: String?, i: Array<Principal>?, s: Socket?) = if (t?.startsWith("EC") == true) NOM else null
            override fun chooseEngineClientAlias(t: Array<String>?, i: Array<Principal>?, e: SSLEngine?) = NOM
            override fun chooseEngineServerAlias(t: String?, i: Array<Principal>?, e: SSLEngine?) = if (t?.startsWith("EC") == true) NOM else null
            override fun getCertificateChain(a: String?) = arrayOf(cert)
            override fun getPrivateKey(a: String?) = cle
        }
        val tm = object : X509ExtendedTrustManager() {
            fun voir(c: Array<out X509Certificate>?) { // le QR code n'en donne que les 128 premiers bits ; ensuite on garde l'empreinte entière
                if (empreinte.length < 32 || c.isNullOrEmpty() || !c[0].empreinte().startsWith(empreinte)) throw CertificateException("ce n'est pas le bon PC") }
            override fun checkClientTrusted(c: Array<out X509Certificate>?, a: String?) = voir(c)
            override fun checkServerTrusted(c: Array<out X509Certificate>?, a: String?) = voir(c)
            override fun checkClientTrusted(c: Array<out X509Certificate>?, a: String?, s: Socket?) = voir(c)
            override fun checkServerTrusted(c: Array<out X509Certificate>?, a: String?, s: Socket?) = voir(c)
            override fun checkClientTrusted(c: Array<out X509Certificate>?, a: String?, e: SSLEngine?) = voir(c)
            override fun checkServerTrusted(c: Array<out X509Certificate>?, a: String?, e: SSLEngine?) = voir(c)
            override fun getAcceptedIssuers() = emptyArray<X509Certificate>()
        }
        return SSLContext.getInstance("TLS").apply { init(if (avecCle) arrayOf(km) else null, arrayOf(tm), null) }
    }

    fun chiffrer(s: Socket, empreinte: String, serveur: Boolean): SSLSocket =
        (contexte(empreinte).socketFactory.createSocket(s, s.inetAddress.hostAddress, s.port, true) as SSLSocket).apply {
            useClientMode = !serveur
            if (serveur) needClientAuth = true
            soTimeout = 8000
            val t0 = System.nanoTime(); startHandshake(); noter("chiffré en ${(System.nanoTime() - t0) / 1000000} ms")
            session.peerCertificates // lève une erreur si l'autre n'a rien présenté
        }
}

data class Pc(val id: String, val nom: String, val empreinte: String, val adresses: List<String>, val port: Int, val portLien: Int) {
    fun json(): String = JSONObject().put("id", id).put("nom", nom).put("empreinte", empreinte).put("adresses", JSONArray(adresses)).put("port", port).put("portLien", portLien).toString()
    companion object {
        fun lire(s: String?): Pc? = s?.let { runCatching { JSONObject(it).run { Pc(getString("id"), getString("nom"), getString("empreinte"), getJSONArray("adresses").run { List(length()) { i -> getString(i) } }, getInt("port"), getInt("portLien")) } }.getOrNull() }
    }
}

const val VERSION = 8
private val RECUS = listOf("notification.request", "notification.reply", "notification.action", "share.request", "clipboard", "clipboard.connect", "findmyphone.request", "mpris", "battery", "mousepad.keyboardstate", "lock").filter { Ecoute.POSSIBLE || !it.startsWith("notification") }
private val ENVOYES = listOf("notification", "share.request", "clipboard", "battery", "mpris.request", "mousepad.request", "lock.request").filter { Ecoute.POSSIBLE || it != "notification" }

/** Une connexion ouverte avec le PC. */
class Liaison(val pc: Pc, val adresse: String, private val recu: (Liaison, Paquet) -> Unit, private val coupee: (Liaison) -> Unit) {
    private val prise: SSLSocket
    private val entree: BufferedInputStream
    val depuis = android.os.SystemClock.elapsedRealtime()
    private val ecrivain = Executors.newSingleThreadExecutor()
    @Volatile var ouverte = true; private set
    val nomPc: String
    val empreinte: String

    init {
        val brute = Socket()
        try {
            Cle.contexte(pc.empreinte) // prêt d'avance : KDE Connect ne laisse qu'une seconde pour tout chiffrer
            brute.connect(InetSocketAddress(adresse, pc.port), 4000)
            brute.tcpNoDelay = true; brute.keepAlive = true
            brute.getOutputStream().write(paquet("identity", "deviceId" to Reglages.id, "deviceName" to Reglages.nom, "protocolVersion" to VERSION, "targetDeviceId" to pc.id, "targetProtocolVersion" to VERSION).ligne())
            // chez KDE Connect, celui qui ouvre la connexion joue le serveur pour le chiffrement
            prise = Cle.chiffrer(brute, pc.empreinte, serveur = true)
            prise.outputStream.write(paquet("identity", "deviceId" to Reglages.id, "deviceName" to Reglages.nom, "deviceType" to "phone", "protocolVersion" to VERSION,
                "incomingCapabilities" to JSONArray(RECUS.map { "kdeconnect.$it" }), "outgoingCapabilities" to JSONArray(ENVOYES.map { "kdeconnect.$it" })).ligne())
            entree = BufferedInputStream(prise.inputStream)
            val lui = lireLigne(entree, 8192)?.let(Paquet::lire) ?: throw IOException("pas d'identité")
            if (lui.type != "kdeconnect.identity" || lui.corps.optString("deviceId") != pc.id) throw IOException("ce n'est pas le bon PC")
            nomPc = lui.corps.optString("deviceName", pc.nom)
            empreinte = (prise.session.peerCertificates[0] as X509Certificate).empreinte()
            prise.soTimeout = 0
        } catch (e: Throwable) { runCatching { brute.close() }; throw e }
    }

    /** À appeler une fois l'objet rangé : les réponses peuvent arriver tout de suite. */
    fun ecouter() {
        Thread({
            try { while (true) { val l = lireLigne(entree, 8 shl 20) ?: break; Paquet.lire(l)?.let { p -> runCatching { recu(this, p) }.onFailure { noter("message ${p.type}", it) } } } } catch (_: IOException) {}
            fermer()
        }, "lecture").start()
    }

    fun envoyer(p: Paquet) { if (ouverte) runCatching { ecrivain.execute { try { prise.outputStream.write(p.ligne()) } catch (_: IOException) { fermer() } } } }

    /** Envoie un contenu : le PC vient le chercher sur un port qu'on ouvre juste pour lui. */
    fun envoyerContenu(type: String, corps: JSONObject, taille: Long, attente: Int = 30000, avance: (Long) -> Unit = {}, source: () -> InputStream) {
        val porte = (1739..1764).firstNotNullOfOrNull { runCatching { ServerSocket(it) }.getOrNull() } ?: throw IOException("aucun port libre")
        porte.use {
            it.soTimeout = attente
            envoyer(Paquet(type, corps, taille, it.localPort))
            val brute = it.accept()
            Cle.chiffrer(brute, pc.empreinte, serveur = true).use { s ->
                s.soTimeout = 0
                source().use { f ->
                    val t = ByteArray(64 shl 10); var fait = 0L
                    while (true) { val n = f.read(t); if (n < 0) break; s.outputStream.write(t, 0, n); fait += n; avance(fait) }
                    if (fait != taille) throw IOException("le fichier a changé pendant l'envoi")
                }
                s.outputStream.flush()
            }
        }
    }

    /** Va chercher un contenu annoncé par le PC. */
    fun recevoirContenu(p: Paquet, avance: (Long) -> Unit = {}, vers: java.io.OutputStream) {
        val brute = Socket().apply { connect(InetSocketAddress(adresse, p.port), 8000) }
        Cle.chiffrer(brute, pc.empreinte, serveur = false).use { s ->
            s.soTimeout = 30000
            val t = ByteArray(64 shl 10); var fait = 0L
            while (fait < p.taille) { val n = s.inputStream.read(t, 0, minOf(t.size.toLong(), p.taille - fait).toInt()); if (n < 0) throw IOException("envoi interrompu"); vers.write(t, 0, n); fait += n; avance(fait) }
        }
    }

    fun fermer() {
        synchronized(this) { if (!ouverte) return; ouverte = false }
        ecrivain.shutdown(); Thread { runCatching { prise.close() } }.start(); coupee(this)
    }

    private fun lireLigne(f: InputStream, max: Int): String? {
        val b = ByteArrayOutputStream()
        while (true) { val c = f.read(); if (c < 0) return null; if (c == 10) return b.toString("UTF-8"); b.write(c); if (b.size() > max) throw IOException("message trop long") }
    }
}
