# Funções que conferem o que mudou na VM (cx-estado e cx-gravado escrevem na porta serial).
# shellcheck disable=SC2154
ler() { # prefixo, tecla
  local antes
  antes=$(grep -c "^$1:" "$S" || true)
  tecla "$2" 1
  for _ in $(seq 10); do [ "$(grep -c "^$1:" "$S" || true)" -gt "$antes" ] && break; sleep 0.5; done
  grep "^$1:" "$S" | tail -1 | tr -d '\r' || true # sem resposta vira FALHOU na conferência, não um fim mudo
}
confere() { # nome, texto, padrão, [nao]
  local achou=nao
  grep -qE -- "$3" <<<"$2" && achou=sim
  if { [ "${4:-}" = nao ] && [ $achou = nao ]; } || { [ -z "${4:-}" ] && [ $achou = sim ]; }; then
    echo "PASSOU $1"
  else
    echo "FALHOU $1 :: $2"; falhou=1
  fi
}
atalho() { confere "atalho: $1" "$(ler estado meta_l-ctrl-alt-e)" "$2" "${3:-}"; }
gravado() { confere "relogio: $1" "$(ler gravado meta_l-ctrl-alt-a)" "$2" "${3:-}"; }
toque() { usar clicar "$1" "$2"; }
