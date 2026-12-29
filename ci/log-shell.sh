#!/usr/bin/env bash
# Só nos discos de teste: erros de QML/JS de todas as instâncias da interface desde que o computador
# ligou. Como administrador, lê também o da tela de entrada. Uma linha LOG-SHELL e os erros achados.
shopt -s nullglob
arqs=(/run/user/*/quickshell/by-id/*/log.log)
l=$(cat "${arqs[@]}" /dev/null)
ruins=$(grep -E 'TypeError|ReferenceError|SyntaxError|RangeError|is not a function|is not defined|Cannot read property|Unable to assign|Cannot assign|is not a type|Failed to load' <<<"$l")
echo "LOG-SHELL: instancias=${#arqs[@]} linhas=$(grep -c . <<<"$l") erros=$(grep -c . <<<"$ruins")"
[ -z "$ruins" ] || sed 's/^.*\(WARN\|ERROR\)/\1/' <<<"$ruins" | sort | uniq -c | head -30
[ ${#arqs[@]} -gt 0 ] || find /run/user/*/quickshell 2>/dev/null | head -20
