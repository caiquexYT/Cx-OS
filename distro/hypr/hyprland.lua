-- Cx OS: janelas como no Windows (flutuantes, com barra de título) e os atalhos conhecidos.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.config({
  general = { gaps_in = 0, gaps_out = 0, border_size = 1, resize_on_border = true, extend_border_grab_area = 8 },
  decoration = { rounding = 4, blur = { enabled = false }, shadow = { enabled = false } },
  misc = { disable_hyprland_logo = true, force_default_wallpaper = 0 },
  -- follow_mouse = 2: o teclado só muda de janela com um clique.
  input = { kb_layout = "br", follow_mouse = 2, float_switch_override_focus = 0 },
})

hl.window_rule({ name = "cx-flutuar", match = { class = ".*" }, float = true, center = true })

local maximizar = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']]
local minimizar = [[hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:minimized", follow = false })']]

-- Barra de título (plugin hyprbars, compilado junto com o Hyprland).
hl.plugin.load("/usr/lib/cxos/hyprbars.so")
if hl.plugin.hyprbars ~= nil then
  hl.config({ plugin = { hyprbars = {
    bar_height = 30,
    bar_color = "rgb(24231f)",
    col = { text = "rgb(ece8e1)" },
    bar_text_font = "Inter",
    bar_text_size = 10,
    bar_text_align = "left",
    bar_padding = 10,
    bar_button_padding = 10,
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
    hl.plugin.hyprbars.add_button({ bg_color = "rgb(3a3833)", fg_color = "rgb(ece8e1)", size = 16, icon = b[1], action = b[2] })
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
  hl.dispatch(hl.dsp.window.resize({ x = largura, y = altura - 30, relative = false }))
  hl.dispatch(hl.dsp.window.move({ x = m.x + coluna * largura, y = m.y + r.top + (linha or 0) * altura + 30, relative = false }))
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
hl.bind("SUPER + D", hl.dsp.global("cxos:mostrarArea"))
hl.bind("SUPER + L", hl.dsp.global("cxos:bloquear"))
hl.bind("SUPER + E", hl.dsp.exec_cmd("thunar"))
hl.bind("ALT + F4", hl.dsp.window.close())
-- Alt+Tab: o Alt solto escolhe. "transparent" faz o soltar disparar mesmo depois do Tab.
hl.bind("ALT + Tab", hl.dsp.global("cxos:alternar"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.global("cxos:alternarVoltar"))
hl.bind("ALT + Escape", hl.dsp.global("cxos:alternarCancelar"))
hl.bind("ALT + ALT_L", hl.dsp.global("cxos:alternarFim"), { release = true, transparent = true, non_consuming = true, ignore_mods = true })
hl.bind("SUPER + Tab", hl.dsp.global("cxos:visaoGeral"))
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
