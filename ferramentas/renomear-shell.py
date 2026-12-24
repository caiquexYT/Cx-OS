#!/usr/bin/env python3
"""Troca o nome antigo pelo do Cx OS em shell/ (rodar na raiz do repositório).

Fica no repositório para repetir a troca ao trazer uma versão nova do projeto original.
Não mexe em licenças, em binários nem nos endereços do projeto original (crédito).
"""
import re, subprocess, sys

RAIZ = "shell"
REGRAS = [  # a ordem importa
    ("caelestia-dots", "\0dots\0"),        # endereço do projeto original
    ("caelestia::", "cxos::"),             # namespaces C++
    ('text: "Caelestia"', 'text: "Cx OS"'),  # tela Sobre
    ("CAELESTIA", "CXOS"),                 # variáveis de ambiente
    ("Caelestia", "CxOS"),                 # módulos QML e pastas
    ("caelestia", "cxos"),                 # configuração, atalhos, camadas, comandos
    ("\0dots\0", "caelestia-dots"),
]
PULAR = re.compile(r"(^|/)(LICENSE[^/]*|README\.upstream\.md|MODIFICACOES\.md)$")


def trocar(texto):
    for antes, depois in REGRAS:
        texto = texto.replace(antes, depois)
    return texto


def arquivos():
    return subprocess.check_output(["git", "ls-files", "-z", RAIZ], text=True).split("\0")[:-1]


def main():
    mudados = 0
    for caminho in arquivos():
        if PULAR.search(caminho):
            continue
        with open(caminho, "rb") as f:
            bruto = f.read()
        if b"\0" in bruto:  # binário
            continue
        texto = bruto.decode("utf-8")
        novo = trocar(texto)
        if novo != texto:
            with open(caminho, "w", encoding="utf-8", newline="") as f:
                f.write(novo)
            mudados += 1
    movidos = 0
    for caminho in arquivos():
        novo = trocar(caminho)
        if novo != caminho:
            subprocess.run(["mkdir", "-p", novo.rsplit("/", 1)[0]], check=True)
            subprocess.run(["git", "mv", caminho, novo], check=True)
            movidos += 1
    print(f"conteúdo mudado: {mudados}  arquivos movidos: {movidos}")


if __name__ == "__main__":
    assert trocar("caelestia::a Caelestia.Config caelestia-dots/shell CAELESTIA_X caelestia:launcher") == \
        "cxos::a CxOS.Config caelestia-dots/shell CXOS_X cxos:launcher"
    if sys.argv[1:] != ["--teste"]:
        main()
