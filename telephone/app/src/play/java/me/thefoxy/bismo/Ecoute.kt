package me.thefoxy.bismo

import android.app.Notification
import android.app.RemoteInput
import android.content.ComponentName
import android.content.Intent
import android.graphics.Bitmap
import android.os.Bundle
import android.provider.Settings
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import androidx.core.graphics.drawable.toBitmap
import org.json.JSONArray
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.security.MessageDigest
import java.util.concurrent.Executors

/** Montre les notifications du téléphone sur le PC, si on l'a autorisé. */
class Ecoute : NotificationListenerService() {
    override fun onListenerConnected() { moi = this; toutEnvoyer() }
    override fun onListenerDisconnected() { moi = null; Etat.avis.clear() }
    override fun onNotificationPosted(s: StatusBarNotification) = fil.execute { runCatching { envoyer(s, false) }.onFailure { noter("notif", it) } }
    override fun onNotificationRemoved(s: StatusBarNotification) { Etat.avis.removeAll { it.cle == s.key }; Central.dire("notification", "id" to s.key, "isCancel" to true) }

    private fun utile(s: StatusBarNotification): Boolean {
        val n = s.notification
        return s.packageName != packageName && s.isClearable && n.flags and (Notification.FLAG_GROUP_SUMMARY or Notification.FLAG_FOREGROUND_SERVICE or Notification.FLAG_LOCAL_ONLY) == 0 && n.visibility != Notification.VISIBILITY_SECRET
    }
    private fun envoyer(s: StatusBarNotification, ancienne: Boolean) {
        if (!utile(s)) return
        val n = s.notification; val x = n.extras
        val appli = runCatching { packageManager.getApplicationLabel(packageManager.getApplicationInfo(s.packageName, 0)).toString() }.getOrDefault(s.packageName)
        val titre = x.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty(); val texte = (x.getCharSequence(Notification.EXTRA_BIG_TEXT) ?: x.getCharSequence(Notification.EXTRA_TEXT))?.toString().orEmpty()
        if (titre.isEmpty() && texte.isEmpty()) return
        // l'écran se met à jour sur le fil principal : la liste ne doit pas changer pendant qu'on la dessine
        mainExecutor.execute { Etat.avis.removeAll { it.cle == s.key }; Etat.avis.add(0, Avis(s.key, appli, s.packageName, titre, texte)); while (Etat.avis.size > 40) Etat.avis.removeAt(40) }
        val l = Central.liaison ?: return
        if (s.packageName in Reglages.muettes) return
        val corps = JSONObject().put("id", s.key).put("appName", appli).put("title", titre).put("text", texte).put("ticker", "$titre: $texte").put("isClearable", true).put("silent", ancienne).put("time", s.postTime.toString())
        reponse(n)?.let { corps.put("requestReplyId", s.key) }
        n.actions?.filter { it.remoteInputs.isNullOrEmpty() }?.mapNotNull { it.title?.toString() }?.takeIf { it.isNotEmpty() }?.let { corps.put("actions", JSONArray(it)) }
        val image = runCatching {
            val d = n.getLargeIcon()?.loadDrawable(this) ?: packageManager.getApplicationIcon(s.packageName)
            ByteArrayOutputStream().also { d.toBitmap(128, 128).compress(Bitmap.CompressFormat.PNG, 100, it) }.toByteArray()
        }.getOrNull()
        if (image == null) { l.envoyer(Paquet("kdeconnect.notification", corps)); return }
        corps.put("payloadHash", MessageDigest.getInstance("MD5").digest(image).hexa())
        // le PC garde les images déjà vues et ne vient alors pas les chercher
        runCatching { l.envoyerContenu("kdeconnect.notification", corps, image.size.toLong(), 1500) { image.inputStream() } }
    }
    private fun reponse(n: Notification) = n.actions?.firstOrNull { a -> a.remoteInputs?.any { it.allowFreeFormInput } == true }

    companion object {
        const val POSSIBLE = true
        private var moi: Ecoute? = null
        private val fil = Executors.newSingleThreadExecutor()
        fun permise() = Settings.Secure.getString(Bismo.app.contentResolver, "enabled_notification_listeners")?.contains(ComponentName(Bismo.app, Ecoute::class.java).flattenToString()) == true
        fun toutEnvoyer() { val e = moi ?: return; fil.execute { runCatching { e.activeNotifications.sortedBy { it.postTime }.forEach { e.envoyer(it, true) } } } }
        fun retirer(cle: String) { runCatching { moi?.cancelNotification(cle) } }
        private fun trouver(cle: String) = runCatching { moi?.getActiveNotifications(arrayOf(cle))?.firstOrNull()?.notification }.getOrNull()
        fun repondre(cle: String, texte: String) {
            val n = trouver(cle) ?: return; val a = moi?.reponse(n) ?: return
            val i = Intent(); val b = Bundle(); a.remoteInputs.forEach { b.putCharSequence(it.resultKey, texte) }
            RemoteInput.addResultsToIntent(a.remoteInputs, i, b); runCatching { a.actionIntent.send(moi, 0, i) }
        }
        fun agir(cle: String, titre: String) { runCatching { trouver(cle)?.actions?.firstOrNull { it.title?.toString() == titre }?.actionIntent?.send() } }
    }
}
