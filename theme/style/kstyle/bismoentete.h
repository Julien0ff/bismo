/* En-tête d'Explorer : barre de titre et barre d'outils sur une seule ligne, panneau latéral jusqu'en haut.
 * SPDX-License-Identifier: GPL-2.0-or-later */
#pragma once
#include <QObject>
#include <QPointer>
#include <QRectF>

class QAction;
class QMainWindow;
class QToolBar;
class QWidget;

namespace Bismo
{
class BoutonsFenetre;

class EnTete : public QObject
{
    Q_OBJECT
public:
    /// à appeler pour chaque widget : ne fait quelque chose que pour la barre d'outils et le chemin d'Explorer
    static void habiller(QWidget *w);
    /// vrai si ce widget est dans une fenêtre qui dessine elle-même sa barre
    static bool dans(const QWidget *w);
    bool eventFilter(QObject *o, QEvent *e) override;

private:
    explicit EnTete(QToolBar *barre, QMainWindow *fenetre);
    void ranger();
    void caler();
    void marquer();
    void arborescence();
    QRectF panneau() const;
    QToolBar *m_barre;
    QMainWindow *m_fenetre;
    BoutonsFenetre *m_boutons;
    QWidget *m_avant, *m_apres;
    QAction *m_actionAvant = nullptr, *m_actionApres = nullptr;
    bool m_cale = false, m_attend = false;
    QPoint m_appui;
    bool m_tire = false;
};
}
