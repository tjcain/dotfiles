-- WezTerm. One config for macOS, Linux and Windows.
--
-- On Windows this file goes to %USERPROFILE%\.config\wezterm\wezterm.lua and
-- launches straight into WSL; see the wsl_domains block below.

local wezterm = require("wezterm")
local config = wezterm.config_builder()

local function is_windows() return wezterm.target_triple:find("windows") ~= nil end
local function is_macos()   return wezterm.target_triple:find("darwin")  ~= nil end

-- ---------------------------------------------------------------- appearance
config.color_scheme = "rose-pine-moon"
config.font = wezterm.font_with_fallback({
  { family = "JetBrainsMono Nerd Font", weight = "Medium" },
  { family = "JetBrains Mono" },
  "Symbols Nerd Font Mono",
})
config.font_size = is_macos() and 14.0 or 11.0
config.line_height = 1.1
config.underline_thickness = 2
config.cursor_blink_rate = 0            -- a blinking cursor is a distraction

config.window_decorations = is_macos() and "RESIZE" or "TITLE|RESIZE"
config.window_padding = { left = 12, right = 12, top = 12, bottom = 8 }
config.window_background_opacity = 0.88
config.macos_window_background_blur = 20
config.adjust_window_size_when_changing_font_size = false
config.scrollback_lines = 50000
config.audible_bell = "Disabled"

-- Dim the window when it loses focus, so it's obvious which one is live.
config.inactive_pane_hsb = { saturation = 0.9, brightness = 0.7 }

-- tmux draws the status line, so WezTerm's own tab bar is mostly noise. Keep
-- it, but only when there is more than one tab.
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true

-- ------------------------------------------------------------------- windows
-- Launch into WSL rather than PowerShell. Change the distribution name to
-- match `wsl -l -q` on the machine.
if is_windows() then
  config.wsl_domains = {
    { name = "WSL:Ubuntu", distribution = "Ubuntu", default_cwd = "~" },
  }
  config.default_domain = "WSL:Ubuntu"
  config.front_end = "OpenGL"
end

-- --------------------------------------------------------------------- shell
-- Start a login shell so ~/.zshenv and the full PATH are set up.
if not is_windows() then
  config.default_prog = { os.getenv("SHELL") or "/bin/zsh", "-l" }
end

-- ----------------------------------------------------------------- alt / meta
-- On macOS the Option key is ambiguous: it can send Meta (an Esc-prefixed
-- sequence, which is what shell bindings like M-f need) or compose a character
-- (option-f types the glyph f). State it rather than inherit a default:
-- left Option is Meta, right Option still composes accented characters.
config.send_composed_key_when_left_alt_is_pressed = false
config.send_composed_key_when_right_alt_is_pressed = true

-- ------------------------------------------------------------------- keybinds
-- Deliberately sparse: tmux owns splits and tabs, so WezTerm only handles the
-- things tmux cannot (font size, native window management, clipboard).
config.keys = {
  { key = "n", mods = "SUPER|CTRL",  action = wezterm.action.SpawnWindow },
  { key = "0", mods = "SUPER|CTRL",  action = wezterm.action.ResetFontSize },
  { key = "f", mods = "SUPER|CTRL",  action = wezterm.action.ToggleFullScreen },
  -- Send a literal ctrl-b through to tmux running inside a remote tmux.
  { key = "b", mods = "SUPER",       action = wezterm.action.SendKey({ key = "b", mods = "CTRL" }) },
}

-- On the British Mac layout `#` is option-3, but left Option is Meta (above),
-- so the keypress arrives as M-3 and the shell reads it as a digit argument.
-- Type the character instead; nothing here wants an M-3 binding. Elsewhere `#`
-- has its own key, so this only belongs on macOS.
if is_macos() then
  table.insert(config.keys, { key = "3", mods = "ALT", action = wezterm.action.SendString("#") })
end

-- Clicking a path or url opens it; ctrl-click follows links only.
config.hyperlink_rules = wezterm.default_hyperlink_rules()
table.insert(config.hyperlink_rules, {
  regex = [[["]?([\w\d]{1}[-\w\d]+)(/){1}([-\w\d\.]+)["]?]],
  format = "https://www.github.com/$1/$3",
})

return config
