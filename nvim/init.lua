-- ~/.config/nvim/init.lua — entry point.
--
-- Minimal on purpose: enough to edit files comfortably, no IDE. One plugin per
-- file in lua/plugins/. Press <space> and wait for which-key to list the keymaps.
--
-- Load order matters: options + keymaps set globals (leader key!) that plugins
-- read at load time, so they must run before lazy.nvim bootstraps the plugins.

require("config.options")
require("config.keymaps")
require("config.lazy")
