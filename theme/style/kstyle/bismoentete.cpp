/* SPDX-License-Identifier: GPL-2.0-or-later */
#include "bismoentete.h"

#include <QAbstractButton>
#include <QAction>
#include <QApplication>
#include <QDockWidget>
#include <QLayout>
#include <QMainWindow>
#include <QMenu>
#include <QMouseEvent>
#include <QPainter>
#include <QPainterPath>
#include <QStyle>
#include <QTimer>
#include <QToolBar>
#include <QVariantAnimation>
#include <QWindow>
#include <dlfcn.h>

namespace Bismo
{
constexpr int Hauteur = 64, Dehors = 10, Bouton = 44, Capsule = 36, Bord = 14;
constexpr qreal CoinPanneau = 24;
// caractère invisible mis au bout du titre : la décoration (theme/fenetres) y reconnaît une fenêtre qui dessine sa propre barre
const QChar Marque(0x2060);

// Les signes de la capsule : traits épais aux bouts ronds, et un carré plein posé devant son ombre pâle.
// Le même dessin est dans theme/fenetres/fenetres.cpp : les changer ensemble.
enum class Signe { Reduire, Agrandir, Retablir, Fermer };
static void dessinerSigne(QPainter *p, Signe s, const QColor &encre)
{
    p->setBrush(Qt::NoBrush);
    p->setPen(QPen(encre, 2.6, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
    if (s == Signe::Reduire) {
        p->drawLine(QPointF(-5.5, 0), QPointF(5.5, 0));
    } else if (s == Signe::Fermer) {
        p->drawLine(QPointF(-5, -5), QPointF(5, 5));
        p->drawLine(QPointF(5, -5), QPointF(-5, 5));
    } else {
        // le carré plein est en haut à droite ; une fois la fenêtre agrandie, il redescend
        const qreal d = s == Signe::Agrandir ? 1 : -1;
        const QRectF devant(-5.5 + 2.5 * d, -5.5 - 2.5 * d, 11, 11), derriere(-5.5 - 2.5 * d, -5.5 + 2.5 * d, 11, 11);
        QPainterPath ombre, trou, carre;
        ombre.addRoundedRect(derriere, 3, 3);
        trou.addRoundedRect(devant.adjusted(-1.8, -1.8, 1.8, 1.8), 4.6, 4.6);
        carre.addRoundedRect(devant, 3, 3);
        QColor pale = encre;
        pale.setAlphaF(encre.alphaF() * .32);
        p->setPen(Qt::NoPen);
        p->fillPath(ombre.subtracted(trou), pale);
        p->fillPath(carre, encre);
    }
}

class BoutonFenetre : public QAbstractButton
{
public:
    enum Role { Reduire, Agrandir, Fermer };
    BoutonFenetre(Role r, QWidget *parent)
        : QAbstractButton(parent)
        , m_role(r)
        , m_anim(new QVariantAnimation(this))
    {
        setFocusPolicy(Qt::NoFocus);
        setAttribute(Qt::WA_Hover);
        const QString nom = r == Reduire ? QStringLiteral("Réduire") : r == Agrandir ? QStringLiteral("Agrandir") : QStringLiteral("Fermer");
        setAccessibleName(nom);
        setToolTip(nom);
        m_anim->setStartValue(0.0);
        m_anim->setEndValue(1.0);
        connect(m_anim, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) {
            m_survol = v.toReal();
            update();
        });
        connect(this, &QAbstractButton::clicked, this, [this] {
            auto *w = window();
            if (m_role == Reduire)
                w->showMinimized();
            else if (m_role == Fermer)
                w->close();
            else
                w->isMaximized() ? w->showNormal() : w->showMaximized();
        });
    }

protected:
    void enterEvent(QEnterEvent *) override { animer(true); }
    void leaveEvent(QEvent *) override { animer(false); }
    void paintEvent(QPaintEvent *) override
    {
        QPainter p(this);
        p.setRenderHint(QPainter::Antialiasing);
        const QColor encre = palette().color(QPalette::WindowText);
        p.translate(Bouton / 2., height() / 2.);
        QColor fond = m_role == Fermer ? QColor(0xd4, 0x1f, 0x56) : encre;
        fond.setAlphaF(m_role == Fermer ? m_survol : (isDown() ? .2 : .12 * m_survol));
        if (isDown() && m_role == Fermer)
            fond = QColor(0xd4, 0x1f, 0x56).darker(118);
        p.setPen(Qt::NoPen);
        p.setBrush(fond);
        const QRectF rond(-Capsule / 2. + 3, -Capsule / 2. + 3, Capsule - 6, Capsule - 6);
        p.drawRoundedRect(rond, rond.height() / 2, rond.height() / 2);
        const QColor trait = m_role == Fermer && (m_survol > .5 || isDown()) ? QColor(Qt::white) : encre;
        dessinerSigne(&p, m_role == Reduire ? Signe::Reduire : m_role == Fermer ? Signe::Fermer : window()->isMaximized() ? Signe::Retablir : Signe::Agrandir, trait);
    }

private:
    void animer(bool dedans)
    {
        m_anim->setDuration(style()->styleHint(QStyle::SH_Widget_Animation_Duration, nullptr, this) > 0 ? 140 : 0);
        m_anim->setDirection(dedans ? QAbstractAnimation::Forward : QAbstractAnimation::Backward);
        if (m_anim->state() != QAbstractAnimation::Running)
            m_anim->start();
    }
    Role m_role;
    QVariantAnimation *m_anim;
    qreal m_survol = 0;
};

class BoutonsFenetre : public QWidget
{
public:
    explicit BoutonsFenetre(QWidget *parent)
        : QWidget(parent)
    {
        for (int i = 0; i < 3; ++i)
            m_b[i] = new BoutonFenetre(BoutonFenetre::Role(i), this);
    }
    static int largeur() { return 3 * Bouton + Bord; }

protected:
    void resizeEvent(QResizeEvent *) override
    {
        // le dernier va jusqu'au bord : en plein écran, on ferme en lançant la souris dans le coin
        for (int i = 0; i < 3; ++i)
            m_b[i]->setGeometry(i * Bouton, 0, Bouton + (i == 2 ? Bord : 0), height());
    }
    void paintEvent(QPaintEvent *) override
    {
        QPainter p(this);
        p.setRenderHint(QPainter::Antialiasing);
        QColor c = palette().color(QPalette::WindowText);
        c.setAlphaF(.07);
        p.setPen(Qt::NoPen);
        p.setBrush(c);
        p.drawRoundedRect(QRectF(0, (height() - Capsule) / 2., 3 * Bouton, Capsule), Capsule / 2., Capsule / 2.);
    }

private:
    BoutonFenetre *m_b[3];
};

static bool explorer()
{
    static const bool oui = qApp->applicationName() == QLatin1String("dolphin");
    return oui;
}

bool EnTete::dans(const QWidget *w)
{
    return explorer() && w && qobject_cast<QMainWindow *>(w->window());
}

void EnTete::habiller(QWidget *w)
{
    if (!explorer())
        return;
    if (auto *b = qobject_cast<QToolBar *>(w)) {
        auto *f = qobject_cast<QMainWindow *>(b->parentWidget());
        if (f && b->objectName() == QLatin1String("mainToolBar") && !b->findChild<EnTete *>(QString(), Qt::FindDirectChildrenOnly))
            new EnTete(b, f);
    }
}

EnTete::EnTete(QToolBar *barre, QMainWindow *fenetre)
    : QObject(barre)
    , m_barre(barre)
    , m_fenetre(fenetre)
    , m_boutons(new BoutonsFenetre(barre))
    , m_avant(new QWidget(barre))
    , m_apres(new QWidget(barre))
{
    barre->installEventFilter(this);
    fenetre->installEventFilter(this);
    marquer();
    // les panneaux, le chemin et les menus n'existent pas encore tous
    QTimer::singleShot(0, this, [this] {
        for (auto *d : m_fenetre->findChildren<QDockWidget *>())
            d->installEventFilter(this);
        for (auto *w : m_fenetre->findChildren<QWidget *>())
            if (w->inherits("KUrlNavigator")) {
                w->installEventFilter(this);
                w->setAutoFillBackground(false);
                // KUrlNavigator::setBackgroundEnabled(false), sans lier KIO à toutes les applis
                using Fond = void (*)(QWidget *, bool);
                if (auto f = reinterpret_cast<Fond>(dlsym(RTLD_DEFAULT, "_ZN13KUrlNavigator20setBackgroundEnabledEb")))
                    f(w, false);
                QFont f = QApplication::font(); // le chemin sert de titre : le dossier ouvert en gras, ses parents plus légers
                f.setPointSizeF(f.pointSizeF() * 1.24);
                w->setFont(f);
            }
        arborescence();
        ranger();
    });
}

// deux cales tiennent la place du panneau et des boutons ; KDE refait la barre quand on la personnalise, on les remet alors aux bouts
void EnTete::caler()
{
    if (m_cale)
        return;
    m_cale = true;
    const auto a = m_barre->actions();
    if (!m_actionAvant) {
        m_actionAvant = a.isEmpty() ? m_barre->addWidget(m_avant) : m_barre->insertWidget(a.first(), m_avant);
        m_actionApres = m_barre->addWidget(m_apres);
    } else {
        if (a.isEmpty() || a.first() != m_actionAvant)
            m_barre->insertAction(a.isEmpty() ? nullptr : a.first(), m_actionAvant);
        if (m_barre->actions().last() != m_actionApres)
            m_barre->addAction(m_actionApres);
    }
    m_cale = false;
}

void EnTete::marquer()
{
    const QString t = m_fenetre->windowTitle();
    if (!t.contains(Marque))
        m_fenetre->setWindowTitle(t + Marque);
}

QRectF EnTete::panneau() const
{
    int droite = 0;
    for (auto *d : m_fenetre->findChildren<QDockWidget *>())
        if (d->isVisible() && !d->isFloating() && m_fenetre->dockWidgetArea(d) == Qt::LeftDockWidgetArea)
            droite = std::max(droite, d->geometry().right() + 1);
    return droite ? QRectF(Dehors, Dehors, droite - Dehors, m_fenetre->height() - 2 * Dehors) : QRectF();
}

void EnTete::ranger()
{
    const QRectF p = panneau();
    caler();
    m_avant->setFixedSize(p.isEmpty() ? Dehors : int(p.right()) + 6, Hauteur - 12);
    m_apres->setFixedSize(BoutonsFenetre::largeur() + 6, Hauteur - 12);
    m_boutons->setGeometry(m_barre->width() - BoutonsFenetre::largeur(), 0, BoutonsFenetre::largeur(), m_barre->height());
    m_boutons->raise();
    m_fenetre->update();
    // l'arbre des dossiers se pose sur le même panneau que les emplacements
    if (auto *d = m_fenetre->findChild<QDockWidget *>(QStringLiteral("foldersDock")); d && d->widget()) {
        d->widget()->setContentsMargins(Dehors + 8, 4, 8, Dehors + 12);
        QPalette pal = m_fenetre->palette();
        for (auto g : {QPalette::Active, QPalette::Inactive, QPalette::Disabled})
            pal.setColor(g, QPalette::Base, pal.color(g, QPalette::AlternateBase));
        if (d->widget()->palette().color(QPalette::Base) != pal.color(QPalette::Base))
            d->widget()->setPalette(pal);
    }
}

// « Affichage » gagne une entrée : l'arborescence des dossiers, dans le panneau latéral
void EnTete::arborescence()
{
    QMenu *menu = nullptr;
    for (auto *x : m_barre->actions())
        if (x->objectName() == QLatin1String("view_settings"))
            menu = x->menu();
    auto *dossiers = m_fenetre->findChild<QAction *>(QStringLiteral("show_folders_panel"));
    if (!menu || !dossiers)
        return;
    auto *a = new QAction(QIcon::fromTheme(QStringLiteral("view-list-tree-symbolic"), QIcon::fromTheme(QStringLiteral("view-list-tree"))), QStringLiteral("Arborescence des dossiers"), this);
    a->setCheckable(true);
    // l'un ou l'autre : empilés, les deux panneaux seraient trop courts
    auto *lieux = m_fenetre->findChild<QAction *>(QStringLiteral("show_places_panel"));
    auto accorder = [dossiers, lieux](bool arbre) {
        if (dossiers->isChecked() != arbre)
            dossiers->trigger();
        if (lieux && lieux->isChecked() == arbre)
            lieux->trigger();
    };
    connect(a, &QAction::triggered, this, accorder);
    connect(menu, &QMenu::aboutToShow, this, [menu, a, dossiers] {
        a->setChecked(dossiers->isChecked());
        if (!menu->actions().contains(a)) {
            QAction *avant = nullptr; // juste après les façons d'afficher (premier séparateur)
            for (auto *x : menu->actions())
                if (x->isSeparator()) {
                    avant = x;
                    break;
                }
            menu->insertAction(avant, a);
        }
    });
}

bool EnTete::eventFilter(QObject *o, QEvent *e)
{
    if (o == m_fenetre) {
        if (e->type() == QEvent::WindowTitleChange) {
            marquer();
        } else if (e->type() == QEvent::WindowStateChange) {
            m_boutons->update();
        } else if (e->type() == QEvent::Resize || e->type() == QEvent::PaletteChange) {
            ranger();
        } else if (e->type() == QEvent::Paint) {
            const QRectF r = panneau();
            if (!r.isEmpty()) {
                QPainter p(m_fenetre);
                p.setRenderHint(QPainter::Antialiasing);
                p.setPen(Qt::NoPen);
                p.setBrush(m_fenetre->palette().color(QPalette::AlternateBase));
                p.drawRoundedRect(r, CoinPanneau, CoinPanneau);
                QFont f = QApplication::font();
                f.setStyleName(QString());
                f.setWeight(QFont::Bold);
                f.setPointSizeF(f.pointSizeF() * 1.4);
                p.setFont(f);
                p.setPen(m_fenetre->palette().color(QPalette::Text));
                const QRectF t(r.left() + 20, 0, r.width() - 40, m_barre->height());
                p.drawText(t, Qt::AlignVCenter | Qt::AlignLeft, QFontMetricsF(f).elidedText(QStringLiteral("Explorer"), Qt::ElideRight, t.width()));
            }
        }
        return false;
    }
    if (o == m_barre) {
        if (e->type() == QEvent::Resize || e->type() == QEvent::Show)
            ranger();
        else if ((e->type() == QEvent::ActionAdded || e->type() == QEvent::ActionRemoved) && !m_cale && !m_attend) {
            m_attend = true;
            QTimer::singleShot(0, this, [this] {
                m_attend = false;
                ranger();
            });
        }
        if (e->type() == QEvent::MouseButtonDblClick && static_cast<QMouseEvent *>(e)->button() == Qt::LeftButton) {
            m_fenetre->isMaximized() ? m_fenetre->showNormal() : m_fenetre->showMaximized();
            return true;
        }
        return false;
    }
    if (qobject_cast<QDockWidget *>(o)) {
        if (e->type() == QEvent::Resize || e->type() == QEvent::Move || e->type() == QEvent::Show || e->type() == QEvent::Hide)
            QTimer::singleShot(0, this, &EnTete::ranger);
        return false;
    }
    if (e->type() == QEvent::Paint) { // la flèche de tête ne sert que si le début du chemin est caché, faute de place
        QWidget *tete = nullptr;
        bool cache = false;
        for (auto *w : static_cast<QWidget *>(o)->findChildren<QWidget *>(QString(), Qt::FindDirectChildrenOnly)) {
            if (w->inherits("KDEPrivate::KUrlNavigatorDropDownButton"))
                tete = w;
            else if (w->inherits("KDEPrivate::KUrlNavigatorButton"))
                cache |= !w->isVisible();
        }
        if (tete && tete->maximumWidth() != (cache ? 19 : 0))
            QTimer::singleShot(0, tete, [tete, cache] {
                tete->setFixedWidth(cache ? 19 : 0);
            });
        return false;
    }
    // le vide à droite du chemin : cliquer permet d'écrire l'adresse, tirer déplace la fenêtre
    if (e->type() == QEvent::MouseButtonPress) {
        auto *m = static_cast<QMouseEvent *>(e);
        m_appui = m->globalPosition().toPoint();
        m_tire = m->button() == Qt::LeftButton;
    } else if (e->type() == QEvent::MouseMove && m_tire) {
        if ((static_cast<QMouseEvent *>(e)->globalPosition().toPoint() - m_appui).manhattanLength() > QApplication::startDragDistance()) {
            m_tire = false;
            if (auto *w = m_fenetre->windowHandle())
                w->startSystemMove();
            return true;
        }
    } else if (e->type() == QEvent::MouseButtonRelease) {
        m_tire = false;
    }
    return false;
}
}
