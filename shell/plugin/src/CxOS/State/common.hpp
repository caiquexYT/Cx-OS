// Modificado para o Cx OS em 2026-12-24 (base: Caelestia shell v2.6.0, GPL-3.0-only).
#pragma once

#include <qloggingcategory.h>
#include <qstring.h>

#include "settings/macros.hpp"

#define STATE_NODE_NO_CTOR SETTINGS_NODE_NO_CTOR
#define STATE_GLOBAL_PROPERTY SETTINGS_GLOBAL_PROPERTY

namespace cxos::shell::state {

Q_DECLARE_LOGGING_CATEGORY(lcState)

QString stateDir();
QString monitorStateDir();

QString runtimeDir();
QString monitorRuntimeDir();

} // namespace cxos::shell::state
