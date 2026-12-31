/*
    SPDX-FileCopyrightText: 2026 Bismo
    SPDX-License-Identifier: GPL-2.0-or-later
*/
#pragma once
#include <QByteArray>
#include <QElapsedTimer>
#include <QObject>

struct ca_context;
namespace NotificationManager
{
class Notifications;
class Settings;
}

/**
 * Plasma ne joue un son que si l'app en demande un. Ici, on donne une voix aux autres
 * (discussions, courriels…), en laissant tranquilles celles qui ont déjà la leur.
 */
class SonsNotifs : public QObject
{
    Q_OBJECT
public:
    explicit SonsNotifs(QObject *parent = nullptr);
    ~SonsNotifs() override;

private:
    void arrivee(int premier, int dernier);
    void joue(const QByteArray &nom);
    bool silence(bool critique) const;

    NotificationManager::Notifications *const m_modele;
    NotificationManager::Settings *const m_reglages;
    ca_context *m_canberra = nullptr;
    QElapsedTimer m_dernier;
    QByteArray m_nom;
};
