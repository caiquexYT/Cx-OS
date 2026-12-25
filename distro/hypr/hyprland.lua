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
local cores = cx_claro == true -- preto por padrão
    and { barra = "rgb(ffffff)", texto = "rgb(1b1d21)", botao = "rgb(e8eaef)", borda = "rgb(dfe2e7)" }
  or { barra = "rgb(16171b)", texto = "rgb(f2f3f5)", botao = "rgb(1f2025)", borda = "rgb(2a2b31)" }
local barra_titulo = 36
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
    gaps_in = 0, gaps_out = 0, border_size = 1, resize_on_border = true, extend_border_grab_area = 8,
    col = { active_border = cores.borda, inactive_border = cores.borda },
  },
  decoration = { rounding = ({ quadrado = 3, arredondado = 18 })[cx_cantos] or 12, blur = { enabled = cx_opaco == false, size = 8, passes = 2 }, shadow = { enabled = cx_sombras ~= false, range = 18, render_power = 3, color = "rgba(10182e44)" } },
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
if cx_cursor and cx_cursor ~= 24 then
  hl.env("XCURSOR_SIZE", tostring(cx_cursor))
end
-- Lupa: Super com + e - aumentam e diminuem a tela (Super e 0 voltam ao normal).
local zoom = 1
local function lupa(passo)
  zoom = passo and math.max(1, math.min(4, zoom + passo)) or 1
  hl.config({ cursor = { zoom_factor = zoom } })
end
hl.bind("SUPER + equal", function() lupa(0.5) end)
hl.bind("SUPER + minus", function() lupa(-0.5) end)
hl.bind("SUPER + 0", function() lupa(nil) end)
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

hl.window_rule({ name = "cx-flutuar", match = { class = ".*" }, float = true, center = true })
hl.window_rule({ name = "cx-boas-vindas", match = { title = "^Boas-vindas$" }, maximize = true })
-- O instalador abre maximizado: em 900x600 a página de resumo escondia o botão Instalar.
hl.window_rule({ name = "cx-instalador", match = { class = ".*calamares.*", title = ".*Cx OS.*" }, maximize = true })

local maximizar = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']]
local minimizar = [[hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:minimized", follow = false })']]

-- Barra de título (plugin hyprbars, compilado junto com o Hyprland).
hl.plugin.load("/usr/lib/cxos/hyprbars.so")
if hl.plugin.hyprbars ~= nil then
  hl.config({ plugin = { hyprbars = {
    bar_height = barra_titulo,
    bar_color = cores.barra,
    col = { text = cores.texto },
    bar_text_font = "Inter",
    bar_text_size = 11,
    bar_text_align = "left",
    bar_padding = 10,
    bar_button_padding = 8,
    bar_precedence_over_border = true,
    on_double_click = maximizar,
    on_drag_end = "hyprctl eval 'cx_soltar()'", -- patch do Cx OS (distro/patches)
  } } })
  -- O primeiro botão fica mais à direita.
  for _, b in ipairs({
    { "×", "hyprctl dispatch 'hl.dsp.window.close()'" },
    { "□", maximizar },
    { "–", minimizar },
  }) do
    hl.plugin.hyprbars.add_button({ bg_color = cores.botao, fg_color = cores.texto, size = 20, icon = b[1], action = b[2] })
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

hl.bind("SUPER + SUPER_L", hl.dsp.global("cxos:launcher"), { release = true })
-- Trocáveis em Ajustes > Atalhos; os de fábrica são os mesmos de Preferencias.qml.
hl.bind(atalhos.area or "SUPER + D", hl.dsp.global("cxos:mostrarArea"))
hl.bind(atalhos.bloquear or "SUPER + L", hl.dsp.global("cxos:bloquear"))
hl.bind(atalhos.arquivos or "SUPER + E", hl.dsp.exec_cmd("nautilus --new-window"))
hl.bind(atalhos.ajustes or "SUPER + I", hl.dsp.global("cxos:ajustes"))
hl.bind("SUPER + A", hl.dsp.global("cxos:rapidas"))
hl.bind("SUPER + N", hl.dsp.global("cxos:central"))
hl.bind("SUPER + V", hl.dsp.global("cxos:copiados"))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("cxos-captura"))
hl.bind("SUPER + ALT + S", hl.dsp.exec_cmd("cxos-leitor"))
hl.bind("ALT + F4", hl.dsp.window.close())
-- Alt+Tab: o Alt solto escolhe. "transparent" faz o soltar disparar mesmo depois do Tab.
hl.bind("ALT + Tab", hl.dsp.global("cxos:alternar"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.global("cxos:alternarVoltar"))
hl.bind("ALT + Escape", hl.dsp.global("cxos:alternarCancelar"))
hl.bind("ALT + ALT_L", hl.dsp.global("cxos:alternarFim"), { release = true, transparent = true, non_consuming = true, ignore_mods = true })
hl.bind(atalhos.visaoGeral or "SUPER + Tab", hl.dsp.global("cxos:visaoGeral"))
for i = 1, 4 do
  hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
  hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
hl.bind("SUPER + Left", function() encaixar(0) end)
hl.bind("SUPER + Right", function() encaixar(1) end)
hl.bind("SUPER + Up", hl.dsp.window.fullscreen({ mode = "maximized", action = "set" }))
hl.bind("SUPER + Down", function()
  local w = hl.get_active_window()
  if w and w.fullscreen ~= 0 then
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset" }))
  else
    hl.dispatch(hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
  end
end)
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.on("hyprland.start", function()
  hl.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d")
end)
