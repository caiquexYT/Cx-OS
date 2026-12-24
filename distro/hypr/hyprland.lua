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

-- Metade esquerda ou direita da tela, sem cobrir a barra de tarefas.
local function encaixar(inicio)
  local m = hl.get_active_monitor()
  local r = m.reserved
  local largura = math.floor(m.mode.width / 2)
  hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset" }))
  hl.dispatch(hl.dsp.window.resize({ x = largura, y = m.mode.height - r.top - r.bottom - 30, relative = false }))
  hl.dispatch(hl.dsp.window.move({ x = m.x + inicio * largura, y = m.y + r.top + 30, relative = false }))
end

hl.bind("SUPER + SUPER_L", hl.dsp.global("cxos:launcher"), { release = true })
hl.bind("SUPER + D", hl.dsp.global("cxos:mostrarArea"))
hl.bind("SUPER + L", hl.dsp.global("cxos:bloquear"))
hl.bind("SUPER + E", hl.dsp.exec_cmd("thunar"))
hl.bind("ALT + F4", hl.dsp.window.close())
hl.bind("ALT + Tab", function()
  hl.dispatch(hl.dsp.window.cycle_next())
  hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)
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
