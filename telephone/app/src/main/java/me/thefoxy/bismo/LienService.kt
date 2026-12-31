package me.thefoxy.bismo

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.nsd.NsdManager
import android.net.nsd.NsdServiceInfo
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.MediaStore
import java.net.Inet4Address
import java.util.concurrent.atomic.AtomicInteger

/** Garde le lien ouvert quand l'app n'est pas à l'écran. */
class LienService : Service() {
    private val batterie = object : BroadcastReceiver() { override fun onReceive(c: Context, i: Intent) = Central.batterie(i) }
    private val reseau = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(n: Network) { chercher(); Central.reveiller() }
        override fun onLost(n: Network) { Central.reveiller() }
    }
    private val photos = object : android.database.ContentObserver(Handler(Looper.getMainLooper())) { override fun onChange(s: Boolean) = Photos.reveiller() }
    private var ecoute: NsdManager.DiscoveryListener? = null

    override fun onBind(i: Intent?): IBinder? = null
    override fun onCreate() {
        super.onCreate(); service = this
        Notifs.preparer(this)
        startForeground(1, notif(), ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE)
        registerReceiver(batterie, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        getSystemService(ConnectivityManager::class.java).registerNetworkCallback(NetworkRequest.Builder().addTransportType(NetworkCapabilities.TRANSPORT_WIFI).addTransportType(NetworkCapabilities.TRANSPORT_ETHERNET).build(), reseau)
        contentResolver.registerContentObserver(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, true, photos)
        chercher()
    }
    override fun onStartCommand(i: Intent?, f: Int, id: Int): Int { if (Etat.pc == null) { stopSelf(); return START_NOT_STICKY }; Central.demarrer(); return START_STICKY }
    override fun onDestroy() {
        service = null; unregisterReceiver(batterie); contentResolver.unregisterContentObserver(photos)
        runCatching { getSystemService(ConnectivityManager::class.java).unregisterNetworkCallback(reseau) }
        ecoute?.let { runCatching { getSystemService(NsdManager::class.java).stopServiceDiscovery(it) } }
        super.onDestroy()
    }
    private fun notif(): Notification = Notification.Builder(this, "lien").setSmallIcon(R.drawable.petite).setColor(0xFF5B32DD.toInt()).setOngoing(true).setShowWhen(false)
        .setContentTitle(if (Etat.lien == Lien.RELIE) t("Relié à ${Etat.pc?.nom}", "Connected to ${Etat.pc?.nom}") else t("${Etat.pc?.nom ?: "PC"} n’est pas là", "${Etat.pc?.nom ?: "PC"} isn’t around"))
        .setContentIntent(PendingIntent.getActivity(this, 0, Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE)).build()

    /** Le PC s'annonce sur le réseau : on y lit son adresse du moment. */
    @Suppress("DEPRECATION") private fun chercher() {
        if (ecoute != null) return
        val nsd = getSystemService(NsdManager::class.java)
        val l = object : NsdManager.DiscoveryListener {
            override fun onDiscoveryStarted(t: String?) {}
            override fun onDiscoveryStopped(t: String?) { ecoute = null }
            override fun onStartDiscoveryFailed(t: String?, e: Int) { ecoute = null }
            override fun onStopDiscoveryFailed(t: String?, e: Int) {}
            override fun onServiceLost(s: NsdServiceInfo?) {}
            override fun onServiceFound(s: NsdServiceInfo) {
                runCatching { nsd.resolveService(s, object : NsdManager.ResolveListener {
                    override fun onResolveFailed(s: NsdServiceInfo?, e: Int) {}
                    override fun onServiceResolved(s: NsdServiceInfo) {
                        val a = s.host as? Inet4Address ?: return
                        Central.vu(s.attributes["id"]?.decodeToString() ?: s.serviceName, a.hostAddress ?: return)
                    }
                }) }
            }
        }
        ecoute = l; runCatching { nsd.discoverServices("_kdeconnect._udp", NsdManager.PROTOCOL_DNS_SD, l) }.onFailure { ecoute = null }
    }

    companion object {
        private var service: LienService? = null
        fun lancer(c: Context) { if (Etat.pc != null) runCatching { c.startForegroundService(Intent(c, LienService::class.java)) }.onFailure { noter("service", it) } }
        fun rafraichir() { service?.let { it.getSystemService(NotificationManager::class.java).notify(1, it.notif()) } }
    }
}

class Demarrage : BroadcastReceiver() { override fun onReceive(c: Context, i: Intent) = LienService.lancer(c) }

object Notifs {
    private val n = AtomicInteger(10)
    fun preparer(c: Context) = c.getSystemService(NotificationManager::class.java).createNotificationChannels(listOf(
        NotificationChannel("lien", t("Liaison avec le PC", "PC connection"), NotificationManager.IMPORTANCE_MIN).apply { setShowBadge(false) },
        NotificationChannel("recu", t("Reçu du PC", "Received from PC"), NotificationManager.IMPORTANCE_DEFAULT),
        NotificationChannel("sonne", t("Faire sonner", "Ring"), NotificationManager.IMPORTANCE_HIGH).apply { setSound(null, null) }))
    fun montrer(c: Context, titre: String, texte: String, action: Intent?) {
        preparer(c); val id = n.incrementAndGet()
        c.getSystemService(NotificationManager::class.java).notify(id, Notification.Builder(c, "recu").setSmallIcon(R.drawable.petite).setColor(0xFF5B32DD.toInt()).setContentTitle(titre).setContentText(texte).setAutoCancel(true)
            .setContentIntent(PendingIntent.getActivity(c, id, action ?: Intent(c, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE)).build())
    }
}

/** « Faire sonner » depuis le PC : même en silencieux, jusqu'à ce qu'on le trouve. */
object Sonnerie {
    private var son: MediaPlayer? = null
    private var avant = -1
    private val main = Handler(Looper.getMainLooper())
    private val assez = Runnable { arreter(Bismo.app) }
    fun basculer(c: Context) = main.post { if (son != null) arreter(c) else sonner(c) }.let {}
    private fun sonner(c: Context) {
        val a = c.getSystemService(AudioManager::class.java)
        avant = a.getStreamVolume(AudioManager.STREAM_ALARM); runCatching { a.setStreamVolume(AudioManager.STREAM_ALARM, a.getStreamMaxVolume(AudioManager.STREAM_ALARM), 0) }
        son = runCatching { MediaPlayer().apply {
            setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build())
            setDataSource(c, RingtoneManager.getActualDefaultRingtoneUri(c, RingtoneManager.TYPE_RINGTONE) ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)); isLooping = true; prepare(); start() } }.onFailure { noter("sonnerie", it) }.getOrNull()
        Etat.sonne = true; main.postDelayed(assez, 45000); Notifs.preparer(c)
        val p = PendingIntent.getActivity(c, 2, Intent(c, MainActivity::class.java).putExtra("trouve", true), PendingIntent.FLAG_IMMUTABLE)
        c.getSystemService(NotificationManager::class.java).notify(2, Notification.Builder(c, "sonne").setSmallIcon(R.drawable.petite).setColor(0xFF5B32DD.toInt()).setContentTitle(t("Je suis là !", "Over here!")).setContentText(t("Touche pour arrêter la sonnerie.", "Tap to stop ringing.")).setContentIntent(p).setAutoCancel(true).build())
    }
    fun arreter(c: Context) {
        main.removeCallbacks(assez); son?.release(); son = null; Etat.sonne = false
        if (avant >= 0) runCatching { c.getSystemService(AudioManager::class.java).setStreamVolume(AudioManager.STREAM_ALARM, avant, 0) }; avant = -1
        c.getSystemService(NotificationManager::class.java).cancel(2)
    }
}
