#!/usr/bin/env python3
"""Monta o site (GitHub Pages) em SAÍDA: as páginas de site/paginas, as listas vindas dos documentos do projeto
(uma fonte só) e as imagens de docs/pagina. Para com erro se um link, uma âncora, um texto alternativo, o
contraste ou o tamanho de uma página falhar. Uso: python3 site/gerar.py SAÍDA"""
import html
import os
import re
import shutil
import sys
import unicodedata
from pathlib import Path

SITE = Path(__file__).resolve().parent
RAIZ = SITE.parent
REPO = "https://github.com/caiquexYT/Cx-OS"

PAGINAS = [  # arquivo, nome no menu, descrição para buscadores
    ("index", "Início", "Linux em português com os atalhos do Windows, sem precisar de terminal. Código aberto, baseado em Arch Linux."),
    ("instalacao", "Instalação", "Requisitos e passo a passo para testar e instalar o Cx OS, sem terminal."),
    ("windows", "Vindo do Windows", "As tarefas mais comuns do Windows e como fazer no Cx OS, e o que não tem substituto."),
    ("atalhos", "Atalhos", "Os atalhos de teclado do Cx OS, os mesmos do Windows 11, com pesquisa."),
    ("compatibilidade", "Compatibilidade", "Programas testados, documentos do Office, jogos e o que não roda no Cx OS."),
    ("hardware", "Hardware", "Em que computadores o Cx OS roda: níveis de suporte e máquinas testadas."),
    ("privacidade", "Privacidade e licença", "O que o Cx OS acessa na internet, o que fica no computador e a licença GPL-3.0."),
    ("ajuda", "Ajuda", "Como avisar um problema, testar no computador e perguntar sobre o Cx OS."),
]
# Documentos que já são uma página do site; os outros links vão para o arquivo no GitHub.
NO_SITE = {"docs/ATALHOS.md": "atalhos.html", "docs/VEIO-DO-WINDOWS.md": "windows.html",
           "docs/COMPATIBILIDADE.md": "compatibilidade.html", "docs/JOGOS.md": "compatibilidade.html#jogos",
           "HARDWARE.md": "hardware.html", "PRIVACY.md": "privacidade.html",
           "docs/TESTAR-NO-PC.md": "instalacao.html", "docs/SUPORTE.md": "ajuda.html"}


def ancora(texto):
    texto = unicodedata.normalize("NFKD", texto).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", "-", texto).strip("-")


def destino(url, base):
    if re.match(r"(https?:|mailto:|#)", url):
        return url
    arquivo, cerquilha, trecho = url.partition("#")
    caminho = os.path.normpath(os.path.join(os.path.dirname(base), arquivo))
    return NO_SITE.get(caminho, f"{REPO}/blob/main/{caminho}") + cerquilha + trecho


def em_linha(texto, base):
    texto = html.escape(texto, quote=False)
    texto = re.sub(r"`([^`]+)`", r"<code>\1</code>", texto)
    texto = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", texto)
    texto = re.sub(r"(?<![\w*])\*(?![\s*])([^*]+?)\*(?!\*)", r"<em>\1</em>", texto)
    def link(m):
        url, rotulo = destino(m[2], base), m[1]
        nomes = {f"{a}.html": n for a, n, _ in PAGINAS}
        if rotulo.endswith(".md"):  # para quem lê o site, o nome da página no lugar do nome do arquivo
            rotulo = nomes.get(url.partition("#")[0], rotulo)
        return f'<a href="{url}">{rotulo}</a>'
    return re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)", link, texto)


def markdown(texto, base):
    """O pedaço de Markdown que os documentos do projeto usam: títulos, tabelas, listas, blocos e parágrafos."""
    linhas, saida, i = texto.splitlines(), [], 0
    item = re.compile(r"(- |\d+\. )")
    while i < len(linhas):
        linha = linhas[i]
        if not linha.strip():
            i += 1
        elif m := re.match(r"(#{1,4}) (.*)", linha):
            if len(m[1]) > 1:  # o título do documento é o h1 da página
                saida.append(f'<h{len(m[1])} id="{ancora(m[2])}">{em_linha(m[2], base)}</h{len(m[1])}>')
            i += 1
        elif linha.startswith("```"):
            fim = next(j for j in range(i + 1, len(linhas)) if linhas[j].startswith("```"))
            saida.append(f"<pre>{html.escape(chr(10).join(linhas[i + 1:fim]))}</pre>")
            i = fim + 1
        elif linha.startswith("|"):
            fim = i
            while fim < len(linhas) and linhas[fim].startswith("|"):
                fim += 1
            cab, _, *corpo = [[em_linha(c.strip(), base) for c in x.strip().strip("|").split("|")] for x in linhas[i:fim]]
            trs = "".join("<tr>" + "".join(f"<td>{c}</td>" for c in x) + "</tr>" for x in corpo)
            ths = "".join(f'<th scope="col">{c}</th>' for c in cab)
            saida.append(f'<div class="rolagem" tabindex="0"><table><thead><tr>{ths}</tr></thead><tbody>{trs}</tbody></table></div>')
            i = fim
        elif item.match(linha):
            tag = "ul" if linha.startswith("- ") else "ol"
            itens = []
            while i < len(linhas) and (item.match(linhas[i]) or (itens and linhas[i].startswith(" "))):
                if item.match(linhas[i]):
                    itens.append(item.sub("", linhas[i], count=1))
                else:
                    itens[-1] += " " + linhas[i].strip()
                i += 1
            saida.append(f"<{tag}>" + "".join(f"<li>{em_linha(x, base)}</li>" for x in itens) + f"</{tag}>")
        else:
            paragrafo = [linha]
            i += 1
            while i < len(linhas) and linhas[i].strip() and not re.match(r"(#{1,4} |\||```|- |\d+\. )", linhas[i]):
                paragrafo.append(linhas[i])
                i += 1
            saida.append(f"<p>{em_linha(' '.join(paragrafo), base)}</p>")
    return "\n".join(saida)


def documento(caminho, secoes=None):
    """Um documento do projeto em HTML; com secoes, só as partes "## Título" pedidas, na ordem."""
    texto = (RAIZ / caminho).read_text(encoding="utf-8")
    if secoes:
        partes = {p.split("\n", 1)[0]: "## " + p for p in re.split(r"^## ", texto, flags=re.M)[1:]}
        texto = "\n".join(partes[s] for s in secoes)
    return markdown(texto, caminho)


def pagina(arquivo, nome, descricao):
    corpo = (SITE / "paginas" / f"{arquivo}.html").read_text(encoding="utf-8")
    # <!--doc caminho--> ou <!--doc caminho: Título | Outro--> traz o documento.
    corpo = re.sub(r"<!--doc ([^:]+?)(?:: (.+?))?-->",
                   lambda m: documento(m[1].strip(), m[2] and [s.strip() for s in m[2].split("|")]), corpo)
    atual = ' aria-current="page"'
    menu = "".join(f'<a href="{a}.html"{atual if a == arquivo else ""}>{n}</a>' for a, n, _ in PAGINAS)
    titulo = "Cx OS" if arquivo == "index" else f"{nome} · Cx OS"
    return f"""<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{titulo}</title>
<meta name="description" content="{descricao}">
<meta property="og:title" content="{titulo}">
<meta property="og:description" content="{descricao}">
<meta property="og:image" content="img/v-area.webp">
<link rel="icon" href="img/logo-escuro.svg" type="image/svg+xml">
<link rel="stylesheet" href="estilo.css">
</head>
<body>
<a class="pular" href="#conteudo">Pular para o conteúdo</a>
<header><div class="caixa">
  <a class="marca" href="index.html"><img src="img/logo-escuro.svg" alt="Cx OS, início" width="87" height="30"></a>
  <nav aria-label="Páginas">{menu}</nav>
</div></header>
<main id="conteudo">
{corpo}
</main>
<footer><div class="caixa">
  <p>Cx OS é construído sobre o <a href="https://archlinux.org">Arch Linux</a>, com o <a href="https://hyprland.org">Hyprland</a> (BSD-3-Clause) nas janelas. A interface partiu do <a href="https://github.com/caelestia-dots/shell">Caelestia shell</a> (GPL-3.0) e roda no <a href="https://quickshell.org">Quickshell</a>. O instalador é o <a href="https://calamares.io">Calamares</a>.</p>
  <p>Código sob <a href="{REPO}/blob/main/LICENSE">GPL-3.0-only</a>. Letras Open Sans e Source Serif 4 sob a <a href="fontes/LICENCA-open-sans.txt">licença OFL</a>. <a href="{REPO}">Código no GitHub</a></p>
  <p>Windows e Microsoft Office são marcas da Microsoft. Arch Linux é marca do projeto Arch Linux. O Cx OS é um projeto independente, sem vínculo com eles.</p>
</div></footer>
</body>
</html>
"""


def contraste(a, b):
    def luz(cor):
        c = [int(cor[i:i + 2], 16) / 255 for i in (1, 3, 5)]
        r, g, b_ = [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
        return 0.2126 * r + 0.7152 * g + 0.0722 * b_
    x, y = sorted((luz(a), luz(b)), reverse=True)
    return (x + 0.05) / (y + 0.05)


def checar(saida):
    erros = []
    css = (saida / "estilo.css").read_text()
    cores = dict(re.findall(r"--([\w-]+):\s*(#[0-9a-f]{6})", css))
    for texto in ("texto", "secundario", "apagado", "feito"):
        for fundo in ("fundo", "cartao", "rodape"):
            r = contraste(cores[texto], cores[fundo])
            if r < 4.5:
                erros.append(f"contraste {texto}/{fundo}: {r:.2f} (mínimo 4,5)")
    ids = {p.name: set(re.findall(r'\bid="([^"]+)"', p.read_text())) for p in saida.glob("*.html")}
    for p in saida.glob("*.html"):
        t = p.read_text()
        for tag in re.findall(r"<img\b[^>]*>", t):
            if not re.search(r'\balt="[^"]+"', tag):
                erros.append(f"{p.name}: imagem sem texto alternativo: {tag[:60]}")
        peso = len(t.encode()) + len(css.encode())
        for ref in re.findall(r'\b(?:href|src|poster)="([^"]+)"', t):
            if re.match(r"(https?:|mailto:)", ref):
                continue
            arquivo, _, trecho = ref.partition("#")
            arquivo = arquivo or p.name
            if not (saida / arquivo).is_file():
                erros.append(f"{p.name}: link quebrado {ref}")
            elif trecho and trecho not in ids.get(arquivo, set()):
                erros.append(f"{p.name}: âncora que não existe {ref}")
        for ref in set(re.findall(r'\b(?:src|poster)="([^"]+)"', t)):
            if not ref.endswith(".mp4") and (saida / ref).is_file():  # o vídeo só baixa se a pessoa tocar
                peso += (saida / ref).stat().st_size
        peso += sum(f.stat().st_size for f in (saida / "fontes").glob("*.woff2"))
        print(f"{p.name}: {peso // 1024} KB")
        if peso > 600 * 1024:
            erros.append(f"{p.name}: {peso // 1024} KB (limite 600 KB)")
    return erros


def main():
    saida = Path(sys.argv[1])
    shutil.rmtree(saida, ignore_errors=True)
    saida.mkdir(parents=True)
    shutil.copytree(RAIZ / "docs" / "pagina", saida / "img")
    shutil.copytree(SITE / "fontes", saida / "fontes")
    shutil.copy(SITE / "estilo.css", saida)
    shutil.copy(SITE / "busca.js", saida)
    for arquivo, nome, descricao in PAGINAS:
        (saida / f"{arquivo}.html").write_text(pagina(arquivo, nome, descricao), encoding="utf-8")
    erros = checar(saida)
    for e in erros:
        print("ERRO:", e, file=sys.stderr)
    sys.exit(1 if erros else 0)


main()
