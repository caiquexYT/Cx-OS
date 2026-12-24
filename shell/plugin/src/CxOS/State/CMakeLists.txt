# Modificado para o Cx OS em 2026-12-24 (base: Caelestia shell v2.6.0, GPL-3.0-only).
qml_module(cxos-state
    URI CxOS.State
    INCLUDE_PREFIX state
    SOURCES
        common.cpp
        rootnodes.cpp
    DEPENDENCIES
        CxOS.Settings
)
target_link_libraries(cxos-state PUBLIC cxos-settings)
