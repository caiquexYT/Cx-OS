// Modificado para o Cx OS em 2026-12-24 (base: Caelestia shell v2.6.0, GPL-3.0-only).
#include "changebatcher.hpp"

namespace cxos::shell::settings {

ChangeBatcher::ChangeBatcher(QObject* parent)
    : QObject(parent)
    , m_dirty(false) {}

void ChangeBatcher::dirty() {
    if (m_dirty)
        return;

    m_dirty = true;
    QMetaObject::invokeMethod(this, &ChangeBatcher::flush, Qt::QueuedConnection);
}

void ChangeBatcher::flush() {
    if (!m_dirty)
        return;

    m_dirty = false;
    emit dirtied();
}

} // namespace cxos::shell::settings
