package me.thefoxy.bismo

import android.app.Activity
import androidx.activity.compose.PredictiveBackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.*
import androidx.compose.animation.core.*
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.core.view.WindowCompat
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.math.abs

@Composable fun Ecran(invitation: Invitation?, vue: () -> Unit) {
    val c = teintes()
    Box(Modifier.fillMaxSize().background(c.fond)) {
        if (Etat.pc == null || invitation != null) Liaison1(invitation, vue) else Couches()
        Petitmot(Modifier.align(Alignment.BottomCenter))
        if (Etat.sonne) Trouve()
        Retirer()
    }
}

private val Angles = listOf(-7f, 5f, -5f, 4f, -3f)
private val Glisse = CubicBezierEasing(.45f, .05f, .15f, 1f)

@Composable private fun Couches() {
    val c = teintes(); val m = Etat.musique; val relie = Etat.lien == Lien.RELIE
    var choix by rememberSaveableInt(-1)
    var dernier by remember { mutableIntStateOf(maxOf(choix, 0)) }
    val o = remember { Animatable(if (choix >= 0) 1f else 0f) }; val fil = rememberCoroutineScope()
    fun ouvrir(i: Int) { dernier = i; choix = i; fil.launch { o.animateTo(1f, tween(620, easing = Glisse)) } }
    fun fermer() { choix = -1; fil.launch { o.animateTo(0f, tween(520, easing = Glisse)) } }
    PredictiveBackHandler(choix >= 0) { geste -> try { geste.collect { o.snapTo(1f - it.progress * .18f) }; fermer() } catch (e: CancellationException) { fil.launch { o.animateTo(1f, tween(200)) }; throw e } }

    // le texte des couches est foncé, celui du fond suit le jour et la nuit
    val vue = LocalView.current
    LaunchedEffect(choix, c.nuit) { WindowCompat.getInsetsController((vue.context as Activity).window, vue).run { isAppearanceLightStatusBars = choix >= 0 || !c.nuit; isAppearanceLightNavigationBars = true } }

    val envoyer = rememberLauncherForActivityResult(ActivityResultContracts.OpenMultipleDocuments()) { if (it.isNotEmpty()) Central.envoyerFichiers(it) }
    val haut = WindowInsets.statusBars.asPaddingValues().calculateTopPadding(); val bas = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
    BoxWithConstraints(Modifier.fillMaxSize().clipToBounds()) {
        val d = LocalDensity.current; val L = constraints.maxWidth.toFloat(); val H = constraints.maxHeight.toFloat()
        fun px(v: Float) = v * d.density
        val debut by animateFloatAsState(px(haut.value + if (m != null) 208f else 124f), spring(.8f, 220f), label = "")
        val kubi = px(118f) + bas.value * d.density * .5f
        val pas = (H - debut - kubi) / COUCHES.size
        val p = o.value

        // l'en-tête s'efface vers le haut
        Column(Modifier.fillMaxWidth().padding(top = haut + 18.dp).padding(horizontal = 28.dp).graphicsLayer { alpha = 1 - p * 1.6f; translationY = -p * px(90f) }) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Mot(Etat.pc?.nom.orEmpty(), 28, FontWeight.Bold, c.texte, Modifier.semantics { heading() }, lignes = 1)
                    Mot(etat(), 15, couleur = c.gris, modifier = Modifier.padding(top = 1.dp).semantics { liveRegion = LiveRegionMode.Polite }, lignes = 1)
                }
                Spacer(Modifier.width(12.dp))
                Row(Modifier.alpha(if (relie) 1f else .45f).touche(t("Envoyer au PC", "Send to PC"), relie && choix < 0) { envoyer.launch(arrayOf("*/*")) }.height(48.dp).background(Violet, CircleShape).padding(start = 15.dp, end = 19.dp), verticalAlignment = Alignment.CenterVertically) {
                    Trait(Traits.envoyer, 20.dp, Color.White, 2.5f); Spacer(Modifier.width(7.dp)); Mot(t("Envoyer", "Send"), 16, FontWeight.SemiBold, Color.White) }
            }
            AnimatedVisibility(m != null, enter = fadeIn(tween(300)), exit = fadeOut(tween(150))) { m?.let { Capsule(it, Modifier.padding(top = 16.dp)) } }
        }

        val bandes = bandes()
        COUCHES.forEachIndexed { rang, k ->
            val moi = k == dernier
            // la couche touchée se redresse et remplit l'écran ; celles d'au-dessus partent en haut, celles d'en dessous en bas
            val y0 = debut + pas * rang; val marge = px(70f)
            val y = when { moi -> y0 + (-marge - y0) * p; k < dernier -> y0; else -> y0 + (H + marge - y0) * p }
            val a = if (moi) Angles[k] * (1 - p) else Angles[k]
            Canvas(Modifier.fillMaxSize()) {
                val v = Vives[k]; val cl = Claires[k]; val q = if (moi) p else 0f
                rotate(a, Offset(L / 2, y)) {
                    drawRect(Encre.copy(.11f), Offset(-L, y - px(5f)), androidx.compose.ui.geometry.Size(L * 3, H * 2))
                    drawRect(Brush.linearGradient(listOf(lerp(v.first, cl.first, q), lerp(v.second, cl.second, q)), Offset(0f, y), Offset(L * .9f, y + H * 1.1f)), Offset(-L, y), androidx.compose.ui.geometry.Size(L * 3, H * 2))
                }
            }
            val (icone, nom, sous) = bandes[k]
            Row(Modifier.fillMaxWidth().height(with(d) { pas.toDp() }).graphicsLayer { translationY = y + (if (moi) p * px(60f) else 0f); alpha = if (moi) 1 - p * 2.2f else 1f }
                .touche(nom + ", " + sous, choix < 0) { ouvrir(k) }.padding(start = 28.dp, end = 28.dp, top = 6.dp), verticalAlignment = Alignment.CenterVertically) {
                Trait(icone, 29.dp, Encre, 2.1f); Spacer(Modifier.width(15.dp))
                Column { Mot(nom, 20, FontWeight.Bold, lignes = 1); Mot(sous, 14, FontWeight.Medium, lignes = 1) }
            }
        }

        // Kubi dépasse en bas et dit comment ça va
        val humeur = if (Etat.transfert != null) Humeur.CONTENT else if (relie) Humeur.CALME else if (Etat.lien == Lien.CHERCHE) Humeur.REGARDE else Humeur.DORT
        val k = clin(); val leve by animateFloatAsState(if (relie) 0f else px(12f), spring(.6f, 120f), label = "")
        Canvas(Modifier.fillMaxSize()) {
            // touché, il grandit à son tour : c'est la page du PC lui-même
            val q = if (dernier == 5) p else 0f
            val cote = px(228f) + (H * 2.4f - px(228f)) * q; val y = H - kubi + px(8f) + leve + (if (dernier == 5) (-px(70f) - (H - kubi)) * p else p * px(170f))
            couche(lerp(Vives[6].first, Claires[1].first, q) to lerp(Vives[6].second, Claires[1].second, q), Offset(L / 2, y + cote / 2), cote, 0f, px(5f))
            val e = px(140f) / 130f * (1 + q * .5f)
            translate(L / 2 - 65 * e, y - px(16f) + q * (H * .74f)) { scale(e, Offset.Zero) { visage(humeur, k) } }
        }

        if (choix < 0) Box(Modifier.align(Alignment.BottomCenter).size(228.dp, with(d) { kubi.toDp() }).touche(t("Kubi, ce PC", "Kubi, this PC")) { ouvrir(5) })

        if (p > .35f) Box(Modifier.fillMaxSize().graphicsLayer { alpha = ((p - .45f) / .55f).coerceIn(0f, 1f); translationY = (1 - p) * px(60f) }) {
            Column(Modifier.fillMaxSize().padding(top = haut + 8.dp)) {
                Row(Modifier.padding(horizontal = 14.dp).height(56.dp), verticalAlignment = Alignment.CenterVertically) {
                    Pastille(Traits.retour, t("Retour", "Back"), Color.Transparent, taille = 48.dp) { fermer() }
                    Mot(if (dernier == 5) Etat.pc?.nom.orEmpty() else bandes[dernier].second, 26, FontWeight.Bold, modifier = Modifier.padding(start = 4.dp).semantics { heading() })
                }
                when (dernier) { 0 -> CouchePhotos(); 1 -> CoucheFichiers(); 2 -> CoucheTelecommande(); 3 -> CoucheNotifs(); 4 -> CoucheCopier(); else -> CouchePc() }
            }
        }
    }
}
@Composable private fun rememberSaveableInt(v: Int) = androidx.compose.runtime.saveable.rememberSaveable { mutableIntStateOf(v) }

fun etat() = when (Etat.lien) {
    Lien.RELIE -> Etat.transfert?.let { t("${(it.part * 100).toInt()} % · ${it.nom}", "${(it.part * 100).toInt()}% · ${it.nom}").replace(" · ", ", ") } ?: if (Etat.batteriePc >= 0) t("Allumé, batterie ${Etat.batteriePc} %", "On, battery ${Etat.batteriePc}%") else t("Allumé, juste à côté", "On, right here")
    Lien.CHERCHE -> t("Je le cherche…", "Looking for it…")
    Lien.AUCUN -> t("Éteint, ou sur un autre Wi-Fi", "Off, or on another Wi-Fi")
}
/** Les couches montrées, par leur numéro : sans les notifications (3) dans l'app du site. */
private val COUCHES = if (Ecoute.POSSIBLE) listOf(0, 1, 2, 3, 4) else listOf(0, 1, 2, 4)
private fun bandes() = listOf(
    Triple(Traits.photo, "Photos", if (Photos.permises()) t("À voir et à prendre depuis le PC", "See and grab them from your PC") else t("Les voir sur le PC", "See them on your PC")),
    Triple(Traits.fichier, t("Fichiers", "Files"), t("Envoyer ou recevoir", "Send or receive")),
    Triple(Traits.souris, t("Télécommande", "Remote"), t("Souris, clavier, musique", "Mouse, keyboard, music")),
    Triple(Traits.cloche, "Notifications", if (!Ecoute.permise()) t("Les voir sur le PC", "See them on your PC") else when (val n = Etat.avis.size) { 0 -> t("Rien en attente", "Nothing waiting"); else -> t("$n en attente", "$n waiting") }),
    Triple(Traits.copie, t("Copier-coller", "Copy and paste"), t("Commun aux deux", "Shared by both")))

@Composable fun Capsule(m: Musique, modifier: Modifier = Modifier) = Row(modifier.fillMaxWidth().height(68.dp).background(Color(0xFF1D1932), CircleShape).padding(start = 10.dp, end = 8.dp), verticalAlignment = Alignment.CenterVertically) {
    Box(Modifier.touche(if (m.joue) "Pause" else t("Lecture", "Play")) { Central.musiqueAction("PlayPause") }.size(48.dp).background(Brush.linearGradient(listOf(Vives[0].first, Vives[0].second)), CircleShape), Alignment.Center) { Trait(if (m.joue) Traits.pause else Traits.jouer, 22.dp, Color.White, 2.6f) }
    Column(Modifier.weight(1f).padding(horizontal = 12.dp)) { Mot(m.titre, 16, FontWeight.SemiBold, Color.White, lignes = 1); Mot(m.artiste.ifEmpty { t("Sur le PC", "On your PC") }, 13, couleur = Color(0xFFC3BEDB), lignes = 1) }
    Pastille(Traits.suivant, t("Suivant", "Next"), Color.Transparent, Color.White, 48.dp) { Central.musiqueAction("Next") }
}

/** Un mot passager, en bas. */
@Composable private fun Petitmot(modifier: Modifier) {
    val m = Etat.message; var garde by remember { mutableStateOf("") }; if (m != null) garde = m
    LaunchedEffect(m) { if (m != null) { delay(3600); if (Etat.message == m) Etat.message = null } }
    AnimatedVisibility(m != null, modifier.navigationBarsPadding().padding(20.dp), enter = fadeIn() + slideInVertically { it / 2 }, exit = fadeOut()) {
        Box(Modifier.background(Color(0xFF1D1932), RoundedCornerShape(26.dp)).padding(horizontal = 22.dp, vertical = 15.dp)) { Mot(garde, 15, FontWeight.Medium, Color.White, Modifier.semantics { liveRegion = LiveRegionMode.Polite }) } }
}

@Composable private fun Trouve() = Column(Modifier.fillMaxSize().background(Brush.linearGradient(listOf(Claires[1].first, Claires[1].second))).touche(t("Arrêter la sonnerie", "Stop ringing")) { Sonnerie.arreter(Bismo.app) }.systemBarsPadding().padding(28.dp), Arrangement.Center, Alignment.CenterHorizontally) {
    val s = rememberInfiniteTransition(label = ""); val a by s.animateFloat(4f, 11f, infiniteRepeatable(tween(260), RepeatMode.Reverse), label = "")
    Kubi(280.dp, Humeur.CONTENT, a); Spacer(Modifier.height(24.dp)); Mot(t("Je suis là !", "Over here!"), 32, FontWeight.Bold); Mot(t("Touche l’écran pour arrêter.", "Tap to stop."), 17, modifier = Modifier.padding(top = 6.dp))
}

/** Android demande lui-même s'il faut supprimer les photos arrivées sur le PC. */
@Composable private fun Retirer() {
    val demande = rememberLauncherForActivityResult(ActivityResultContracts.StartIntentSenderForResult()) { Etat.aRetirer = emptyList(); if (it.resultCode != Activity.RESULT_OK) Etat.message = t("Les originaux restent sur le téléphone.", "The originals stay on your phone.") }
    val l = Etat.aRetirer
    LaunchedEffect(l) { if (l.isNotEmpty() && Photos.retirable) runCatching { demande.launch(androidx.activity.result.IntentSenderRequest.Builder(android.provider.MediaStore.createDeleteRequest(Bismo.app.contentResolver, l).intentSender).build()) }.onFailure { noter("supprimer", it); Etat.aRetirer = emptyList() } }
}
