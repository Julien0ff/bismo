/* SPDX-License-Identifier: GPL-2.0-or-later */
#include "bismoemplacements.h"
#include "bismoentete.h"

#include <KConfigGroup>
#include <KSharedConfig>
#include <QApplication>
#include <QCursor>
#include <QDropEvent>
#include <QPainterPath>
#include <QIcon>
#include <QListView>
#include <QPainter>
#include <QStorageInfo>
#include <QUrl>

namespace Bismo
{
// rôles de KFilePlacesModel (kfileplacesmodel.h), recopiés pour ne pas charger KIO dans toutes les applis
enum { RoleAdresse = 0x069CD12B, RoleJauge = 0x1548C5C4, RoleGroupe = 0x0a5b64ee, RoleIcone = 0x00a45c00, RoleEjecter = 0x032EDCCE };

constexpr int Dehors = 10, Dedans = 8, Icone = 22;
constexpr qreal CoinPanneau = 24, CoinLigne = 14;

struct Marges : QAbstractScrollArea { // setViewportMargins est protégé
    static void mettre(QAbstractScrollArea *a, const QMargins &m)
    {
        void (QAbstractScrollArea::*f)(const QMargins &) = &Marges::setViewportMargins;
        (a->*f)(m);
    }
};

Emplacements::Emplacements(QAbstractItemView *vue)
    : QObject(vue)
    , m_vue(vue)
    , m_glisse(new QVariantAnimation(this))
{
    m_glisse->setEasingCurve(QEasingCurve::OutCubic);
    connect(m_glisse, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) {
        m_pastille = v.toRectF();
        m_vue->viewport()->update();
    });
}

void Emplacements::habiller(QAbstractItemView *vue)
{
    if (vue->findChild<Emplacements *>(QString(), Qt::FindDirectChildrenOnly))
        return;
    auto *d = new Emplacements(vue);
    vue->installEventFilter(d);
    vue->viewport()->installEventFilter(d);
    vue->setFrameShape(QFrame::NoFrame);
    vue->setAutoFillBackground(false);
    vue->viewport()->setAutoFillBackground(false);
    vue->setMinimumWidth(236);
    vue->setVerticalScrollBarPolicy(Qt::ScrollBarAlwaysOff); // la molette suffit, la liste est courte
    Marges::mettre(vue, QMargins(Dehors, Dedans + 6, 0, Dehors + Dedans));
}

bool Emplacements::enTete() const
{
    return EnTete::dans(m_vue);
}

bool Emplacements::eventFilter(QObject *o, QEvent *e)
{
    if (o == m_vue && e->type() == QEvent::Show && enTete())
        Marges::mettre(m_vue, QMargins(Dehors, 0, 0, Dehors + Dedans));
    if (o == m_vue->viewport() && e->type() == QEvent::Paint) {
        glisser();
        toutPeindre();
        return true; // le dessin de KDE ne passe pas
    }
    if (o == m_vue && e->type() == QEvent::Paint && !enTete()) {
        QPainter p(m_vue);
        p.setRenderHint(QPainter::Antialiasing);
        p.setPen(Qt::NoPen);
        p.setBrush(m_vue->palette().color(QPalette::AlternateBase));
        p.drawRoundedRect(QRectF(m_vue->rect()).adjusted(Dehors, 0, 0, -Dehors), CoinPanneau, CoinPanneau);
        return false;
    }
    if (o == m_vue->viewport()) {
        if (e->type() == QEvent::DragEnter || e->type() == QEvent::DragMove) {
            m_depot = static_cast<QDropEvent *>(e)->position().toPoint();
            m_vue->viewport()->update();
        } else if ((e->type() == QEvent::DragLeave || e->type() == QEvent::Drop) && m_depot != QPoint(-1, -1)) {
            m_depot = QPoint(-1, -1);
            m_vue->viewport()->update();
        }
    }
    return QObject::eventFilter(o, e);
}

// la pastille est peinte sous les lignes, à sa place du moment
void Emplacements::glisser()
{
    const auto choix = m_vue->selectionModel() ? m_vue->selectionModel()->selectedIndexes() : QModelIndexList();
    if (choix.isEmpty()) {
        m_glisse->stop();
        m_choisi = QModelIndex();
        m_pastille = m_cible = QRectF();
        return;
    }
    QRect r = m_vue->visualRect(choix.first());
    r.setTop(r.bottom() + 1 - LigneEmplacement);
    const QRectF cible = QRectF(r).adjusted(Dedans, 2, -Dedans, -2);
    if (cible != m_cible) {
        const int duree = qRound(220 * KConfigGroup(KSharedConfig::openConfig(), QStringLiteral("KDE")).readEntry("AnimationDurationFactor", 1.0)); // suit le réglage de vitesse de KDE
        const bool autre = m_choisi.isValid() && m_choisi != choix.first() && !m_pastille.isEmpty();
        m_glisse->stop();
        m_cible = cible;
        if (autre && duree) {
            m_glisse->setDuration(duree);
            m_glisse->setStartValue(m_pastille);
            m_glisse->setEndValue(cible);
            m_glisse->start();
        } else { // la liste défile ou change de taille : la pastille suit tout de suite
            m_pastille = cible;
        }
    }
    m_choisi = choix.first();
    QPainter p(m_vue->viewport());
    p.setRenderHint(QPainter::Antialiasing);
    p.setPen(Qt::NoPen);
    p.setBrush(m_vue->palette().color(QPalette::Active, QPalette::Highlight));
    p.drawRoundedRect(m_pastille, CoinLigne, CoinLigne);
}

bool Emplacements::ouvreUnGroupe(const QModelIndex &index) const
{
    auto *liste = qobject_cast<QListView *>(m_vue);
    int l = index.row() - 1;
    while (l >= 0 && liste && liste->isRowHidden(l))
        --l;
    return l < 0 || index.siblingAtRow(l).data(RoleGroupe).toString() != index.data(RoleGroupe).toString();
}

// KFilePlacesView suppose partout que son propre délégué est en place (clics, éjection, tailles) : on le lui laisse et on ne fait que peindre à sa place
void Emplacements::toutPeindre()
{
    auto *liste = qobject_cast<QListView *>(m_vue);
    auto *port = m_vue->viewport();
    if (!m_vue->model())
        return;
    QPainter p(port);
    QPainterPath dedans, dehors;
    dedans.addRoundedRect(m_pastille, CoinLigne, CoinLigne);
    dehors.addRect(port->rect());
    dehors -= dedans;
    const QPoint souris = m_depot != QPoint(-1, -1) ? m_depot : port->underMouse() ? port->mapFromGlobal(QCursor::pos()) : QPoint(-1, -1);
    for (int l = 0; l < m_vue->model()->rowCount(m_vue->rootIndex()); ++l) {
        if (liste && liste->isRowHidden(l))
            continue;
        const QModelIndex index = m_vue->model()->index(l, 0, m_vue->rootIndex());
        QStyleOptionViewItem o;
        o.initFrom(m_vue);
        o.rect = m_vue->visualRect(index);
        o.font = m_vue->font();
        o.state = QStyle::State_Enabled;
        if (!o.rect.intersects(port->rect()))
            continue;
        QRect ligne = o.rect;
        ligne.setTop(ligne.bottom() + 1 - LigneEmplacement);
        if (m_vue->selectionModel() && m_vue->selectionModel()->isSelected(index))
            o.state |= QStyle::State_Selected;
        if (ligne.contains(souris))
            o.state |= QStyle::State_MouseOver;
        // blanc sur la pastille, encre normale ailleurs : le nom reste lisible pendant qu'elle glisse
        p.setClipPath(dehors);
        paint(&p, o, index, false);
        if (m_pastille.intersects(o.rect)) {
            p.setClipPath(dedans);
            paint(&p, o, index, true);
        }
    }
}

void Emplacements::paint(QPainter *p, const QStyleOptionViewItem &option, const QModelIndex &index, bool blanc) const
{
    p->save();
    p->setRenderHint(QPainter::Antialiasing);
    const QPalette &pal = option.palette;
    QRect r = option.rect;

    // titre du groupe
    if (r.height() > LigneEmplacement && ouvreUnGroupe(index)) {
        const QRect t(r.left() + Dedans + 12, r.top(), r.width() - 2 * Dedans - 12, r.height() - LigneEmplacement);
        QFont f = option.font;
        f.setStyleName(QString());
        f.setWeight(QFont::Medium);
        f.setPointSizeF(f.pointSizeF() * .95);
        p->setFont(f);
        p->setPen(pal.color(QPalette::PlaceholderText));
        const QString s = index.data(RoleGroupe).toString();
        p->drawText(t, Qt::AlignBottom | Qt::AlignLeft, QFontMetrics(f).elidedText(s, Qt::ElideRight, t.width()));
        r.setTop(r.bottom() + 1 - LigneEmplacement);
    }

    const bool choisi = option.state & QStyle::State_Selected, survol = option.state & QStyle::State_MouseOver;
    const QRectF l = QRectF(r).adjusted(Dedans, 2, -Dedans, -2);
    if (survol && !choisi && !blanc) {
        QColor c = pal.color(QPalette::Text);
        c.setAlphaF(.08);
        p->setPen(Qt::NoPen);
        p->setBrush(c);
        p->drawRoundedRect(l, CoinLigne, CoinLigne);
    }

    const bool envers = option.direction == Qt::RightToLeft;
    auto place = [&](qreal x, qreal w, qreal h) { // x compté depuis le début de la ligne
        return QRectF(envers ? l.right() - x - w : l.left() + x, l.center().y() - h / 2, w, h).toRect();
    };
    auto trait = [](const QString &n) {
        return QIcon::fromTheme(n + QLatin1String("-symbolic"), QIcon::fromTheme(n));
    };
    const auto mode = blanc ? QIcon::Selected : QIcon::Normal;
    QString nom = index.data(RoleIcone).toString();
    if (nom.endsWith(QLatin1String("-symbolic")))
        nom.chop(9);
    QIcon ic = nom.isEmpty() ? index.data(Qt::DecorationRole).value<QIcon>() : trait(nom);
    ic.paint(p, place(12, Icone, Icone), Qt::AlignCenter, mode);

    qreal fin = 12;
    if (index.data(RoleEjecter).toBool()) {
        trait(QStringLiteral("media-eject")).paint(p, place(l.width() - 18, 16, 16), Qt::AlignCenter, mode);
        fin = 26;
    }

    QFont f = option.font;
    if (choisi) {
        f.setStyleName(QString());
        f.setWeight(QFont::DemiBold);
    }
    p->setFont(f);
    const QColor encre = blanc ? pal.color(QPalette::Active, QPalette::HighlightedText) : pal.color(QPalette::Text);
    p->setPen(encre);
    const qreal debut = 12 + Icone + 12;
    QRect t = place(debut, l.width() - debut - fin, l.height());

    const QUrl u = index.data(RoleAdresse).toUrl();
    if (index.data(RoleJauge).toBool() && u.isLocalFile()) {
        const QStorageInfo d(u.toLocalFile());
        if (d.isValid() && d.bytesTotal() > 0) {
            const qreal pris = 1 - qreal(d.bytesAvailable()) / d.bytesTotal();
            QRectF j(t.left(), l.bottom() - 9, t.width(), 4);
            t.setBottom(int(j.top()) - 1);
            QColor c = encre;
            c.setAlphaF(.18);
            p->setPen(Qt::NoPen);
            p->setBrush(c);
            p->drawRoundedRect(j, 2, 2);
            j.setWidth(std::max(4., j.width() * pris));
            if (envers)
                j.moveRight(t.right());
            p->setBrush(pris > .95 ? QColor(0xff5fb0) : choisi ? encre : pal.color(QPalette::Active, QPalette::Highlight));
            p->drawRoundedRect(j, 2, 2);
            p->setPen(encre);
        }
    }
    p->drawText(t, Qt::AlignVCenter | (envers ? Qt::AlignRight : Qt::AlignLeft) | Qt::TextSingleLine, QFontMetrics(f).elidedText(index.data().toString(), Qt::ElideRight, t.width()));
    p->restore();
}
}
