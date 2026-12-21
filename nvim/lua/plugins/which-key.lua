-- which-key — press <leader> (space) and pause: a popup lists every binding.
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = { spec = { { "<leader>f", group = "find" } } },
}
