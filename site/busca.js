// Filtra as linhas das tabelas de atalhos pelo que a pessoa digita; some com o título de quem ficar vazio.
const campo = document.getElementById("busca"), aviso = document.getElementById("achados");
const semAcento = t => t.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
campo.addEventListener("input", () => {
  const q = semAcento(campo.value.trim());
  let total = 0;
  for (const tabela of document.querySelectorAll("main table")) {
    let n = 0;
    for (const linha of tabela.tBodies[0].rows) {
      linha.hidden = !!q && !semAcento(linha.textContent).includes(q);
      n += !linha.hidden;
    }
    const caixa = tabela.closest(".rolagem");
    caixa.hidden = !n;
    let titulo = caixa.previousElementSibling;
    while (titulo && titulo.tagName !== "H2") titulo = titulo.previousElementSibling;
    if (titulo) titulo.hidden = !n;
    total += n;
  }
  aviso.textContent = q ? (total ? `${total} atalhos` : "Nenhum atalho encontrado.") : "";
});
