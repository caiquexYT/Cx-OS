# Modificado para o Cx OS em 2026-12-24 (base: Caelestia shell v2.6.0, GPL-3.0-only).
qml_module(cxos-images
    URI CxOS.Images
    SOURCES
        imageanalyser.cpp
    LIBRARIES
        Qt::Gui
        Qt::Quick
        Qt::Concurrent
)
