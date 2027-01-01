package me.thefoxy.bismo

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.RoundRect
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathFillType
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.core.content.ContextCompat
import androidx.core.view.WindowCompat
import androidx.lifecycle.compose.LocalLifecycleOwner
import com.google.zxing.BarcodeFormat
import com.google.zxing.BinaryBitmap
import com.google.zxing.DecodeHintType
import com.google.zxing.PlanarYUVLuminanceSource
import com.google.zxing.common.HybridBinarizer
import com.google.zxing.qrcode.QRCodeReader
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.withContext
import java.util.concurrent.Executors

/** La première fois : accueil, viseur, liaison. */
@Composable fun Liaison1(invitation: Invitation?, vue: () -> Unit) {
    var scan by remember { mutableStateOf(false) }; var lien by remember { mutableStateOf<Invitation?>(null) }; var rate by remember { mutableStateOf<String?>(null) }; var fait by remember { mutableStateOf(false) }
    val c = teintes(); val x = LocalContext.current; val ecran = LocalView.current
    LaunchedEffect(scan, c.nuit) { WindowCompat.getInsetsController((ecran.context as Activity).window, ecran).run { isAppearanceLightStatusBars = !scan && !c.nuit; isAppearanceLightNavigationBars = !scan && !c.nuit } }
    val camera = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { if (it) scan = true else rate = t("Sans la caméra, je ne peux pas lire le code. Autorise-la dans les réglages du téléphone.", "I can’t read the code without the camera. Allow it in your phone’s settings.") }
    val notifs = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { }
    LaunchedEffect(lien) { lien?.let { i -> rate = null; val r = withContext(Dispatchers.IO) { Central.lier(i) }; if (r == null) { fait = true; if (android.os.Build.VERSION.SDK_INT >= 33) notifs.launch(Manifest.permission.POST_NOTIFICATIONS) } else rate = r; lien = null; vue() } }
    BackHandler(scan) { scan = false }
    if (scan) { Viseur { scan = false; lien = it }; return }
    Column(Modifier.fillMaxSize().systemBarsPadding().padding(28.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Spacer(Modifier.weight(1f))
        Kubi(300.dp, if (lien != null) Humeur.REGARDE else if (rate != null && invitation == null) Humeur.SOUCI else if (fait) Humeur.CONTENT else Humeur.CALME, if (lien != null) 13f else 6f)
        Spacer(Modifier.weight(.6f))
        val dire = Modifier.fillMaxWidth().semantics { liveRegion = LiveRegionMode.Polite }
        when {
            lien != null -> { Mot(t("Je relie les deux…", "Connecting them…"), 32, FontWeight.Bold, c.texte, dire); Mot(t("Garde le téléphone près du PC.", "Keep your phone near your PC."), 17, couleur = c.gris, modifier = Modifier.fillMaxWidth().padding(top = 10.dp, bottom = 84.dp)) }
            invitation != null -> { // ouvert par un lien, pas par le viseur : une page web pourrait en être à l'origine, on demande
                Mot(t("Relier à « ${invitation.pc.nom} » ?", "Connect to “${invitation.pc.nom}”?"), 32, FontWeight.Bold, c.texte, dire)
                Mot(t("N’accepte que si c’est ton propre PC, et que tu es en train de le relier.", "Only accept if this is your own PC and you’re connecting it right now."), 17, couleur = c.gris, modifier = Modifier.fillMaxWidth().padding(top = 10.dp, bottom = 26.dp))
                Bouton(t("Relier", "Connect"), Modifier.fillMaxWidth(), fond = Violet) { lien = invitation }; Bouton(t("Annuler", "Cancel"), Modifier.fillMaxWidth(), fond = Color.Transparent, couleur = c.texte) { vue() } }
            else -> {
                Mot(if (rate != null) t("Ça n’a pas marché.", "That didn’t work.") else t("Relie ton PC.", "Connect your PC."), 32, FontWeight.Bold, c.texte, dire.semantics { heading() })
                Mot(rate ?: t("Sur le PC, ouvre l’app Téléphone : elle affiche un code à scanner. Pas de compte, rien ne passe par Internet.", "On your PC, open the Phone app: it shows a code to scan. No account, nothing goes through the Internet."), 17, couleur = c.gris, modifier = Modifier.fillMaxWidth().padding(top = 10.dp, bottom = 26.dp))
                Bouton(t("Scanner le code", "Scan the code"), Modifier.fillMaxWidth(), fond = Violet) { rate = null; if (x.checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) scan = true else camera.launch(Manifest.permission.CAMERA) }
                Confidentialite(c.gris, Modifier.padding(top = 6.dp)) }
        }
    }
}

@Composable private fun Viseur(trouve: (Invitation) -> Unit) {
    val x = LocalContext.current; val vie = LocalLifecycleOwner.current; var autre by remember { mutableStateOf(false) }
    val fil = remember { Executors.newSingleThreadExecutor() }; val vue = remember { PreviewView(x) }
    DisposableEffect(Unit) {
        val f = ProcessCameraProvider.getInstance(x); val lecteur = QRCodeReader(); var fini = false
        f.addListener({
            if (fini) return@addListener
            val a = ImageAnalysis.Builder().setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST).setResolutionSelector(androidx.camera.core.resolutionselector.ResolutionSelector.Builder().setResolutionStrategy(androidx.camera.core.resolutionselector.ResolutionStrategy(android.util.Size(1280, 720), androidx.camera.core.resolutionselector.ResolutionStrategy.FALLBACK_RULE_CLOSEST_HIGHER_THEN_LOWER)).build()).build()
            a.setAnalyzer(fil) { img -> img.use {
                if (fini) return@use
                val p = it.planes[0]; val o = ByteArray(p.buffer.remaining()); p.buffer.get(o)
                runCatching { lecteur.reset(); lecteur.decode(BinaryBitmap(HybridBinarizer(PlanarYUVLuminanceSource(o, p.rowStride, it.height, 0, 0, it.width, it.height, false))), mapOf(DecodeHintType.TRY_HARDER to true, DecodeHintType.POSSIBLE_FORMATS to listOf(BarcodeFormat.QR_CODE))).text }.onSuccess { s ->
                    val i = Invitation.lire(s); x.mainExecutor.execute { if (i == null) autre = true else if (!fini) { fini = true; trouve(i) } } } } }
            runCatching { val pr = Preview.Builder().build().apply { surfaceProvider = vue.surfaceProvider }; f.get().unbindAll(); f.get().bindToLifecycle(vie, CameraSelector.DEFAULT_BACK_CAMERA, pr, a) }.onFailure { noter("caméra", it) }
        }, x.mainExecutor)
        onDispose { fini = true; runCatching { f.get().unbindAll() }; fil.shutdown() }
    }
    Box(Modifier.fillMaxSize().background(Color(0xFF120E22))) {
        AndroidView({ vue }, Modifier.fillMaxSize())
        Canvas(Modifier.fillMaxSize()) {
            val s = size.width * .74f; val o = Offset((size.width - s) / 2, (size.height - s) * .5f); val r = CornerRadius(44.dp.toPx())
            drawPath(Path().apply { fillType = PathFillType.EvenOdd; addRect(androidx.compose.ui.geometry.Rect(Offset.Zero, size)); addRoundRect(RoundRect(o.x, o.y, o.x + s, o.y + s, r)) }, Color(0xB8120E22)); drawRoundRect(Color.White, o, Size(s, s), r, style = Stroke(5.dp.toPx()))
        }
        Column(Modifier.fillMaxSize().systemBarsPadding().padding(28.dp)) {
            Mot(t("Montre-moi l’écran de ton PC", "Show me your PC’s screen"), 28, FontWeight.Bold, Color.White, Modifier.semantics { heading() }); Spacer(Modifier.weight(1f))
            Mot(if (autre) t("Ce code n’est pas celui de Bismo. Ouvre l’app Téléphone sur le PC.", "That’s not a Bismo code. Open the Phone app on your PC.") else t("Rien ne passe par Internet.\nAucun compte à créer.", "Nothing goes through the Internet.\nNo account needed."), 16, couleur = Color.White, modifier = Modifier.fillMaxWidth().semantics { liveRegion = LiveRegionMode.Polite }, centre = true)
        }
    }
}
