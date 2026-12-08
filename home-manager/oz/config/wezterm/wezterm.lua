local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- Set the font family
config.font = wezterm.font 'Monaspace Xenon'

-- Optional: Set the font size separately
config.font_size = 11.0

return config
