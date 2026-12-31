// Premier démarrage de Bismo : affiche les questions (qml/) et lance les commandes du système.
#include <QDir>
#include <QGuiApplication>
#include <QProcess>
#include <QQmlApplicationEngine>
#include <QQmlContext>

class Moteur : public QObject
{
    Q_OBJECT
public:
    // lance une commande sans attendre ; « entree » lui est donnée sur son entrée standard, jamais dans ses arguments
    Q_INVOKABLE void lancer(const QString &nom, const QStringList &commande, const QString &entree = {})
    {
        auto *p = new QProcess(this);
        p->setProcessChannelMode(QProcess::SeparateChannels);
        connect(p, &QProcess::readyReadStandardOutput, this, [=, this] {
            while (p->canReadLine())
                Q_EMIT ligne(nom, QString::fromUtf8(p->readLine()).chopped(1));
        });
        connect(p, &QProcess::finished, this, [=, this](int code, QProcess::ExitStatus etat) {
            const QString reste = QString::fromUtf8(p->readAllStandardOutput());
            if (!reste.isEmpty())
                Q_EMIT ligne(nom, reste);
            const QString erreur = QString::fromUtf8(p->readAllStandardError()).trimmed();
            if (!erreur.isEmpty())
                qWarning().noquote() << nom << ":" << erreur;
            Q_EMIT fini(nom, etat == QProcess::NormalExit ? code : -1, erreur);
            p->deleteLater();
        });
        connect(p, &QProcess::errorOccurred, this, [=, this](QProcess::ProcessError e) {
            if (e == QProcess::FailedToStart) {
                Q_EMIT fini(nom, -1, p->errorString());
                p->deleteLater();
            }
        });
        p->start(commande.first(), commande.mid(1));
        if (!entree.isEmpty())
            p->write(entree.toUtf8());
        p->closeWriteChannel();
    }
    Q_INVOKABLE QStringList fichiers(const QString &dossier) const { return QDir(dossier).entryList(QDir::Files | QDir::Readable, QDir::Name); }

Q_SIGNALS:
    void ligne(const QString &nom, const QString &texte);
    void fini(const QString &nom, int code, const QString &erreur);
};

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("bismo-accueil"));
    app.setDesktopFileName(QStringLiteral("bismo-accueil"));
    const QStringList a = app.arguments();
    if (const int n = a.indexOf(QStringLiteral("--nom")); n > 0) { // une autre fenêtre faite avec les mêmes pièces
        app.setApplicationName(a.value(n + 1));
        app.setDesktopFileName(a.value(n + 1));
    }
    Moteur moteur;
    QQmlApplicationEngine e;
    e.rootContext()->setContextProperty(QStringLiteral("moteur"), &moteur);
    // --demo : ne modifie jamais rien, pour travailler sur le dessin
    e.rootContext()->setContextProperty(QStringLiteral("demo"), a.contains(QStringLiteral("--demo")));
    const int i = a.indexOf(QStringLiteral("--qml"));
    const QString dossier = i > 0 ? a.value(i + 1) : QStringLiteral("/usr/share/bismo/accueil");
    QObject::connect(&e, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    e.load(QUrl::fromLocalFile(dossier + QStringLiteral("/Accueil.qml")));
    return app.exec();
}
#include "main.moc"
