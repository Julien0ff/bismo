package me.thefoxy.bismo

import android.Manifest
import android.content.ContentUris
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.net.Uri
import android.os.Build
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.util.Size
import org.json.JSONArray
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.util.concurrent.Executors

data class Photo(val id: Long, val nom: String, val taille: Long, val date: Long) { val uri: Uri get() = ContentUris.withAppendedId(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, id) }

/** La galerie, montrée au PC quand il la demande. Une photo ne part que si on la choisit, ici ou là-bas. */
object Photos {
    private val lecture = if (Build.VERSION.SDK_INT >= 33) Manifest.permission.READ_MEDIA_IMAGES else Manifest.permission.READ_EXTERNAL_STORAGE
    /** Sans la seconde, Android efface le lieu de prise de vue des photos qu'il nous donne. */
    val permissions = (if (Build.VERSION.SDK_INT >= 34) arrayOf(lecture, Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED) else arrayOf(lecture)) + Manifest.permission.ACCESS_MEDIA_LOCATION
    private fun a(p: String) = Bismo.app.checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED
    fun toutes() = a(lecture)
    fun permises() = toutes() || (Build.VERSION.SDK_INT >= 34 && a(Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED))
    fun entieres() = a(Manifest.permission.ACCESS_MEDIA_LOCATION)

    private val courts = Executors.newSingleThreadExecutor()
    private val longs = Executors.newSingleThreadExecutor() // une grosse photo ne bloque pas les vignettes

    /** Le PC a quelque chose à demander : on va chercher sa liste. */
    fun reveiller() { courts.execute { val l = Central.liaison ?: return@execute; runCatching { ordres(l) }.onFailure { noter("ordres", it) } } }
    private fun ordres(l: Liaison) {
        val file = JSONArray(Central.demander(l.pc, l.adresse, "POST", "/ordres", JSONObject()))
        for (k in 0 until file.length()) {
            val o = file.getJSONObject(k)
            runCatching { when (o.getString("quoi")) {
                "liste" -> envoyerListe(l)
                "vignettes" -> ids(o).forEach { id -> runCatching { envoyerVignette(l, id) }.onFailure { noter("vignette $id", it) } }
                "photos" -> longs.execute { envoyerPhotos(l, ids(o)) }
                "fichier" -> longs.execute { Central.recevoirFichier(l, o) }
            } }.onFailure { noter("ordre $o", it) }
        }
    }
    private fun ids(o: JSONObject) = o.getJSONArray("ids").let { a -> List(a.length()) { a.getLong(it) } }

    fun lister(max: Int = Int.MAX_VALUE): List<Photo> {
        if (!permises()) return emptyList()
        val m = MediaStore.Images.Media.EXTERNAL_CONTENT_URI; val l = ArrayList<Photo>()
        Bismo.app.contentResolver.query(m, arrayOf(MediaStore.Images.Media._ID, MediaStore.Images.Media.DISPLAY_NAME, MediaStore.Images.Media.SIZE, MediaStore.Images.Media.DATE_TAKEN, MediaStore.Images.Media.DATE_MODIFIED), null, null, "${MediaStore.Images.Media.DATE_ADDED} DESC")?.use {
            while (it.moveToNext() && l.size < max) { val taille = it.getLong(2); if (taille > 0) l += Photo(it.getLong(0), it.getString(1) ?: continue, taille, it.getLong(3).takeIf { d -> d > 0 } ?: (it.getLong(4) * 1000)) }
        }
        return l
    }
    private fun envoyerListe(l: Liaison) {
        fun dire(o: JSONObject) = Central.demander(l.pc, l.adresse, "POST", "/galerie/liste", o)
        if (!permises()) { dire(JSONObject().put("refus", true)); return }
        val lots = lister().chunked(1000).ifEmpty { listOf(emptyList()) }
        lots.forEachIndexed { k, lot -> dire(JSONObject().put("debut", k == 0).put("fin", k == lots.lastIndex).put("photos", JSONArray(lot.map { JSONObject().put("id", it.id).put("nom", it.nom).put("taille", it.taille).put("date", maxOf(0, it.date)) }))) }
    }
    private fun uri(id: Long) = ContentUris.withAppendedId(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, id)
    private fun envoyerVignette(l: Liaison, id: Long) {
        val b = ByteArrayOutputStream().also { Bismo.app.contentResolver.loadThumbnail(uri(id), Size(360, 360), null).compress(Bitmap.CompressFormat.JPEG, 82, it) }.toByteArray()
        Central.demander(l.pc, l.adresse, "PUT", "/galerie/vignette/$id", taille = b.size.toLong()) { b.inputStream() }
    }
    private fun envoyerPhotos(l: Liaison, ids: List<Long>) {
        val voulues = ids.toSet(); val photos = lister().filter { it.id in voulues }
        try {
            for ((k, p) in photos.withIndex()) {
                Etat.transfert = Transfert(p.nom, true, k.toFloat() / photos.size)
                runCatching { Central.demander(l.pc, l.adresse, "PUT", "/photos/" + Central.code(p.nom), entetes = mapOf("X-Date" to p.date.toString(), "X-Id" to p.id.toString()), taille = p.taille) { ouvrir(p.uri) } }.onFailure { noter("photo ${p.nom}", it) }
            }
        } finally { Etat.transfert = null }
    }
    /** La photo telle qu'elle a été prise, lieu compris si c'est permis. */
    fun ouvrir(u: Uri) = Bismo.app.contentResolver.openInputStream(if (estPhoto(u) && entieres()) MediaStore.setRequireOriginal(u) else u) ?: throw IOException("illisible")
    private fun estPhoto(u: Uri) = u.authority == MediaStore.AUTHORITY && u.pathSegments.getOrNull(1) == "images"

    // ---- retirer du téléphone ce qui est arrivé
    val retirable = Build.VERSION.SDK_INT >= 30
    /** Un document choisi peut être supprimé tout de suite. Pour une photo, Android pose lui-même la question : on rend celles-là. */
    fun retirer(uris: List<Uri>): List<Uri> {
        val (docs, photos) = uris.partition { DocumentsContract.isDocumentUri(Bismo.app, it) }; var rate = 0
        for (d in docs) if (runCatching { DocumentsContract.deleteDocument(Bismo.app.contentResolver, d) }.onFailure { noter("supprimer", it) }.getOrDefault(false) != true) rate++
        if (rate > 0) Etat.message = t("C’est sur le PC. $rate original(aux) à supprimer toi-même : l’app qui les range ne le permet pas.", "It’s on your PC. You’ll have to delete $rate original(s) yourself: the app storing them doesn’t allow it.")
        return photos.filter(::estPhoto)
    }
}
