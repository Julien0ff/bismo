package me.thefoxy.bismo

import android.Manifest
import android.content.ContentUris
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import org.json.JSONArray
import org.json.JSONObject
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.TimeUnit

data class Photo(val id: Long, val nom: String, val taille: Long, val date: Long) { val uri: Uri get() = ContentUris.withAppendedId(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, id) }

/** Copie sur le PC les photos prises avec l'appareil. Rien n'est jamais effacé, ni ici ni là-bas. */
object Photos {
    val permission = if (Build.VERSION.SDK_INT >= 33) Manifest.permission.READ_MEDIA_IMAGES else Manifest.permission.READ_EXTERNAL_STORAGE
    fun permises() = Bismo.app.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED
    private val reveil = LinkedBlockingQueue<Unit>(1)
    private var fil: Thread? = null

    @Synchronized fun reveiller() {
        reveil.offer(Unit)
        if (fil?.isAlive != true) fil = Thread(::boucle, "photos").apply { isDaemon = true; priority = Thread.MIN_PRIORITY; start() }
    }
    private fun boucle() { while (true) { reveil.take(); while (reveil.poll(2, TimeUnit.SECONDS) != null) { /* plusieurs photos d'affilée */ }; runCatching { ranger() }.onFailure { noter("photos", it) } } }

    fun lister(max: Int = Int.MAX_VALUE): List<Photo> {
        if (!permises()) return emptyList()
        val m = MediaStore.Images.Media.EXTERNAL_CONTENT_URI; val l = ArrayList<Photo>()
        Bismo.app.contentResolver.query(m, arrayOf(MediaStore.Images.Media._ID, MediaStore.Images.Media.DISPLAY_NAME, MediaStore.Images.Media.SIZE, MediaStore.Images.Media.DATE_TAKEN, MediaStore.Images.Media.DATE_MODIFIED),
            "${MediaStore.Images.Media.RELATIVE_PATH} LIKE 'DCIM/%'", null, "${MediaStore.Images.Media.DATE_ADDED} DESC")?.use {
            while (it.moveToNext() && l.size < max) { val taille = it.getLong(2); if (taille > 0) l += Photo(it.getLong(0), it.getString(1) ?: continue, taille, it.getLong(3).takeIf { d -> d > 0 } ?: (it.getLong(4) * 1000)) }
        }
        return l
    }
    private fun ranger() {
        val l = Central.liaison ?: return; val toutes = lister(); Etat.photosTotal = toutes.size
        if (!permises()) return
        val manque = toutes.chunked(500).flatMap { lot ->
            val r = JSONArray(Central.demander(l.pc, l.adresse, "POST", "/photos/liste", JSONArray(lot.map { JSONObject().put("nom", it.nom).put("taille", it.taille).put("date", it.date) })))
            List(r.length()) { lot[r.getInt(it)] }
        }
        Etat.photosReste = manque.size
        if (!Reglages.photosAuto) return
        try {
            for ((i, p) in manque.withIndex()) {
                if (!Reglages.photosAuto || Central.liaison !== l) return
                Etat.transfert = Transfert(t("Photos", "Photos"), true, i.toFloat() / manque.size)
                try {
                    Central.demander(l.pc, l.adresse, "PUT", "/photos/" + Central.code(p.nom), entetes = mapOf("X-Date" to p.date.toString()), taille = p.taille) { Bismo.app.contentResolver.openInputStream(p.uri)!! }
                    Etat.photosReste = manque.size - i - 1
                } catch (e: Exception) { noter("photo ${p.nom}", e) }
            }
        } finally { if (Etat.transfert?.nom == "Photos") Etat.transfert = null }
    }
}
