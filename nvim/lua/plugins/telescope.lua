-- telescope — fuzzy finder for files, grep and open buffers, under <leader>f.
return {
  "nvim-telescope/telescope.nvim",
  branch = "0.1.x",
  dependencies = { "nvim-lua/plenary.nvim" },
  config = function()
    require("telescope").setup({})
    local builtin = require("telescope.builtin")
    local map = vim.keymap.set
    map("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
    map("n", "<leader>fg", builtin.live_grep,  { desc = "Grep in project" })
    map("n", "<leader>fb", builtin.buffers,    { desc = "Open buffers" })
    map("n", "<leader>fr", builtin.resume,     { desc = "Resume last search" })
  end,
}
