-- Cx OS: janelas como no Windows (flutuantes, com barra de título) e os atalhos conhecidos.
-- Escolhas feitas nos Ajustes (arquivo gerado pela interface; não existe no primeiro uso).
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/cxos-usuario.lua")
local atalhos = cx_atalhos or {}
local entrada = cx_entrada or {}
local function ou(valor, padrao)
  if valor == nil then return padrao end
  return valor
end
-- Layout escolhido na instalação (o instalador grava o arquivo do X11); ABNT2 se não houver.
local function teclado_do_sistema()
  local f = io.open("/etc/X11/xorg.conf.d/00-keyboard.conf")
  if not f then return "br" end
  local texto = f:read("*a")
  f:close()
  return texto:match('Option%s+"XkbLayout"%s+"([^"]+)"') or "br"
end
-- As cores dos cartões da interface (design/tokens.json), para parecer uma peça só.
-- A interface manda as cores já com o que o tema.json da pessoa trocar (cx_cores).
local cores = cx_cores or (cx_claro == true -- preto por padrão
    and { barra = "rgb(ffffff)", texto = "rgb(1a1a1a)", botao = "rgb(e9e9e9)", borda = "rgb(e0e0e0)" }
  or { barra = "rgb(2b2b2b)", texto = "rgb(ffffff)", botao = "rgb(333333)", borda = "rgb(3b3b3b)" })
local barra_titulo = cx_titulo or 36
local fonte = cx_fonte or "Open Sans"
-- Borda das janelas: da cor do tema ou da cor de destaque.
local borda = cx_borda_cor and ("rgb(" .. cx_borda_cor .. ")") or cores.borda
-- "normal", "reduzido" (só esmaecer) ou "nenhum".
local movimento = cx_movimento or "normal"

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
for nome, tela in pairs(cx_telas or {}) do
  hl.monitor({ output = nome, mode = tela.modo or "preferred", position = "auto", scale = tela.escala or 1, transform = tela.giro or 0 })
end

-- "us:intl" é layout e variante juntos.
local teclado = {}
for parte in ((cx_teclado or teclado_do_sistema()) .. ""):gmatch("[^:]+") do
  table.insert(teclado, parte)
end

hl.config({
  general = {
    gaps_in = 0, gaps_out = 0, border_size = cx_borda or 1, resize_on_border = true, extend_border_grab_area = 8,
    col = { active_border = borda, inactive_border = cores.borda },
  },
  decoration = { active_opacity = cx_opacidade or 1, inactive_opacity = cx_opacidade or 1, rounding = ({ quadrado = 3, arredondado = 18 })[cx_cantos] or 12, blur = { enabled = cx_opaco == false, size = 8, passes = 2 }, shadow = { enabled = cx_sombras == true, range = 18, render_power = 3, color = "rgba(10182e44)" } },
  animations = { enabled = movimento ~= "nenhum" },
  misc = { disable_hyprland_logo = true, force_default_wallpaper = 0 },
  -- follow_mouse = 2: o teclado só muda de janela com um clique.
  input = {
    kb_layout = teclado[1], kb_variant = teclado[2] or "", follow_mouse = 2, float_switch_override_focus = 0,
    repeat_rate = ou(entrada.repetirTaxa, 25), repeat_delay = ou(entrada.repetirAtraso, 600), numlock_by_default = ou(entrada.numlock, false),
    sensitivity = ou(entrada.sensibilidade, 0), accel_profile = entrada.precisao == false and "flat" or "adaptive",
    left_handed = ou(entrada.canhoto, false), natural_scroll = ou(entrada.rolagemNatural, false), scroll_factor = ou(entrada.velocidadeRolagem, 1),
    touchpad = {
      natural_scroll = ou(entrada.toqueNatural, true), tap_to_click = ou(entrada.tocar, true), disable_while_typing = ou(entrada.semDigitar, true),
    },
  },
})
-- Apps feitos em Electron (chats, editores) desenham direto no Wayland: sem piscar nem borrar na escala.
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QS_ICON_THEME", cx_icones or "Papirus")
if cx_cursor and cx_cursor ~= 24 then
  hl.env("XCURSOR_SIZE", tostring(cx_cursor))
end
-- Lupa: Super com + e - aumentam e diminuem a tela (Super e Esc voltam ao normal).
local zoom = 1
local function lupa(passo)
  zoom = passo and math.max(1, math.min(4, zoom + passo)) or 1
  hl.config({ cursor = { zoom_factor = zoom } })
end
hl.bind("SUPER + equal", function() lupa(0.5) end)
hl.bind("SUPER + minus", function() lupa(-0.5) end)
hl.bind("SUPER + Escape", function() lupa(nil) end)
-- Movimento (design/tokens.json; speed 1 = 100 ms): desacelera no fim, sem quique.
hl.curve("cx", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })
hl.curve("cxSaida", { type = "bezier", points = { { 0.3, 0 }, { 1, 1 } } })
hl.animation({ leaf = "global", enabled = true, speed = 2, bezier = "cx" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.5, bezier = "cxSaida" })
if movimento == "normal" then
  hl.animation({ leaf = "windowsIn", enabled = true, speed = 2, bezier = "cx", style = "popin 97%" })
  hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "cxSaida", style = "popin 97%" })
  hl.animation({ leaf = "layersIn", enabled = true, speed = 1.8, bezier = "cx", style = "popin 97%" })
  hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "cxSaida", style = "popin 97%" })
  hl.animation({ leaf = "workspaces", enabled = true, speed = 2.4, bezier = "cx", style = "slide" })
else
  -- Sem deslocar nem escalar: os esmaecimentos curtos continuam.
  hl.animation({ leaf = "windows", enabled = false })
  hl.animation({ leaf = "layers", enabled = true, speed = 1.2, bezier = "cx", style = "fade" })
  hl.animation({ leaf = "workspaces", enabled = true, speed = 1.2, bezier = "cx", style = "fade" })
end

hl.layer_rule({ name = "cx-desfoque", match = { namespace = "^cxos-(barra|menu)$" }, blur = true, ignore_alpha = 0.5 })

-- Sem center: o Hyprland já abre no centro quem não pede lugar, e a regra também centralizava os menus
-- e as dicas dos programas X11 (Wine), longe do ponteiro.
hl.window_rule({ name = "cx-flutuar", match = { class = ".*" }, float = true })
-- A janela que guarda o ícone de bandeja de um programa do Windows (cxos-bandeja-x11) nunca aparece.
hl.window_rule({ name = "cx-bandeja", match = { class = "^cxos-bandeja$" }, opacity = "0.0 override", no_focus = true, no_blur = true, no_shadow = true, no_anim = true })
hl.window_rule({ name = "cx-boas-vindas", match = { title = "^Boas-vindas$" }, maximize = true })
-- O instalador abre maximizado: em 900x600 a página de resumo escondia o botão Instalar.
hl.window_rule({ name = "cx-instalador", match = { class = ".*calamares.*", title = ".*Cx OS.*" }, maximize = true })

-- Cada app volta ao lugar e ao tamanho em que foi fechado (a janela principal; diálogos continuam no centro).
local guardados = os.getenv("HOME") .. "/.local/state/cxos/janelas"
local lugares = {}
local anteriores = io.open(guardados)
if anteriores then
  for linha in anteriores:lines() do
    local x, y, w, h, classe = linha:match("^(-?%d+) (-?%d+) (%d+) (%d+) (.+)$")
    if classe then lugares[classe] = { x = tonumber(x), y = tonumber(y), w = tonumber(w), h = tonumber(h) } end
  end
  anteriores:close()
end
-- Flutuante, fora de tela cheia e a única do seu programa.
local function principal(janela)
  if not janela.floating or janela.fullscreen ~= 0 or janela.class == "" or janela.title == "Autorização" then return false end
  for _, outra in ipairs(hl.get_windows()) do
    if outra.address ~= janela.address and outra.class == janela.class then return false end
  end
  return true
end
hl.on("window.close", function(j)
  if not principal(j) then return end
  lugares[j.class] = { x = j.at.x, y = j.at.y, w = j.size.x, h = j.size.y }
  local f = io.open(guardados, "w")
  if not f then return end
  for classe, l in pairs(lugares) do f:write(("%d %d %d %d %s\n"):format(l.x, l.y, l.w, l.h, classe)) end
  f:close()
end)
hl.on("window.open", function(j)
  local l, m = lugares[j.class], j.monitor
  if not l or not m or not principal(j) then return end
  -- Guardado num monitor que não está mais ali: fica no centro.
  local x, y = l.x + l.w / 2 - m.x, l.y + l.h / 2 - m.y
  if x < 0 or y < 0 or x > m.mode.width or y > m.mode.height then return end -- mode: tamanho lógico (escala e giro)
  local alvo = "address:" .. j.address
  hl.dispatch(hl.dsp.window.resize({ x = l.w, y = l.h, window = alvo }))
  hl.dispatch(hl.dsp.window.move({ x = l.x, y = l.y, window = alvo }))
end)

local maximizar = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']]
local minimizar = [[hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:minimized", follow = false })']]

-- Barra de título (plugin hyprbars, compilado junto com o Hyprland).
hl.plugin.load("/usr/lib/cxos/hyprbars.so")
if hl.plugin.hyprbars ~= nil then
  hl.config({ plugin = { hyprbars = {
    bar_height = barra_titulo,
    bar_color = cores.barra,
    col = { text = cores.texto },
    bar_text_font = fonte,
    bar_text_size = 11,
    bar_text_align = cx_titulo_centro and "center" or "left",
    bar_buttons_alignment = cx_botoes or "right",
    bar_padding = 10,
    bar_button_padding = 8,
    bar_precedence_over_border = true,
    on_double_click = maximizar,
    on_drag_end = "hyprctl eval 'cx_soltar()'", -- patch do Cx OS (distro/patches)
  } } })
  -- O primeiro botão fica na ponta (direita, como no Windows, ou esquerda).
  for _, b in ipairs({
    { "×", "hyprctl dispatch 'hl.dsp.window.close()'", "rgb(cf2e2e)" }, -- o fechar fica vermelho só com o ponteiro em cima
    { "□", maximizar },
    { "–", minimizar },
  }) do
    hl.plugin.hyprbars.add_button({ bg_color = cores.botao, fg_color = cores.texto, size = 20, icon = b[1], action = b[2], hover_color = b[3] })
  end
end

-- Encaixar: metade (ou quarto, com linha 0 ou 1) da tela, sem cobrir a barra de tarefas.
local function encaixar(coluna, linha, m)
  m = m or hl.get_active_monitor()
  local r = m.reserved
  local largura = math.floor(m.mode.width / 2)
  local altura = m.mode.height - r.top - r.bottom
  if linha then altura = math.floor(altura / 2) end
  hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset" }))
  hl.dispatch(hl.dsp.window.resize({ x = largura, y = altura - barra_titulo, relative = false }))
  hl.dispatch(hl.dsp.window.move({ x = m.x + coluna * largura, y = m.y + r.top + (linha or 0) * altura + barra_titulo, relative = false }))
end

-- Soltar uma janela numa borda, como no Windows: topo maximiza, lados viram metades, cantos viram quartos.
function cx_soltar()
  local m, c = hl.get_monitor_at_cursor(), hl.get_cursor_pos()
  local x, y = c.x - m.x, c.y - m.y
  local lado = x <= 2 and 0 or (x >= m.mode.width - 3 and 1 or nil)
  if lado then
    encaixar(lado, (y < m.mode.height * 0.15 and 0) or (y > m.mode.height * 0.85 and 1) or nil, m)
  elseif y <= 2 then
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "set" }))
  end
end

-- Atalhos do Windows 11 (lista oficial da Microsoft); o que não tem equivalente está em
-- Ajustes > Atalhos e em docs/ATALHOS.md.
local function interface(comando)
  return hl.dsp.exec_cmd("/usr/lib/cxos/ipc " .. comando)
end
local guardadas = "special:minimized"
local function janelas_daqui()
  local w = hl.get_active_workspace()
  return w, w and hl.get_windows({ workspace = w }) or {}
end
local function levar(janela, area, seguir)
  hl.dispatch(hl.dsp.window.move({ window = janela, workspace = area, follow = seguir == true }))
end
local function minimizar_todas(menos)
  local _, janelas = janelas_daqui()
  for _, j in ipairs(janelas) do
    if not menos or j.address ~= menos.address then levar(j, guardadas) end
  end
end
local function restaurar_todas()
  local w = hl.get_active_workspace()
  for _, j in ipairs(hl.get_windows({ workspace = guardadas })) do levar(j, w.id) end
end
-- Metade de cima (0) ou de baixo (1), na largura toda.
local function metade(linha)
  local m = hl.get_active_monitor()
  local r = m.reserved
  local altura = math.floor((m.mode.height - r.top - r.bottom) / 2)
  if not hl.get_active_window() then return end
  hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset" }))
  hl.dispatch(hl.dsp.window.resize({ x = m.mode.width, y = altura - barra_titulo, relative = false }))
  hl.dispatch(hl.dsp.window.move({ x = m.x, y = m.y + r.top + linha * altura + barra_titulo, relative = false }))
end

-- Desfazer a última mudança nos ajustes, mesmo com a interface fechada.
hl.bind(atalhos.desfazer or "SUPER + CTRL + Z", hl.dsp.exec_cmd("/usr/lib/cxos/config desfazer --avisar"))
hl.bind("SUPER + SUPER_L", hl.dsp.global("cxos:launcher"), { release = true })
hl.bind("CTRL + Escape", hl.dsp.global("cxos:pesquisar"))
hl.bind("SUPER + S", hl.dsp.global("cxos:pesquisar"))
hl.bind("SUPER + Q", hl.dsp.global("cxos:pesquisar"))
hl.bind("SUPER + R", hl.dsp.global("cxos:pesquisar"))
-- Trocáveis em Ajustes > Atalhos; os de fábrica são os mesmos de Preferencias.qml.
hl.bind(atalhos.area or "SUPER + D", hl.dsp.global("cxos:mostrarArea"))
hl.bind(atalhos.bloquear or "SUPER + L", hl.dsp.global("cxos:bloquear"))
hl.bind(atalhos.arquivos or "SUPER + E", hl.dsp.exec_cmd("nautilus --new-window"))
hl.bind(atalhos.ajustes or "SUPER + I", hl.dsp.global("cxos:ajustes"))
hl.bind("SUPER + A", hl.dsp.global("cxos:rapidas"))
hl.bind("SUPER + T", hl.dsp.global("cxos:barra"))
hl.bind("SUPER + B", hl.dsp.global("cxos:bandeja"))
hl.bind("SUPER + CTRL + V", hl.dsp.global("cxos:rapidas"))
hl.bind("SUPER + N", hl.dsp.global("cxos:central"))
hl.bind("SUPER + V", hl.dsp.global("cxos:copiados"))
hl.bind("SUPER + X", hl.dsp.global("cxos:rapido"))
hl.bind("CTRL + ALT + Delete", hl.dsp.global("cxos:rapido"))
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd("gnome-system-monitor"))
hl.bind("SUPER + period", hl.dsp.exec_cmd("gnome-characters"))
hl.bind("SUPER + semicolon", hl.dsp.exec_cmd("gnome-characters"))
hl.bind("SUPER + U", interface("ajustes abrir acessibilidade"))
hl.bind("SUPER + P", interface("ajustes abrir tela"))
hl.bind("SUPER + Pause", interface("ajustes abrir sobre"))
hl.bind("SUPER + ALT + D", hl.dsp.global("cxos:diaHora"))
hl.bind("SUPER + ALT + E", hl.dsp.global("cxos:energia")) -- modo de energia (D-14)
-- Captura e gravação (trocáveis em Ajustes > Atalhos).
hl.bind(atalhos.captura or "SUPER + SHIFT + S", hl.dsp.global("cxos:captura"))
hl.bind(atalhos.capturaPrint or "Print", hl.dsp.global("cxos:capturaPrint"))
hl.bind(atalhos.telaInteira or "SUPER + Print", hl.dsp.global("cxos:telaInteira"))
hl.bind(atalhos.janelaAtiva or "ALT + Print", hl.dsp.global("cxos:janelaAtiva"))
hl.bind(atalhos.janelaEscolher or "SUPER + ALT + Print", hl.dsp.global("cxos:janelaEscolher"))
hl.bind(atalhos.gravarArea or "SUPER + SHIFT + R", hl.dsp.global("cxos:gravarArea"))
hl.bind(atalhos.painelGravacao or "SUPER + G", hl.dsp.global("cxos:painelGravacao"))
hl.bind(atalhos.gravacaoRapida or "SUPER + ALT + R", hl.dsp.global("cxos:gravacaoRapida"))
hl.bind(atalhos.microfoneGravacao or "SUPER + ALT + M", hl.dsp.global("cxos:microfoneGravacao"))
hl.bind(atalhos.ultimosMomentos or "SUPER + ALT + G", hl.dsp.global("cxos:ultimosMomentos"))
hl.bind(atalhos.textoImagem or "SUPER + SHIFT + T", hl.dsp.global("cxos:textoImagem"))
hl.bind("SUPER + C", hl.dsp.global("cxos:modelos"))
hl.bind("SUPER + CTRL + Return", hl.dsp.exec_cmd("cxos-leitor"))
hl.bind("SUPER + ALT + S", hl.dsp.exec_cmd("cxos-leitor"))
hl.bind("SUPER + ALT + O", hl.dsp.exec_cmd("cxos-leitor ler")) -- texto da janela, por imagem (D-29)
hl.bind("SUPER + space", hl.dsp.exec_cmd("hyprctl switchxkblayout all next"))
hl.bind("SUPER + ALT + K", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
-- M-07: gestos de três e quatro dedos no touchpad, com os padrões do Windows 11; Ajustes > Mouse troca.
cx_gestos_falhas = {}
for _, g in ipairs({
  { 3, "up", "gesto3cima", "visaoGeral" }, { 3, "down", "gesto3baixo", "mostrarArea" }, { 3, "horizontal", "gesto3lado", "areas" },
  { 4, "up", "gesto4cima", "visaoGeral" }, { 4, "down", "gesto4baixo", "mostrarArea" }, { 4, "horizontal", "gesto4lado", "areas" },
}) do
  local acao = ou(entrada[g[3]], g[4])
  if acao ~= "nada" then
    local ok, erro = pcall(hl.gesture, { fingers = g[1], direction = g[2],
      action = acao == "areas" and "workspace" or function() hl.dispatch(hl.dsp.global("cxos:" .. acao)) end })
    if not ok then cx_gestos_falhas[#cx_gestos_falhas + 1] = tostring(erro) end
  end
end
-- Fechar: sem janela, Alt+F4 oferece desligar, como no Windows.
hl.bind("ALT + F4", function()
  if hl.get_active_window() then
    hl.dispatch(hl.dsp.window.close())
  else
    hl.dispatch(hl.dsp.global("cxos:rapido"))
  end
end)
-- Alt+Tab: o Alt solto escolhe. "transparent" faz o soltar disparar mesmo depois do Tab.
hl.bind("ALT + Tab", hl.dsp.global("cxos:alternar"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.global("cxos:alternarVoltar"))
hl.bind("ALT + Escape", hl.dsp.global("cxos:alternarCancelar")) -- fecha o Alt+Tab; sem ele, passa à próxima janela
hl.bind("ALT + ALT_L", hl.dsp.global("cxos:alternarFim"), { release = true, transparent = true, non_consuming = true, ignore_mods = true })
hl.bind("ALT + ALT_R", hl.dsp.global("cxos:alternarFim"), { release = true, transparent = true, non_consuming = true, ignore_mods = true })
-- Quem levanta o Alt antes do Tab: o soltar do Alt não chega, então o soltar do Tab, já sem o Alt, escolhe.
for _, t in ipairs({ "Tab", "SHIFT + Tab" }) do
  hl.bind(t, hl.dsp.global("cxos:alternarFim"), { release = true, transparent = true, non_consuming = true })
end
hl.bind(atalhos.visaoGeral or "SUPER + Tab", hl.dsp.global("cxos:visaoGeral"))
hl.bind("CTRL + ALT + Tab", hl.dsp.global("cxos:visaoGeral"))
-- Super+1 a 0: abre ou mostra o app naquela posição da barra; com Shift, abre outro.
for i = 1, 10 do
  hl.bind("SUPER + " .. (i % 10), hl.dsp.global("cxos:app" .. i))
  hl.bind("SUPER + SHIFT + " .. (i % 10), hl.dsp.global("cxos:novo" .. i))
end
-- Áreas de trabalho: criar, andar, fechar. Ctrl+Shift leva a janela junto (extra do Cx OS).
hl.bind("SUPER + CTRL + D", hl.dsp.focus({ workspace = "emptyn" }))
hl.bind("SUPER + CTRL + Left", hl.dsp.focus({ workspace = "r-1" }))
hl.bind("SUPER + CTRL + Right", hl.dsp.focus({ workspace = "r+1" }))
hl.bind("SUPER + CTRL + SHIFT + Left", hl.dsp.window.move({ workspace = "r-1" }))
hl.bind("SUPER + CTRL + SHIFT + Right", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind("SUPER + CTRL + F4", function()
  local w, janelas = janelas_daqui()
  if not (w and w.id and w.id > 1) then return end
  for _, j in ipairs(janelas) do levar(j, w.id - 1) end
  hl.dispatch(hl.dsp.focus({ workspace = w.id - 1 }))
end)
-- Janelas.
hl.bind("SUPER + M", function() minimizar_todas() end)
hl.bind("SUPER + SHIFT + M", restaurar_todas)
hl.bind("SUPER + Home", function()
  local ativa = hl.get_active_window()
  if not ativa then return end
  local _, janelas = janelas_daqui()
  if #janelas > 1 then minimizar_todas(ativa) else restaurar_todas() end
end)
-- Super+vírgula segurado mostra a área de trabalho; soltou, as janelas voltam.
local espiadas = {}
hl.bind("SUPER + comma", function()
  local _, janelas = janelas_daqui()
  for _, j in ipairs(janelas) do
    table.insert(espiadas, j)
    levar(j, guardadas)
  end
end)
hl.bind("comma", function()
  local w = hl.get_active_workspace()
  for _, j in ipairs(espiadas) do levar(j, w.id) end
  espiadas = {}
end, { release = true, transparent = true, non_consuming = true, ignore_mods = true })
hl.bind("SUPER + Left", function() encaixar(0) end)
hl.bind("SUPER + Right", function() encaixar(1) end)
hl.bind("SUPER + Up", hl.dsp.window.fullscreen({ mode = "maximized", action = "set" }))
hl.bind("SUPER + Down", function()
  local w = hl.get_active_window()
  if w and w.fullscreen ~= 0 then
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset" }))
  else
    hl.dispatch(hl.dsp.window.move({ workspace = guardadas, follow = false }))
  end
end)
hl.bind("SUPER + ALT + Up", function() metade(0) end)
hl.bind("SUPER + ALT + Down", function() metade(1) end)
hl.bind("SUPER + SHIFT + Up", function()
  local w, m = hl.get_active_window(), hl.get_active_monitor()
  if not w then return end
  local r = m.reserved
  local x, largura = w.at.x, w.size.x
  hl.dispatch(hl.dsp.window.resize({ x = largura, y = m.mode.height - r.top - r.bottom - barra_titulo, relative = false }))
  hl.dispatch(hl.dsp.window.move({ x = x, y = m.y + r.top + barra_titulo, relative = false }))
end)
hl.bind("SUPER + SHIFT + Down", function()
  hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset" }))
  hl.dispatch(hl.dsp.window.center())
end)
hl.bind("SUPER + SHIFT + Left", hl.dsp.window.move({ monitor = "l" }))
hl.bind("SUPER + SHIFT + Right", hl.dsp.window.move({ monitor = "r" }))
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
-- Teclas de som, brilho e música do teclado (funcionam também com a tela bloqueada).
local tecla = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), tecla)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), tecla)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -c backlight set 5%+"), tecla)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -c backlight set 5%-"), tecla)
hl.bind("XF86AudioPlay", hl.dsp.global("cxos:tocar"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.global("cxos:tocar"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.global("cxos:proxima"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.global("cxos:anterior"), { locked = true })

hl.on("hyprland.start", function()
  -- Migra uma vez por versão nova e abre a interface; 3 falhas seguidas = modo seguro.
  hl.exec_cmd("/usr/lib/cxos/iniciar")
  -- Ícones de bandeja de programas do Windows: só quando há Wine ou Bottles (senão nada fica rodando).
  if cx_bandeja ~= false then
    hl.exec_cmd("command -v wine >/dev/null || flatpak info com.usebottles.bottles >/dev/null 2>&1 && exec cxos-bandeja-x11")
  end
end)

-- Camada 2: o hypr.lua da pessoa, por último, para valer sobre o padrão. Só a última versão que o
-- Hyprland conferiu sem erro (~/.local/state/cxos/aceito), e nunca no modo seguro.
do
  local estado = os.getenv("HOME") .. "/.local/state/cxos/"
  local marca = io.open(estado .. "seguro")
  if marca then
    marca:close()
  else
    local arquivo = loadfile(estado .. "aceito/hypr.lua")
    if arquivo then pcall(arquivo) end
  end
end
