#!/usr/bin/env bash
# Compila o carregador de traduções e os catálogos. Uso: compilar.sh DESTINO (raiz do pacote)
set -euo pipefail
aqui=$(dirname "$(realpath "$0")")
modulo="$1/usr/lib/qt6/qml/CxIdioma"
pasta=${CXOS_I18N:-/usr/share/cxos/i18n}
tmp=$(mktemp -d)
moc=$(pkg-config --variable=libexecdir Qt6Core 2>/dev/null)/moc
install -d "$modulo" "$1$pasta"
# shellcheck disable=SC2046
"$moc" $(pkg-config --cflags-only-I Qt6Qml) "$aqui/tradutor.cpp" -o "$tmp/tradutor.moc"
# shellcheck disable=SC2046
g++ -std=c++17 -O2 -fPIC -shared ${CXXFLAGS:-} ${LDFLAGS:-} -I"$tmp" -DCXOS_I18N="\"$pasta\"" "$aqui/tradutor.cpp" \
  -o "$modulo/libcxidiomaplugin.so" $(pkg-config --cflags --libs Qt6Qml)
install -m644 "$aqui/qmldir" "$modulo/"
for ts in "$aqui"/cx_*.ts; do
  /usr/lib/qt6/bin/lrelease -silent "$ts" -qm "$1$pasta/$(basename "${ts%.ts}").qm"
done
