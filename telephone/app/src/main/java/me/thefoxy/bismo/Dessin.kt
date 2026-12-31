package me.thefoxy.bismo

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.*
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.graphics.vector.PathParser
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

val Encre = Color(0xFF2A0F55)          // sur les couches, de jour comme de nuit
val Violet = Color(0xFF5B32DD)
/** Les sept couches de Kubi : la couleur vive, et la claire quand elle remplit l'écran. */
val Vives = listOf(0xFFFF7CC2 to 0xFFF0459F, 0xFFFFD48A to 0xFFFFAC49, 0xFF83F7D8 to 0xFF36D9AD, 0xFF7FCBFF to 0xFF369DF5, 0xFFBD9BFF to 0xFF8653F0, 0xFFFF7CC2 to 0xFFF0459F, 0xFFFFD48A to 0xFFFFAC49).map { Color(it.first) to Color(it.second) }
val Claires = listOf(0xFFFFB0DA to 0xFFFF86C6, 0xFFFFDFA6 to 0xFFFFC06D, 0xFFA8FBE6 to 0xFF62E8C5, 0xFFB4E0FF to 0xFF79C4FF, 0xFFD8C5FF to 0xFFB69BFC).map { Color(it.first) to Color(it.second) }

class Teintes(val nuit: Boolean) {
    val fond = if (nuit) Color(0xFF17132A) else Color(0xFFDFE0F6)
    val texte = if (nuit) Color(0xFFF3F1FB) else Color(0xFF17161F)
    val gris = if (nuit) Color(0xFFC3BEDB) else Color(0xFF514E66)
}
@Composable fun teintes() = Teintes(isSystemInDarkTheme())
val Rond = FontFamily(Font(R.font.bismo_regular, FontWeight.Normal), Font(R.font.bismo_medium, FontWeight.Medium), Font(R.font.bismo_semibold, FontWeight.SemiBold), Font(R.font.bismo_bold, FontWeight.Bold))

@Composable fun Mot(s: String, taille: Int = 16, graisse: FontWeight = FontWeight.Normal, couleur: Color = Encre, modifier: Modifier = Modifier, lignes: Int = Int.MAX_VALUE, centre: Boolean = false) =
    BasicText(s, modifier, TextStyle(color = couleur, fontSize = taille.sp, fontFamily = Rond, fontWeight = graisse, lineHeight = (taille * 1.28f).sp, textAlign = if (centre) TextAlign.Center else TextAlign.Start), maxLines = lignes, overflow = TextOverflow.Ellipsis)

object Traits {
    const val photo = "M6 4h12a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM4 16l4.5-4.5L16 19M14 14.5l2-2l4 4M15 8.5h.01"
    const val fichier = "M7 3h7l5 5v11a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM14 3v5h5"
    const val souris = "M12 3a6 6 0 0 1 6 6v6a6 6 0 0 1-12 0V9a6 6 0 0 1 6-6zM12 7v3"
    const val cloche = "M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15zM10.5 21h3"
    const val copie = "M9 9h9a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H9a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2zM4 15V6a2 2 0 0 1 2-2h9"
    const val envoyer = "M12 19V5M6 11l6-6l6 6"
    const val pause = "M9 6v12M15 6v12"
    const val jouer = "M8 5.5l10 6.5l-10 6.5z"
    const val suivant = "M6 6l8 6l-8 6zM18 6v12"
    const val avant = "M18 6l-8 6l8 6zM6 6v12"
    const val clavier = "M5 6h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2zM7 10h.01M11 10h.01M15 10h.01M8 14h8"
    const val verrou = "M7.5 11V8.5a4.5 4.5 0 0 1 9 0V11M7 11h10a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2z"
    const val retour = "M15 5l-7 7l7 7"
    const val fermer = "M6 6l12 12M18 6L6 18"
    const val plus = "M12 6h.01M12 12h.01M12 18h.01"
}
@Composable fun Trait(d: String, taille: Dp = 24.dp, couleur: Color = Encre, epais: Float = 2f) {
    val p = remember(d) { PathParser().parsePathString(d).toPath() }
    Canvas(Modifier.size(taille)) { scale(size.width / 24f, Offset.Zero) { drawPath(p, couleur, style = Stroke(epais, cap = StrokeCap.Round, join = StrokeJoin.Round)) } }
}

/** Ce qui se touche rétrécit un peu, comme sur le PC. */
@Composable fun Modifier.touche(etiquette: String? = null, actif: Boolean = true, role: Role = Role.Button, action: () -> Unit): Modifier {
    val i = remember { MutableInteractionSource() }; val appui by i.collectIsPressedAsState()
    val e by animateFloatAsState(if (appui) .95f else 1f, tween(120), label = "")
    return this.graphicsLayer { scaleX = e; scaleY = e }.then(if (etiquette != null) Modifier.semantics { contentDescription = etiquette } else Modifier).clickable(i, null, actif, role = role, onClick = action)
}
@Composable fun Pastille(d: String, nom: String, fond: Color, couleur: Color = Encre, taille: Dp = 52.dp, modifier: Modifier = Modifier, action: () -> Unit) =
    Box(modifier.touche(nom, action = action).size(taille).background(fond, CircleShape), Alignment.Center) { Trait(d, taille * .46f, couleur, 2.2f) }
@Composable fun Bouton(texte: String, modifier: Modifier = Modifier, icone: String? = null, fond: Color = Encre, couleur: Color = Color.White, action: () -> Unit) =
    Row(modifier.touche(action = action).heightIn(min = 56.dp).background(fond, CircleShape).padding(horizontal = 26.dp, vertical = 12.dp), Arrangement.spacedBy(10.dp, Alignment.CenterHorizontally), Alignment.CenterVertically) {
        if (icone != null) Trait(icone, 22.dp, couleur, 2.4f); Mot(texte, 17, FontWeight.SemiBold, couleur) }
@Composable fun Inter(actif: Boolean) {
    val x by animateFloatAsState(if (actif) 1f else 0f, spring(.7f, 500f), label = ""); val c by animateColorAsState(if (actif) Encre else Encre.copy(.22f), label = "")
    Canvas(Modifier.size(54.dp, 32.dp)) { drawRoundRect(c, cornerRadius = CornerRadius(size.height / 2)); val r = size.height / 2 - 4.dp.toPx(); drawCircle(Color.White, r, Offset(size.height / 2 + x * (size.width - size.height), size.height / 2)) }
}

enum class Humeur { CALME, CONTENT, DORT, SOUCI, REGARDE }
/** Le visage de Kubi, sur sa grille de 130. */
fun DrawScope.visage(h: Humeur, clin: Float = 1f) {
    fun trait(d: String, w: Float, plein: Boolean = false) { val p = PathParser().parsePathString(d).toPath(); if (plein) drawPath(p, Encre); drawPath(p, Encre, style = Stroke(w, cap = StrokeCap.Round, join = StrokeJoin.Round)) }
    scale(1f, clin, Offset(65f, 50f)) { when (h) {
        Humeur.CALME -> trait("M41 46V53M89 46V53", 17f); Humeur.CONTENT -> trait("M31 56Q42 40 53 56M77 56Q88 40 99 56", 11f); Humeur.DORT -> trait("M31 52Q42 63 53 52M77 52Q88 63 99 52", 10f)
        Humeur.SOUCI -> trait("M41 48V55M89 48V55", 17f); Humeur.REGARDE -> { trait("M31 50L51 57L31 64", 10f); trait("M89 52V59", 17f) } } }
    when (h) { Humeur.CALME -> trait("M49 82Q65 95 81 82", 10f); Humeur.CONTENT -> trait("M45 77H85Q83 102 65 102Q47 102 45 77Z", 7f, true); Humeur.DORT -> trait("M65 87V88", 14f); Humeur.SOUCI -> trait("M50 94Q65 80 80 94", 10f); Humeur.REGARDE -> trait("M55 87H75", 10f) }
}
@Composable fun clin(): Float {
    val a = remember { Animatable(1f) }
    LaunchedEffect(Unit) { while (true) { kotlinx.coroutines.delay(4300); a.animateTo(.1f, tween(90)); a.animateTo(1f, tween(110)) } }
    return a.value
}
/** Une couche : un carré arrondi au liseré foncé. */
fun DrawScope.couche(c: Pair<Color, Color>, centre: Offset, cote: Float, angle: Float, lisere: Float = cote * .008f) = rotate(angle, centre) {
    val o = Offset(centre.x - cote / 2, centre.y - cote / 2); val r = cote * .14f
    drawRoundRect(Encre.copy(.1f), Offset(o.x - lisere, o.y - lisere), Size(cote + 2 * lisere, cote + 2 * lisere), CornerRadius(r + lisere))
    drawRoundRect(Brush.linearGradient(listOf(c.first, c.second), o, Offset(o.x + cote, o.y + cote)), o, Size(cote, cote), CornerRadius(r))
}
@Composable fun Kubi(taille: Dp, humeur: Humeur = Humeur.CALME, torsion: Float = 6f, modifier: Modifier = Modifier) {
    val k = clin(); val t by animateFloatAsState(torsion, spring(.55f, 120f), label = "")
    Canvas(modifier.size(taille)) {
        val g = size.width * .8f
        Vives.forEachIndexed { i, c -> couche(c, center, g * (1 - i * .115f), if (i == 6) 0f else (6 - i) * t) }
        val e = g * (1 - 6 * .115f) * .86f / 130f
        translate(center.x - 65 * e, center.y - 65 * e) { scale(e, Offset.Zero) { visage(humeur, k) } }
    }
}
