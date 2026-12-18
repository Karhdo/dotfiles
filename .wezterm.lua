local wezterm = require("wezterm")

local config = wezterm.config_builder()

config.use_ime = true

config.font = wezterm.font("Hack Nerd Font Mono")
config.font_size = 12
config.line_height = 1.125

config.enable_tab_bar = false

config.window_decorations = "RESIZE"

config.color_scheme = "Tokyo Night"
-- Moshi's Tokyo Night selection color; the rest of the built-in scheme already matches Moshi.
config.colors = { selection_bg = "#33467c" }

-- A wallpaper under a dark overlay instead of window transparency, which showed the apps behind.
local function file_exists(path)
	local f = io.open(path, "r")
	if f then
		f:close()
		return true
	end
	return false
end

local wallpaper = wezterm.home_dir .. "/Workplace/Karhdo/dotfiles/images/wallpaper.jpg"

config.window_background_opacity = 1.0

if file_exists(wallpaper) then
	config.background = {
		{
			source = { File = wallpaper },
			hsb = { brightness = 0.12, saturation = 1.0, hue = 1.0 },
			horizontal_align = "Center",
			vertical_align = "Middle",
		},
		{
			source = { Color = "#1a1b26" },
			width = "100%",
			height = "100%",
			opacity = 0.93,
		},
	}
end

config.keys = {
	{ key = "Enter", mods = "SHIFT", action = wezterm.action({ SendString = "\x1b\r" }) },
}

return config
