-- Hyprland da tela de entrada: só o formulário; ao entrar, ele se encerra.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
-- Layout escolhido na instalação (o instalador grava o arquivo do X11); ABNT2 se não houver.
local function teclado_do_sistema()
  local f = io.open("/etc/X11/xorg.conf.d/00-keyboard.conf")
  if not f then return "br" end
  local texto = f:read("*a")
  f:close()
  return texto:match('Option%s+"XkbLayout"%s+"([^"]+)"') or "br"
end
hl.config({
  misc = { disable_hyprland_logo = true, force_default_wallpaper = 0, disable_splash_rendering = true },
  animations = { enabled = false },
  input = { kb_layout = teclado_do_sistema() },
})
hl.on("hyprland.start", function()
  hl.exec_cmd("sh -c 'qs -p /etc/xdg/quickshell/cxos/entrada.qml; hyprctl dispatch \"hl.dsp.exit()\"'")
end)
