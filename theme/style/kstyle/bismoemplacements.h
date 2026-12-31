/* Barre latérale « Emplacements » (Fichiers, boîtes Ouvrir et Enregistrer) : un panneau arrondi, lignes de 44 px, icônes au trait.
 * SPDX-License-Identifier: GPL-2.0-or-later */
#pragma once
#include <QAbstractItemView>
#include <QPersistentModelIndex>
#include <QObject>
#include <QStyleOptionViewItem>
#include <QVariantAnimation>

namespace Bismo
{
constexpr int LigneEmplacement = 44;

class Emplacements : public QObject
{
    Q_OBJECT
public:
    /// habille la vue ; sans effet si c'est déjà fait
    static void habiller(QAbstractItemView *vue);

    bool eventFilter(QObject *o, QEvent *e) override;

private:
    explicit Emplacements(QAbstractItemView *vue);
    void glisser();
    void toutPeindre();
    void paint(QPainter *p, const QStyleOptionViewItem &option, const QModelIndex &index, bool blanc) const;
    bool ouvreUnGroupe(const QModelIndex &index) const;
    QAbstractItemView *m_vue;
    bool enTete() const; // Explorer : le titre et le fond du panneau sont dessinés par la fenêtre
    QVariantAnimation *m_glisse; // la pastille va d'une ligne à l'autre
    QPersistentModelIndex m_choisi;
    QRectF m_pastille, m_cible;
    QPoint m_depot{-1, -1}; // où l'on s'apprête à déposer
};
}
