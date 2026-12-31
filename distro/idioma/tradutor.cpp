// Carrega as traduções da interface (cx_*.qm) para o motor QML: o Quickshell ainda não faz isso sozinho
// (quickshell-mirror/quickshell#1081). Basta "import CxIdioma". O português é o original, no código.
#include <QCoreApplication>
#include <QLocale>
#include <QQmlEngine>
#include <QQmlExtensionPlugin>
#include <qqml.h>
#include <QTranslator>

class CxIdiomaPlugin : public QQmlExtensionPlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlExtensionInterface_iid)

public:
    void registerTypes(const char *uri) override { qmlRegisterModule(uri, 1, 0); }

    void initializeEngine(QQmlEngine *engine, const char *) override
    {
        const QLocale sistema = QLocale::system();
        if (sistema.language() == QLocale::Portuguese || sistema.language() == QLocale::C)
            return;
        auto *tradutor = new QTranslator(engine);
        const QString pasta = QStringLiteral(CXOS_I18N);
        // Idioma ainda sem catálogo: inglês, que mais gente lê.
        if (tradutor->load(sistema, QStringLiteral("cx"), QStringLiteral("_"), pasta)
            || tradutor->load(QStringLiteral("cx_en"), pasta))
            QCoreApplication::installTranslator(tradutor);
    }
};

#include "tradutor.moc"
