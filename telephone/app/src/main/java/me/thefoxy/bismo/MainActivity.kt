package me.thefoxy.bismo

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.core.content.IntentCompat

class MainActivity : ComponentActivity() {
    private var invitation by mutableStateOf<Invitation?>(null)
    override fun onCreate(b: Bundle?) {
        super.onCreate(b); enableEdgeToEdge(); if (b == null) lire(intent); LienService.lancer(this)
        setContent { Ecran(invitation) { invitation = null } }
    }
    override fun onNewIntent(i: Intent) { super.onNewIntent(i); lire(i) }
    private fun lire(i: Intent) { if (i.getBooleanExtra("trouve", false)) Sonnerie.arreter(this); if (i.action == Intent.ACTION_VIEW) invitation = Invitation.lire(i.dataString) }
    override fun onStart() { super.onStart(); Central.devant = true; if (Etat.pc != null) { Central.demarrer(); Photos.reveiller() } }
    override fun onStop() { super.onStop(); Central.devant = false }
}

/** Reçoit ce qu'on partage depuis une autre app, l'envoie et disparaît. */
class Partage : ComponentActivity() {
    override fun onCreate(b: Bundle?) {
        super.onCreate(b); if (b != null) { finish(); return }
        val uris = when (intent.action) {
            Intent.ACTION_SEND -> listOfNotNull(IntentCompat.getParcelableExtra(intent, Intent.EXTRA_STREAM, Uri::class.java))
            Intent.ACTION_SEND_MULTIPLE -> IntentCompat.getParcelableArrayListExtra(intent, Intent.EXTRA_STREAM, Uri::class.java).orEmpty()
            else -> emptyList()
        }.filter { it.scheme == "content" } // jamais un chemin direct : une autre app pourrait viser nos propres fichiers
        val texte = (intent.getCharSequenceExtra(Intent.EXTRA_PROCESS_TEXT) ?: intent.getCharSequenceExtra(Intent.EXTRA_TEXT))?.toString()
        if (Etat.pc == null) { mot(t("Relie d’abord ton PC.", "Connect your PC first.")); startActivity(Intent(this, MainActivity::class.java)); finish(); return }
        Central.devant = true; Central.demarrer(); LienService.lancer(this)
        Thread {
            var n = 0; while (Central.liaison == null && n++ < 60) Thread.sleep(100) // le temps de joindre le PC
            Central.devant = false
            runOnUiThread {
                when {
                    Central.liaison == null -> { mot(t("Le PC est éteint ou trop loin.", "Your PC is off or too far away.")); finish() }
                    uris.isNotEmpty() -> { mot(t("J’envoie au PC…", "Sending to your PC…")); Central.envoyerFichiers(uris) { runOnUiThread { mot(if (it == uris.size) t("C’est arrivé sur le PC.", "It’s on your PC.") else t("L’envoi a raté.", "Sending failed.")); finish() } } }
                    !texte.isNullOrEmpty() -> { Central.envoyerTexte(texte); mot(t("C’est sur le PC, prêt à coller.", "It’s on your PC, ready to paste.")); finish() }
                    else -> finish()
                }
            }
        }.start()
    }
    private fun mot(s: String) = Toast.makeText(applicationContext, s, Toast.LENGTH_SHORT).show()
}
