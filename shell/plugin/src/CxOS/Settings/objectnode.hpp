// Modificado para o Cx OS em 2026-12-24 (base: Caelestia shell v2.6.0, GPL-3.0-only).
#pragma once

#include <qjsonobject.h>
#include <qobject.h>
#include <qset.h>

#include "node.hpp"

namespace cxos::shell::settings {

class ObjectNode : public Node {
    Q_OBJECT

public:
    explicit ObjectNode(ObjectNode* fallback, QObject* parent = nullptr, bool globalOnly = false);

    Q_INVOKABLE void resetOption(const QString& key);
    [[nodiscard]] Q_INVOKABLE cxos::shell::settings::Descriptor descriptorFor(const QString& key) const;

    [[nodiscard]] QJsonValue toJson(bool sparse = true) const override;
    bool syncJson(const QJsonValue& json, QList<Diagnostic>& diagnostics) override;

private:
    void quarantineKey(const QString& key, const QJsonValue& value);

    QSet<QString> loadFromJson(const QJsonObject& json, QList<Diagnostic>& diagnostics);
    void resetUnvisited(const QSet<QString>& visited);
};

} // namespace cxos::shell::settings
