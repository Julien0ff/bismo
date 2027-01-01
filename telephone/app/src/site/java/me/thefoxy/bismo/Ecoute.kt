package me.thefoxy.bismo

/** L'app du site ne lit pas les notifications : Play Protect bloquerait son installation. La vraie écoute est dans src/play. */
object Ecoute {
    const val POSSIBLE = false
    fun permise() = false
    fun toutEnvoyer() {}
    fun retirer(cle: String) {}
    fun repondre(id: String, texte: String) {}
    fun agir(cle: String, action: String) {}
}
