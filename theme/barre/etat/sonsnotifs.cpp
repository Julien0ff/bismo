/*
    SPDX-FileCopyrightText: 2026 Bismo
    SPDX-License-Identifier: GPL-2.0-or-later
*/
#include "sonsnotifs.h"

#include <QDateTime>
#include <QQmlParserStatus>
#include <QVariantMap>

#include <KConfigGroup>
#include <KSharedConfig>

#include <canberra.h>
#include <notificationmanager/notifications.h>
#include <notificationmanager/settings.h>

using namespace Qt::StringLiterals;
using namespace NotificationManager;

SonsNotifs::SonsNotifs(QObject *parent)
    : QObject(parent)
    , m_modele(new Notifications(this))
    , m_reglages(new Settings(this))
{
    m_modele->setShowExpired(false);
    m_modele->setShowDismissed(false);
    m_modele->setShowJobs(false);
    m_modele->setGroupMode(Notifications::GroupDisabled);
    // les notifications discrètes le restent
    m_modele->setUrgencies(Notifications::NormalUrgency | Notifications::CriticalUrgency);
    connect(m_modele, &QAbstractItemModel::rowsInserted, this, [this](const QModelIndex &, int a, int b) {
        arrivee(a, b);
    });
    // le modèle est prévu pour QML : on termine sa création à la main
    static_cast<QQmlParserStatus *>(m_modele)->classBegin();
    static_cast<QQmlParserStatus *>(m_modele)->componentComplete();
}

SonsNotifs::~SonsNotifs()
{
    if (m_canberra) {
        ca_context_destroy(m_canberra);
    }
}

bool SonsNotifs::silence(bool critique) const
{
    if (m_reglages->notificationSoundsInhibited()) {
        return true;
    }
    const QDateTime fin = m_reglages->notificationsInhibitedUntil();
    const bool calme = (fin.isValid() && fin > QDateTime::currentDateTimeUtc()) || m_reglages->notificationsInhibitedByApplication()
        || (m_reglages->inhibitNotificationsWhenScreensMirrored() && m_reglages->screensMirrored())
        || (m_reglages->inhibitNotificationsWhenFullscreen() && m_reglages->fullscreenFocused());
    return calme && !(critique && m_reglages->criticalPopupsInDoNotDisturbMode());
}

void SonsNotifs::arrivee(int premier, int dernier)
{
    for (int i = premier; i <= dernier; ++i) {
        const QModelIndex n = m_modele->index(i, 0);
        // les apps KDE jouent déjà leur son ; une notification qui réapparaît n'est pas nouvelle
        if (!n.data(Notifications::NotifyRcNameRole).toString().isEmpty() || n.data(Notifications::UserActionFeedbackRole).toBool()
            || n.data(Notifications::CreatedRole).toDateTime().secsTo(QDateTime::currentDateTimeUtc()) > 2) {
            continue;
        }
        const QVariantMap indices = n.data(Notifications::HintsRole).toMap();
        if (indices.contains(u"sound-name"_s) || indices.contains(u"sound-file"_s) || indices.value(u"suppress-sound"_s).toBool()) {
            continue;
        }
        if (m_reglages->popupBlacklistedApplications().contains(n.data(Notifications::DesktopEntryRole).toString())) {
            continue;
        }
        const bool critique = n.data(Notifications::UrgencyRole).toInt() == Notifications::CriticalUrgency;
        if (silence(critique)) {
            continue;
        }
        const QString genre = n.data(Notifications::CategoryRole).toString();
        QByteArray son = critique ? "message-attention" : "message-new-instant";
        if (genre.startsWith("call"_L1)) {
            son = "phone-incoming-call";
        } else if (genre.endsWith(".error"_L1)) {
            son = "dialog-error";
        } else if (genre.startsWith("email"_L1)) {
            son = "message-new-email";
        } else if (genre.startsWith("transfer.complete"_L1)) {
            son = "completion-success";
        } else if (genre == "device.added"_L1) {
            son = "device-added";
        } else if (genre == "device.removed"_L1) {
            son = "device-removed";
        }
        joue(son);
    }
}

void SonsNotifs::joue(const QByteArray &nom)
{
    // une rafale ne fait qu'un son, mais un appel ou une urgence passe quand même
    if (m_dernier.isValid() && m_dernier.elapsed() < (nom == m_nom ? 2500 : 300)) {
        return;
    }
    KSharedConfigPtr c = KSharedConfig::openConfig(u"kdeglobals"_s);
    c->reparseConfiguration();
    const KConfigGroup g(c, u"Sounds"_s);
    if (!g.readEntry("Enable", true)) {
        return;
    }
    if (!m_canberra) {
        if (ca_context_create(&m_canberra) != CA_SUCCESS) {
            m_canberra = nullptr;
            return;
        }
        ca_context_change_props(m_canberra, CA_PROP_APPLICATION_NAME, "Bismo", CA_PROP_APPLICATION_ID, "org.bismo.etat", nullptr);
    }
    m_dernier.start();
    m_nom = nom;
    const QByteArray theme = g.readEntry("Theme", u"bismo"_s).toUtf8();
    ca_context_play(m_canberra, 0, CA_PROP_EVENT_ID, nom.constData(), CA_PROP_CANBERRA_XDG_THEME_NAME, theme.constData(), CA_PROP_MEDIA_ROLE, "event", nullptr);
}
