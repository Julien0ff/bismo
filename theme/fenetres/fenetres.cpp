// SPDX-License-Identifier: GPL-3.0-or-later
// Les fenêtres de Bismo : titre à gauche, boutons réunis dans une capsule à droite, grands coins ronds.
#include <KDecoration3/DecoratedWindow>
#include <KDecoration3/Decoration>
#include <KDecoration3/DecorationButton>
#include <KDecoration3/DecorationButtonGroup>
#include <KDecoration3/DecorationSettings>
#include <KDecoration3/DecorationShadow>
#include <KPluginFactory>
#include <QPainter>
#include <QPainterPath>
#include <QVariantAnimation>
#include <cmath>
#include <map>

using namespace KDecoration3;

namespace
{
constexpr qreal Barre = 52; // hauteur de la barre de titre
constexpr qreal Capsule = 36; // hauteur de la capsule des boutons
constexpr qreal Bouton = 44; // largeur à cliquer ; la hauteur à cliquer est toute la barre
constexpr qreal Coin = 28;
constexpr qreal Bord = 10; // de la capsule au bord droit

QColor voile(QColor c, qreal a)
{
    c.setAlphaF(a);
    return c;
}

// Flou gaussien approché par trois passes de moyenne, sur l'opacité seule.
void flouter(QImage &img, int r)
{
    const int w = img.width(), h = img.height();
    std::vector<int> src(w * h), dst(w * h);
    for (int y = 0; y < h; ++y) {
        const uchar *l = img.constScanLine(y);
        for (int x = 0; x < w; ++x)
            src[y * w + x] = l[x] * 256;
    }
    auto passe = [&](int n, int m, auto idx) {
        for (int j = 0; j < m; ++j) {
            qint64 s = 0;
            for (int i = 0; i <= r && i < n; ++i)
                s += src[idx(i, j)];
            for (int i = 0; i < n; ++i) {
                dst[idx(i, j)] = s / (2 * r + 1);
                if (i + r + 1 < n)
                    s += src[idx(i + r + 1, j)];
                if (i - r >= 0)
                    s -= src[idx(i - r, j)];
            }
        }
        src.swap(dst);
    };
    for (int k = 0; k < 3; ++k) {
        passe(w, h, [w](int i, int j) { return j * w + i; });
        passe(h, w, [w](int i, int j) { return i * w + j; });
    }
    for (int y = 0; y < h; ++y) {
        uchar *l = img.scanLine(y);
        for (int x = 0; x < w; ++x)
            l[x] = uchar(std::min(255, src[y * w + x] / 256));
    }
}
}

// Les signes de la capsule : traits épais aux bouts ronds, et un carré plein posé devant son ombre pâle.
// Le même dessin est dans theme/style/kstyle/bismoentete.cpp : les changer ensemble.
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

class BismoBouton : public DecorationButton
{
    Q_OBJECT
public:
    explicit BismoBouton(QObject *parent, const QVariantList &args)
        : BismoBouton(args.at(0).value<DecorationButtonType>(), args.at(1).value<Decoration *>(), parent)
    {
    }
    BismoBouton(DecorationButtonType type, Decoration *deco, QObject *parent)
        : DecorationButton(type, deco, parent)
        , m_anim(new QVariantAnimation(this))
    {
        setGeometry(QRectF(0, 0, Bouton, Barre));
        m_anim->setStartValue(0.0);
        m_anim->setEndValue(1.0);
        connect(m_anim, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) {
            m_survol = v.toReal();
            update();
        });
        connect(this, &DecorationButton::hoveredChanged, this, [this](bool h) {
            m_anim->setDuration(this->decoration()->settings()->property("animationsDisabled").toBool() ? 0 : 140);
            m_anim->setDirection(h ? QAbstractAnimation::Forward : QAbstractAnimation::Backward);
            if (m_anim->state() != QAbstractAnimation::Running)
                m_anim->start();
        });
        auto *w = deco->window();
        switch (type) {
        case DecorationButtonType::Minimize:
            setVisible(w->isMinimizeable());
            connect(w, &DecoratedWindow::minimizeableChanged, this, &DecorationButton::setVisible);
            break;
        case DecorationButtonType::Maximize:
            setVisible(w->isMaximizeable());
            connect(w, &DecoratedWindow::maximizeableChanged, this, &DecorationButton::setVisible);
            break;
        case DecorationButtonType::Close:
            setVisible(w->isCloseable());
            connect(w, &DecoratedWindow::closeableChanged, this, &DecorationButton::setVisible);
            break;
        case DecorationButtonType::ContextHelp:
            setVisible(w->providesContextHelp());
            connect(w, &DecoratedWindow::providesContextHelpChanged, this, &DecorationButton::setVisible);
            break;
        default:
            break;
        }
    }

    void paint(QPainter *p, const QRectF &) override
    {
        if (!decoration())
            return;
        auto *w = decoration()->window();
        const auto etat = w->isActive() ? ColorGroup::Active : ColorGroup::Inactive;
        const QColor encre = w->color(etat, ColorRole::Foreground);
        const bool fermer = type() == DecorationButtonType::Close;
        p->save();
        p->setRenderHint(QPainter::Antialiasing);
        const QPointF c(geometry().left() + Bouton / 2, geometry().center().y()); // le dernier bouton est plus large que son dessin
        p->translate(c);
        const QRectF rond(-Capsule / 2 + 3, -Capsule / 2 + 3, Capsule - 6, Capsule - 6);
        p->setPen(Qt::NoPen);
        QColor fond = fermer ? QColor(0xd4, 0x1f, 0x56) : encre;
        const qreal force = fermer ? m_survol : 0.12 * m_survol;
        if (isPressed())
            fond = fermer ? fond.darker(118) : voile(encre, 0.2);
        else
            fond.setAlphaF(force);
        if (isChecked() && !isPressed() && type() != DecorationButtonType::Maximize)
            fond = voile(encre, 0.16 + force);
        p->setBrush(fond);
        p->drawRoundedRect(rond, rond.height() / 2, rond.height() / 2);

        QColor trait = fermer && (m_survol > 0.5 || isPressed()) ? QColor(Qt::white) : encre;
        if (!isEnabled())
            trait = voile(trait, 0.4);
        QPen plume(trait, 2, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin);
        p->setPen(plume);
        p->setBrush(Qt::NoBrush);
        switch (type()) {
        case DecorationButtonType::Minimize:
            dessinerSigne(p, Signe::Reduire, trait);
            break;
        case DecorationButtonType::Maximize:
            dessinerSigne(p, isChecked() ? Signe::Retablir : Signe::Agrandir, trait);
            break;
        case DecorationButtonType::Close:
            dessinerSigne(p, Signe::Fermer, trait);
            break;
        case DecorationButtonType::Menu:
            w->icon().paint(p, QRect(-11, -11, 22, 22));
            break;
        case DecorationButtonType::KeepAbove:
            p->drawPolyline(QPolygonF{QPointF(-5, 2.5), QPointF(0, -2.5), QPointF(5, 2.5)});
            break;
        case DecorationButtonType::KeepBelow:
            p->drawPolyline(QPolygonF{QPointF(-5, -2.5), QPointF(0, 2.5), QPointF(5, -2.5)});
            break;
        case DecorationButtonType::ContextHelp: {
            QPainterPath q;
            q.moveTo(-3, -3);
            q.cubicTo(-3, -7.5, 3.5, -7, 3, -3);
            q.cubicTo(2.8, -1, 0, -0.8, 0, 1.6);
            p->drawPath(q);
            p->drawPoint(QPointF(0, 5.5));
            break;
        }
        case DecorationButtonType::OnAllDesktops:
            p->setBrush(isChecked() ? QBrush(trait) : QBrush(Qt::NoBrush));
            p->drawEllipse(QPointF(0, 0), 4, 4);
            break;
        case DecorationButtonType::Shade:
            p->drawLine(QPointF(-5, -4), QPointF(5, -4));
            p->drawPolyline(QPolygonF{QPointF(-3.5, 4), QPointF(0, 0.5), QPointF(3.5, 4)});
            break;
        default: // menu de l'application
            for (int i = -1; i < 2; ++i)
                p->drawLine(QPointF(-5, i * 4), QPointF(5, i * 4));
        }
        p->restore();
    }

private:
    QVariantAnimation *m_anim;
    qreal m_survol = 0;
};

class BismoFenetre : public Decoration
{
    Q_OBJECT
public:
    explicit BismoFenetre(QObject *parent = nullptr, const QVariantList &args = {})
        : Decoration(parent, args)
    {
    }

    bool init() override
    {
        auto *w = window();
        auto creer = [](DecorationButtonType t, Decoration *d, QObject *parent) -> DecorationButton * {
            return new BismoBouton(t, d, parent);
        };
        m_gauche = new DecorationButtonGroup(DecorationButtonGroup::Position::Left, this, creer);
        m_droite = new DecorationButtonGroup(DecorationButtonGroup::Position::Right, this, creer);

        connect(w, &DecoratedWindow::captionChanged, this, [this] {
            if (sansBarre() != m_sansBarre)
                disposer();
            update(titleBar());
        });
        connect(w, &DecoratedWindow::activeChanged, this, [this] {
            ombrer();
            contour();
            update();
        });
        connect(w, &DecoratedWindow::paletteChanged, this, [this] {
            contour();
            update();
        });
        connect(w, &DecoratedWindow::widthChanged, this, &BismoFenetre::disposer);
        connect(w, &DecoratedWindow::maximizedChanged, this, &BismoFenetre::disposer);
        connect(w, &DecoratedWindow::adjacentScreenEdgesChanged, this, &BismoFenetre::disposer);
        connect(m_droite, &DecorationButtonGroup::geometryChanged, this, [this] { update(titleBar()); });
        connect(settings().get(), &DecorationSettings::decorationButtonsLeftChanged, this, &BismoFenetre::disposer);
        connect(settings().get(), &DecorationSettings::decorationButtonsRightChanged, this, &BismoFenetre::disposer);
        connect(settings().get(), &DecorationSettings::fontChanged, this, [this] { update(titleBar()); });

        disposer();
        ombrer();
        return true;
    }

    void paint(QPainter *p, const QRectF &zone) override
    {
        if (sansBarre())
            return;
        auto *w = window();
        const auto etat = w->isActive() ? ColorGroup::Active : ColorGroup::Inactive;
        const QColor fond = w->color(etat, ColorRole::TitleBar);
        const QColor encre = w->color(etat, ColorRole::Foreground);
        const qreal r = coinHaut();

        p->save();
        p->setRenderHint(QPainter::Antialiasing);
        p->setPen(Qt::NoPen);
        p->setBrush(fond);
        // on déborde vers le bas pour que seuls les coins du haut soient ronds
        p->setClipRect(QRectF(0, 0, size().width(), Barre), Qt::IntersectClip);
        p->drawRoundedRect(QRectF(0, 0, size().width(), Barre + 2 * Coin), r, r);

        for (auto *g : {m_gauche, m_droite}) {
            const QRectF gr = g->geometry();
            if (gr.width() < 1)
                continue;
            const QRectF cap(gr.left(), (Barre - Capsule) / 2, gr.width() - (g == m_droite ? Bord : 0), Capsule);
            p->setBrush(voile(encre, 0.07));
            p->drawRoundedRect(cap, Capsule / 2, Capsule / 2);
        }

        QFont f = settings()->font();
        f.setStyleName(QString()); // sinon le style « Regular » l'emporte sur la graisse
        f.setWeight(QFont::Bold);
        f.setPointSizeF(f.pointSizeF() * 1.24);
        p->setFont(f);
        p->setPen(encre);
        const qreal x = m_gauche->geometry().width() > 1 ? m_gauche->geometry().right() + 12 : 20;
        const qreal droite = m_droite->geometry().width() > 1 ? m_droite->geometry().left() - 12 : size().width() - 20;
        const QRectF t(x, 0, std::max<qreal>(0, droite - x), Barre);
        const QString texte = QFontMetricsF(f).elidedText(titre(w->caption()), Qt::ElideRight, t.width());
        p->drawText(t, Qt::AlignVCenter | Qt::AlignLeft | Qt::TextSingleLine, texte);
        p->restore();

        m_gauche->paint(p, zone);
        m_droite->paint(p, zone);
    }

private:
    // « Documents — Dolphin » devient « Documents » : la barre dit déjà quelle appli est ouverte
    static QString titre(const QString &t)
    {
        const auto i = t.lastIndexOf(QStringLiteral(" — "));
        return i > 0 ? t.left(i) : t;
    }

    // Explorer dessine sa barre lui-même (theme/style/kstyle/bismoentete.cpp) et le dit par un caractère invisible dans son titre
    bool sansBarre() const
    {
        return window()->caption().contains(QChar(0x2060));
    }

    qreal coinHaut() const
    {
        return window()->isMaximized() || window()->adjacentScreenEdges() ? 0 : Coin;
    }

    void disposer()
    {
        const qreal r = coinHaut();
        m_sansBarre = sansBarre();
        const qreal barre = m_sansBarre ? 0 : Barre;
        setBorders(QMarginsF(0, barre, 0, 0));
        setResizeOnlyBorders(window()->isMaximized() ? QMarginsF() : QMarginsF(8, 8, 8, 8));
        setTitleBar(QRectF(0, 0, window()->width(), barre));
        setBorderRadius(BorderRadius(r));
        for (auto *g : {m_gauche, m_droite}) {
            for (auto *b : g->buttons())
                b->setGeometry(QRectF(QPointF(0, 0), QSizeF(Bouton, barre)));
            g->setSpacing(0);
        }
        // le dernier bouton va jusqu'au bord : en plein écran, on ferme en lançant la souris dans le coin
        const auto boutons = m_droite->buttons();
        for (auto it = boutons.crbegin(); it != boutons.crend(); ++it) {
            if ((*it)->isVisible()) {
                (*it)->setGeometry(QRectF(QPointF(0, 0), QSizeF(Bouton + Bord, barre)));
                break;
            }
        }
        m_gauche->setPos(QPointF(Bord, 0));
        m_droite->setPos(QPointF(window()->width() - m_droite->geometry().width(), 0));
        contour();
        update();
    }

    void contour()
    {
        if (window()->isMaximized()) {
            setBorderOutline(BorderOutline());
            return;
        }
        // la nuit, l'ombre ne se voit plus : un liseré clair prend le relais
        const auto etat = window()->isActive() ? ColorGroup::Active : ColorGroup::Inactive;
        const bool nuit = window()->color(etat, ColorRole::TitleBar).lightnessF() < 0.5;
        setBorderOutline(BorderOutline(1, nuit ? QColor(255, 255, 255, 34) : QColor(20, 8, 50, 26), BorderRadius(coinHaut())));
    }

    void ombrer()
    {
        static std::map<bool, std::weak_ptr<DecorationShadow>> partagees;
        const bool actif = window()->isActive();
        auto o = partagees[actif].lock();
        if (!o) {
            const int flou = 13, marge = 3 * flou + 2, bas = 16; // rayon par passe, déport vers le bas
            const int cote = 2 * int(Coin) + 6 * flou + 8;
            const QRect cadre(marge, marge, cote, cote);
            QImage a(cote + 2 * marge, cote + 2 * marge + bas, QImage::Format_Alpha8);
            a.fill(0);
            {
                QPainter p(&a);
                p.setRenderHint(QPainter::Antialiasing);
                p.setPen(Qt::NoPen);
                p.setBrush(Qt::black);
                p.drawRoundedRect(cadre.translated(0, bas), Coin, Coin);
            }
            flouter(a, flou);
            QImage img(a.size(), QImage::Format_ARGB32_Premultiplied);
            img.fill(Qt::transparent);
            {
                QPainter p(&img);
                p.fillRect(img.rect(), QColor(20, 8, 50, actif ? 86 : 48));
                p.setCompositionMode(QPainter::CompositionMode_DestinationIn);
                p.drawImage(0, 0, a.convertToFormat(QImage::Format_Alpha8).convertToFormat(QImage::Format_ARGB32_Premultiplied));
                p.setCompositionMode(QPainter::CompositionMode_DestinationOut);
                p.setRenderHint(QPainter::Antialiasing);
                p.setPen(Qt::NoPen);
                p.setBrush(Qt::black);
                p.drawRoundedRect(cadre, Coin, Coin);
            }
            o = std::make_shared<DecorationShadow>();
            o->setPadding(QMarginsF(marge, marge, marge, marge + bas));
            o->setInnerShadowRect(QRectF(QRectF(img.rect()).center() - QPointF(0.5, 0.5), QSizeF(1, 1)));
            o->setShadow(img);
            partagees[actif] = o;
        }
        setShadow(o);
    }

    bool m_sansBarre = false;
    DecorationButtonGroup *m_gauche = nullptr;
    DecorationButtonGroup *m_droite = nullptr;
};

K_PLUGIN_FACTORY_WITH_JSON(BismoFenetresFactory, "fenetres.json", registerPlugin<BismoFenetre>(); registerPlugin<BismoBouton>();)

#include "fenetres.moc"
