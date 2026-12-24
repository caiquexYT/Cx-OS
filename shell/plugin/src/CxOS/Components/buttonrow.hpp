// Modificado para o Cx OS em 2026-12-24 (base: Caelestia shell v2.6.0, GPL-3.0-only).
#pragma once

#include <qquickitem.h>

namespace cxos::shell::components {

class ButtonRow : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(qreal spacing READ spacing WRITE setSpacing NOTIFY spacingChanged)

public:
    explicit ButtonRow(QQuickItem* parent = nullptr);

    [[nodiscard]] qreal spacing() const;
    void setSpacing(qreal spacing);

signals:
    void spacingChanged();

protected:
    void itemChange(QQuickItem::ItemChange change, const QQuickItem::ItemChangeData& data) override;
    void updatePolish() override;

private slots:
    void invalidate();

private:
    void relayout();
    static qreal getMorphExpansion(const QQuickItem* item);

    bool m_dirty;
    qreal m_spacing;
};

} // namespace cxos::shell::components
