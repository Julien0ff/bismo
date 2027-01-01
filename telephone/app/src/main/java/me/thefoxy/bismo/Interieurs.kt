package me.thefoxy.bismo

import android.content.Intent
import android.graphics.Bitmap
import android.net.Uri
import android.provider.Settings
import android.util.Size
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.GridItemSpan
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.input.pointer.positionChange
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.LifecycleResumeEffect
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlin.math.abs

private val Voile = Color.White.copy(.42f)
private val Bord = 24.dp

@Composable private fun Reglage(titre: String, sous: String, actif: Boolean, action: () -> Unit) =
    Row(Modifier.fillMaxWidth().touche(titre, role = Role.Switch, action = action).semantics { stateDescription = if (actif) t("Activé", "On") else t("Désactivé", "Off") }.padding(vertical = 10.dp), verticalAlignment = Alignment.CenterVertically) {
        Column(Modifier.weight(1f).padding(end = 16.dp)) { Mot(titre, 18, FontWeight.SemiBold); Mot(sous, 15, modifier = Modifier.padding(top = 2.dp)) }; Inter(actif) }

// ---- Photos
@Composable fun CouchePhotos() {
    var ok by remember { mutableStateOf(Photos.permises()) }; var tout by remember { mutableStateOf(Photos.toutes()) }; var tour by remember { mutableIntStateOf(0) }; var liste by remember { mutableStateOf(emptyList<Photo>()) }
    val prises = remember { mutableStateListOf<Long>() }
    LifecycleResumeEffect(Unit) { ok = Photos.permises(); tout = Photos.toutes(); tour++; onPauseOrDispose { } }
    LaunchedEffect(ok, tour, Etat.aRetirer) { liste = withContext(Dispatchers.IO) { Photos.lister(600) }; prises.retainAll(liste.map { it.id }.toSet()) }
    val demander = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { ok = Photos.permises(); tout = Photos.toutes(); tour++; if (!ok) Etat.message = t("Autorise les photos dans les réglages du téléphone pour les voir sur le PC.", "Allow photos in your phone’s settings to see them on your PC.") }
    val choisir = rememberLauncherForActivityResult(ActivityResultContracts.PickMultipleVisualMedia()) { if (it.isNotEmpty()) Central.envoyerFichiers(it) }
    if (!ok) { Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(Bord, 6.dp)) {
        Mot(t("Ton PC peut montrer la galerie de ce téléphone. Tu y choisis les photos à télécharger, les autres ne bougent pas.", "Your PC can show this phone’s gallery. You pick which photos to download there, the others stay put."), 18)
        Mot(t("Pour ça, Bismo Connect envoie au PC la liste de tes photos et leurs miniatures quand tu ouvres « Téléphone » sur le PC, même si l’app est fermée ici. Tout passe par ton Wi-Fi, jamais par Internet.", "To do this, Bismo Connect sends your PC the list of your photos and their thumbnails when you open “Phone” on the PC, even if the app is closed here. It all goes over your Wi-Fi, never the Internet."), 16, modifier = Modifier.padding(top = 12.dp, bottom = 24.dp))
        Bouton(t("Autoriser les photos", "Allow photos"), Modifier.fillMaxWidth()) { demander.launch(Photos.permissions) }
        Bouton(t("Choisir seulement quelques photos à envoyer", "Just pick a few photos to send"), Modifier.fillMaxWidth().padding(top = 12.dp), fond = Voile, couleur = Encre) { if (relieOuDire()) choisir.launch(androidx.activity.result.PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageAndVideo)) }
    }; return }
    Box(Modifier.fillMaxSize()) {
        LazyVerticalGrid(GridCells.Fixed(3), contentPadding = PaddingValues(Bord, 6.dp, Bord, 130.dp), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            item(span = { GridItemSpan(3) }) { Column(Modifier.padding(bottom = 10.dp)) {
                Mot(if (liste.isEmpty()) t("Pas encore de photo ici.", "No photos here yet.") else t("Touche les photos à envoyer. Tu peux aussi les prendre depuis le PC, dans « Téléphone ».", "Tap the photos to send. You can also grab them from your PC, in “Phone”."), 16)
                if (!tout) Bouton(t("Montrer d’autres photos", "Show more photos"), Modifier.padding(top = 12.dp), fond = Voile, couleur = Encre) { demander.launch(Photos.permissions) }
                if (Photos.retirable) Supprimer(Photos.entieres()) { demander.launch(Photos.permissions) }
            } }
            items(liste, key = { it.id }) { p -> val rang = prises.indexOf(p.id)
                Box { Vignette(p.uri, p.nom + if (rang >= 0) t(", choisie", ", selected") else "") { if (rang >= 0) prises.remove(p.id) else prises.add(p.id) }
                    if (rang >= 0) Box(Modifier.matchParentSize().border(4.dp, Encre, RoundedCornerShape(20.dp)), Alignment.TopEnd) { Box(Modifier.padding(8.dp).size(28.dp).background(Encre, CircleShape), Alignment.Center) { Mot("${rang + 1}", 14, FontWeight.Bold, Color.White) } } } }
        }
        if (prises.isNotEmpty()) Bouton(if (prises.size == 1) t("Envoyer 1 photo", "Send 1 photo") else t("Envoyer ${prises.size} photos", "Send ${prises.size} photos"), Modifier.align(Alignment.BottomCenter).navigationBarsPadding().padding(Bord).fillMaxWidth(), Traits.envoyer) {
            if (relieOuDire()) { val parId = liste.associateBy { it.id }; Central.envoyerFichiers(prises.mapNotNull { parId[it]?.uri }, Reglages.retirer && Photos.retirable && Photos.entieres()); prises.clear() } }
    }
}
/** « pret » : Android nous donne les photos entières. Sinon, supprimer l'original ferait perdre le lieu de prise de vue. */
@Composable private fun Supprimer(pret: Boolean = true, autoriser: () -> Unit = {}) = Reglage(t("Supprimer du téléphone après l’envoi", "Delete from phone after sending"),
    t("Seulement une fois bien arrivé sur le PC.", "Only once it has safely reached your PC."), Reglages.retirer && pret) { if (!pret) { Reglages.retirer = true; autoriser() } else Reglages.retirer = !Reglages.retirer }
private fun voir(u: Uri, type: String) { runCatching { Bismo.app.startActivity(Central.ouvrir(u, type)) }.onFailure { Etat.message = t("Aucune app ne sait ouvrir ça.", "No app can open this.") } }
private fun relieOuDire(): Boolean = (Central.liaison != null).also { if (!it) Etat.message = t("Le PC est éteint ou trop loin.", "Your PC is off or too far away.") }
@Composable private fun Vignette(u: Uri, nom: String, action: () -> Unit) {
    var b by remember(u) { mutableStateOf<ImageBitmap?>(null) }
    LaunchedEffect(u) { b = withContext(Dispatchers.IO) { runCatching { Bismo.app.contentResolver.loadThumbnail(u, Size(320, 320), null).asImageBitmap() }.getOrNull() } }
    Box(Modifier.touche(nom, action = action).aspectRatio(1f).clip(RoundedCornerShape(20.dp)).background(Voile)) { b?.let { Image(it, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop) } }
}

// ---- Fichiers
@Composable fun CoucheFichiers() {
    val choisir = rememberLauncherForActivityResult(ActivityResultContracts.OpenMultipleDocuments()) { if (it.isNotEmpty()) Central.envoyerFichiers(it, Reglages.retirer) }
    LazyColumn(contentPadding = PaddingValues(Bord, 10.dp, Bord, 40.dp)) {
        item {
            Bouton(t("Envoyer des fichiers", "Send files"), Modifier.fillMaxWidth(), Traits.envoyer) { if (relieOuDire()) choisir.launch(arrayOf("*/*")) }
            Supprimer()
            Etat.transfert?.let { Row(Modifier.fillMaxWidth().padding(top = 18.dp), verticalAlignment = Alignment.CenterVertically) {
                Kubi(64.dp, Humeur.CONTENT, 2f + it.part * 8f); Column(Modifier.padding(start = 12.dp)) { Mot(it.nom, 17, FontWeight.SemiBold, lignes = 1); Mot((if (it.versPc) t("Vers le PC, ", "To your PC, ") else t("Depuis le PC, ", "From your PC, ")) + "${(it.part * 100).toInt()} %", 15) } } }
            Mot(t("Reçus du PC", "From your PC"), 20, FontWeight.Bold, modifier = Modifier.padding(top = 28.dp, bottom = 6.dp))
            if (Etat.recus.isEmpty()) Mot(t("Rien pour l’instant. Sur le PC, ouvre l’app Téléphone et dépose un fichier dessus.", "Nothing yet. On your PC, open the Phone app and drop a file on it."), 16)
        }
        items(Etat.recus.toList()) { r -> Row(Modifier.fillMaxWidth().touche(r.nom) { voir(Uri.parse(r.uri), r.type) }.padding(vertical = 10.dp), verticalAlignment = Alignment.CenterVertically) {
            if (r.type.startsWith("image/")) Box(Modifier.size(52.dp)) { Vignette(Uri.parse(r.uri), r.nom) { voir(Uri.parse(r.uri), r.type) } } else Box(Modifier.size(52.dp).background(Voile, RoundedCornerShape(17.dp)), Alignment.Center) { Trait(Traits.fichier, 25.dp) }
            Column(Modifier.padding(start = 14.dp)) { Mot(r.nom, 17, FontWeight.SemiBold, lignes = 1); Mot(android.text.format.Formatter.formatShortFileSize(Bismo.app, r.taille), 14) } } }
    }
}

// ---- Télécommande
@Composable fun CoucheTelecommande() {
    var clavier by remember { mutableStateOf(false) }; val cible = remember { FocusRequester() }; val ime = LocalSoftwareKeyboardController.current
    Column(Modifier.fillMaxSize().imePadding().navigationBarsPadding().padding(horizontal = 16.dp).padding(bottom = 14.dp, top = 6.dp)) {
        Etat.musique?.let { m ->
            Row(Modifier.fillMaxWidth().padding(start = 8.dp, bottom = 10.dp), verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) { Mot(m.titre, 18, FontWeight.SemiBold, lignes = 1); if (m.artiste.isNotEmpty()) Mot(m.artiste, 14, lignes = 1) }
                Pastille(Traits.avant, t("Précédent", "Previous"), Color.Transparent, taille = 48.dp) { Central.musiqueAction("Previous") }
                Pastille(if (m.joue) Traits.pause else Traits.jouer, if (m.joue) "Pause" else t("Lecture", "Play"), Encre, Color.White) { Central.musiqueAction("PlayPause") }
                Pastille(Traits.suivant, t("Suivant", "Next"), Color.Transparent, taille = 48.dp) { Central.musiqueAction("Next") }
            }
        }
        Box(Modifier.weight(1f).fillMaxWidth().clip(RoundedCornerShape(34.dp)).background(Voile).semantics { contentDescription = t("Pavé tactile", "Touchpad") }.pointerInput(Unit) { pave(this) }, Alignment.Center) {
            Mot(if (Etat.lien != Lien.RELIE) t("Je cherche le PC…", "Looking for your PC…") else t("Glisse pour bouger la souris.\nTouche pour cliquer, à deux doigts pour le clic droit ou défiler.", "Slide to move the pointer.\nTap to click, use two fingers to right-click or scroll."), 15, centre = true, couleur = Encre.copy(.75f), modifier = Modifier.padding(36.dp)) }
        if (clavier) Clavier(cible)
        Row(Modifier.fillMaxWidth().padding(top = 12.dp), Arrangement.spacedBy(10.dp)) {
            Bouton(t("Clavier", "Keyboard"), Modifier.weight(1f), Traits.clavier, if (clavier) Encre else Voile, if (clavier) Color.White else Encre) { clavier = !clavier; if (!clavier) ime?.hide() }
            Bouton(t("Verrouiller", "Lock"), Modifier.weight(1f), Traits.verrou, Voile, Encre) { if (relieOuDire()) { Central.dire("lock.request", "setLocked" to true); Etat.message = t("Le PC est verrouillé.", "Your PC is locked.") } }
        }
    }
    LaunchedEffect(Etat.lien) { Central.telecommande("dx" to 0, "dy" to 0) } // le PC ouvre sa télécommande : le premier geste compte
    LaunchedEffect(clavier) { if (clavier) { cible.requestFocus(); ime?.show() } }
}
private suspend fun pave(s: androidx.compose.ui.input.pointer.PointerInputScope) = with(s) {
    val lent = viewConfiguration.touchSlop
    awaitEachGesture {
        val debut = awaitFirstDown(); debut.consume(); val t0 = debut.uptimeMillis
        var doigts = 1; var total = 0f; var tient = false; var dernier = t0; var resteY = 0f
        while (true) {
            val e = if (doigts == 1 && total < lent && !tient) withTimeoutOrNull(420) { awaitPointerEvent() } else awaitPointerEvent()
            if (e == null) { tient = true; Central.telecommande("singlehold" to true); continue } // appui long : on attrape
            val bas = e.changes.filter { it.pressed }; doigts = maxOf(doigts, bas.size)
            val dx = e.changes.map { it.positionChange().x }.average().toFloat(); val dy = e.changes.map { it.positionChange().y }.average().toFloat(); total += abs(dx) + abs(dy); e.changes.forEach { it.consume() }
            dernier = e.changes.first().uptimeMillis
            if (bas.isEmpty()) break
            if (dx != 0f || dy != 0f) {
                if (doigts >= 2) { resteY += dy; if (abs(resteY) > 6) { Central.telecommande("scroll" to true, "dx" to 0, "dy" to (resteY / density * .9).toDouble()); resteY = 0f } }
                else if (total > lent || tient) { val v = kotlin.math.hypot(dx, dy) / density; val g = (.9f + v * .09f).coerceAtMost(3.2f) / density * 1.5f; Central.telecommande("dx" to (dx * g).toDouble(), "dy" to (dy * g).toDouble()) }
            }
        }
        when { tient -> Central.telecommande("singlerelease" to true); total < lent * 1.5f && dernier - t0 < 350 -> Central.telecommande((if (doigts >= 2) "rightclick" else "singleclick") to true) }
    }
}
@Composable private fun Clavier(cible: FocusRequester) {
    // un espace reste toujours dans le champ : l'effacer veut dire « touche retour arrière »
    val vide = TextFieldValue("  ", TextRange(2)); var v by remember { mutableStateOf(vide) }; var ecrit by remember { mutableStateOf("") }
    Row(Modifier.fillMaxWidth().padding(top = 12.dp).height(52.dp).background(Voile, CircleShape).padding(horizontal = 22.dp), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.weight(1f)) {
            Mot(ecrit.ifEmpty { t("Écris, ça s’affiche sur le PC", "Type, it shows on your PC") }, 16, lignes = 1, couleur = if (ecrit.isEmpty()) Encre.copy(.7f) else Encre)
            BasicTextField(v, { n ->
                val avant = v.text; val apres = n.text; val commun = avant.commonPrefixWith(apres).length
                repeat(avant.length - commun) { Central.telecommande("specialKey" to 1); ecrit = ecrit.dropLast(1) }
                apres.drop(commun).forEach { if (it == '\n') { Central.telecommande("specialKey" to 12); ecrit = "" } else { Central.telecommande("key" to it.toString()); ecrit = (ecrit + it).takeLast(60) } }
                // ne pas vider en cours de mot : le clavier du téléphone le renverrait
                v = if (apres.length < 2 || apres.endsWith('\n') || (apres.length > 400 && n.composition == null)) vide else n
            }, Modifier.focusRequester(cible).fillMaxWidth().alpha(0f), keyboardOptions = KeyboardOptions(autoCorrectEnabled = false, keyboardType = KeyboardType.Text, imeAction = ImeAction.None))
        }
    }
}

// ---- Notifications
@Composable fun CoucheNotifs() {
    var ok by remember { mutableStateOf(Ecoute.permise()) }; val c = LocalContext.current; var muettes by remember { mutableStateOf(Reglages.muettes) }
    LifecycleResumeEffect(Unit) { ok = Ecoute.permise(); onPauseOrDispose { } }
    if (!ok) { Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(Bord)) {
        Mot(t("Bismo Connect lit tes notifications et les envoie à ton PC, même quand l’app est fermée. Tu les vois là-bas et tu peux répondre aux messages.", "Bismo Connect reads your notifications and sends them to your PC, even when the app is closed. You see them there and can reply to messages."), 18)
        Mot(t("Elles vont droit au PC par ton Wi-Fi, sans passer par Internet.", "They go straight to your PC over your Wi-Fi, never through the Internet."), 16, modifier = Modifier.padding(top = 12.dp, bottom = 24.dp))
        Bouton(t("Autoriser", "Allow"), Modifier.fillMaxWidth()) { runCatching { c.startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)) } }
        Mot(t("Le téléphone ouvre une liste : choisis Bismo Connect.", "Your phone opens a list: pick Bismo Connect."), 15, modifier = Modifier.padding(top = 12.dp).align(Alignment.CenterHorizontally), centre = true)
    }; return }
    val applis = Etat.avis.distinctBy { it.paquet }
    LazyColumn(contentPadding = PaddingValues(Bord, 6.dp, Bord, 40.dp)) {
        if (Etat.avis.isEmpty()) item { Mot(t("Rien en attente. Les prochaines s’afficheront aussi sur le PC.", "Nothing waiting. New ones will show on your PC too."), 18, modifier = Modifier.padding(top = 6.dp)) }
        items(Etat.avis.toList(), key = { it.cle }) { a -> Column(Modifier.padding(vertical = 10.dp)) { Mot(a.appli, 14, FontWeight.Medium); Mot(a.titre, 18, FontWeight.SemiBold, lignes = 1); if (a.texte.isNotEmpty()) Mot(a.texte, 16, lignes = 2) } }
        if (applis.isNotEmpty()) { item { Mot(t("Apps montrées sur le PC", "Apps shown on your PC"), 20, FontWeight.Bold, modifier = Modifier.padding(top = 22.dp)) }
            items(applis, key = { "a" + it.paquet }) { a -> Reglage(a.appli, if (a.paquet in muettes) t("Reste sur le téléphone", "Stays on your phone") else t("S’affiche sur le PC", "Shows on your PC"), a.paquet !in muettes) { muettes = if (a.paquet in muettes) muettes - a.paquet else muettes + a.paquet; Reglages.muettes = muettes } } }
    }
}

// ---- Copier-coller
@Composable fun CoucheCopier() {
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).navigationBarsPadding().padding(Bord, 10.dp, Bord, 24.dp)) {
        Bouton(t("Envoyer ce que j’ai copié", "Send what I copied"), Modifier.fillMaxWidth(), Traits.envoyer) { if (relieOuDire()) Central.envoyerPresse() }
        Mot(t("Dernier texte copié sur le PC", "Last text copied on your PC"), 20, FontWeight.Bold, modifier = Modifier.padding(top = 28.dp, bottom = 8.dp))
        if (Etat.presse.isEmpty()) Mot(t("Copie quelque chose sur le PC : tu pourras le coller ici aussitôt.", "Copy something on your PC: you can paste it here right away."), 16)
        else { Mot(Etat.presse, 17, lignes = 8, modifier = Modifier.fillMaxWidth().background(Voile, RoundedCornerShape(26.dp)).padding(20.dp)); Mot(t("Il est déjà prêt à coller sur le téléphone.", "It’s ready to paste on your phone."), 15, modifier = Modifier.padding(top = 10.dp)) }
        Mot(t("Plus rapide : sélectionne un texte dans n’importe quelle app, puis « Envoyer au PC ».", "Faster: select text in any app, then “Send to PC”."), 16, modifier = Modifier.padding(top = 28.dp))
    }
}

@Composable fun Confidentialite(couleur: Color, modifier: Modifier = Modifier) { val c = LocalContext.current; val nom = t("Confidentialité", "Privacy")
    Box(modifier.touche(nom) { runCatching { c.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("https://bismo.thefoxy.me/confidentialite.html#bismo-connect"))) } }.heightIn(min = 48.dp), Alignment.CenterStart) { Mot(nom, 16, FontWeight.SemiBold, couleur) } }

// ---- Le PC lui-même (derrière Kubi)
@Composable fun CouchePc() {
    var sur by remember { mutableStateOf(false) }
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(Bord, 6.dp, Bord, 24.dp)) {
        Mot(etat() + ".", 18)
        Mot(t("Tout passe directement entre le téléphone et le PC, chiffré, sur ton Wi-Fi. Le lien se refait tout seul dès que les deux sont au même endroit.", "Everything goes straight between your phone and your PC, encrypted, over your Wi-Fi. They reconnect on their own whenever they’re in the same place."), 16, modifier = Modifier.padding(top = 10.dp))
        Confidentialite(Encre, Modifier.padding(top = 8.dp))
        Spacer(Modifier.height(18.dp))
        if (!sur) Bouton(t("Oublier ce PC", "Forget this PC"), Modifier.align(Alignment.Start), fond = Voile, couleur = Encre) { sur = true }
        else { Mot(t("Il faudra scanner le code du PC à nouveau. Tes photos et fichiers restent des deux côtés.", "You’ll have to scan the PC’s code again. Photos and files stay on both sides."), 16); Row(Modifier.padding(top = 12.dp), Arrangement.spacedBy(10.dp)) { Bouton(t("Garder", "Keep")) { sur = false }; Bouton(t("Oublier", "Forget"), fond = Voile, couleur = Encre) { Central.oublier() } } }
    }
}
