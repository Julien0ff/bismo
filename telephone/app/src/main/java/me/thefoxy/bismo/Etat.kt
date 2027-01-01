package me.thefoxy.bismo

import android.app.Application
import android.content.Context
import android.content.SharedPreferences
import android.os.Build
import android.provider.Settings
import android.util.Log
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import org.json.JSONArray
import org.json.JSONObject
import java.util.Locale
import java.util.UUID

fun noter(quoi: String, e: Throwable? = null) { if (BuildConfig.DEBUG) Log.i("bismo", quoi, e) }
fun t(fr: String, en: String) = if (Locale.getDefault().language == "fr") fr else en

class Bismo : Application() {
    override fun onCreate() { super.onCreate(); app = this; Reglages.ouvrir(this); Etat.pc = Reglages.pc; Etat.recus.addAll(Reglages.recus) }
    companion object { lateinit var app: Bismo }
}

/** Ce qui reste d'une fois sur l'autre. */
object Reglages {
    private lateinit var p: SharedPreferences
    fun ouvrir(c: Context) { p = c.getSharedPreferences("bismo", Context.MODE_PRIVATE) }
    val id: String get() = p.getString("id", null) ?: UUID.randomUUID().toString().replace("-", "").also { p.edit().putString("id", it).commit() }
    val nom: String by lazy {
        val brut = Settings.Global.getString(Bismo.app.contentResolver, Settings.Global.DEVICE_NAME) ?: Build.MODEL
        brut.replace(Regex("[\"',;:.!?()\\[\\]<>]"), "").trim().take(32).ifEmpty { "Android" }
    }
    var pc: Pc? get() = Pc.lire(p.getString("pc", null)); set(v) = p.edit().putString("pc", v?.json()).apply()
    private val _retirer by lazy { mutableStateOf(p.getBoolean("retirer", false)) }
    /** Supprimer du téléphone ce qui est bien arrivé sur le PC. */
    var retirer: Boolean get() = _retirer.value; set(v) { _retirer.value = v; p.edit().putBoolean("retirer", v).apply() }
    var recus: List<Recu>
        get() = runCatching { JSONArray(p.getString("recus", "[]")).run { List(length()) { getJSONObject(it).run { Recu(getString("nom"), getString("uri"), getString("type"), getLong("taille")) } } } }.getOrDefault(emptyList())
        set(v) = p.edit().putString("recus", JSONArray(v.map { JSONObject().put("nom", it.nom).put("uri", it.uri).put("type", it.type).put("taille", it.taille) }).toString()).apply()
    /** Empreinte du dernier texte copié venu du PC : le texte lui-même n'est pas gardé. */
    var presse: Int get() = p.getInt("presse", 0); set(v) = p.edit().putInt("presse", v).apply()
    var muettes: Set<String> get() = p.getStringSet("muettes", emptySet())!!.toSet(); set(v) = p.edit().putStringSet("muettes", v).apply()
}

data class Recu(val nom: String, val uri: String, val type: String, val taille: Long)
data class Musique(val lecteur: String, val titre: String, val artiste: String, val joue: Boolean, val volume: Int = -1)
data class Transfert(val nom: String, val versPc: Boolean, val part: Float)
data class Avis(val cle: String, val appli: String, val paquet: String, val titre: String, val texte: String)
enum class Lien { AUCUN, CHERCHE, RELIE }

/** Ce que l'écran montre. Peut être écrit depuis n'importe quel fil. */
object Etat {
    var pc by mutableStateOf<Pc?>(null)
    var lien by mutableStateOf(Lien.AUCUN)
    var batteriePc by mutableStateOf(-1)
    var musique by mutableStateOf<Musique?>(null)
    var transfert by mutableStateOf<Transfert?>(null)
    var presse by mutableStateOf("")            // dernier texte copié sur le PC
    var message by mutableStateOf<String?>(null) // petit mot passager
    var aRetirer by mutableStateOf(emptyList<android.net.Uri>()) // arrivées sur le PC, Android doit encore demander pour les supprimer
    var sonne by mutableStateOf(false)
    val recus = mutableStateListOf<Recu>()
    val avis = mutableStateListOf<Avis>()
}
