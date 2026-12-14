return {
  {
    "aserowy/tmux.nvim",
    cond = not vim.env.REX_BLOCK or vim.env.TMUX ~= nil,
    config = function()
      return require("tmux").setup({
        resize = {
          enable_default_keybindings = false,
        },
      })
    end,
  },
  {
    "alexghergh/nvim-tmux-navigation",
    cond = not vim.env.REX_BLOCK or vim.env.TMUX ~= nil,
    event = "VeryLazy",
    config = function()
      local nvim_tmux_nav = require("nvim-tmux-navigation")
      nvim_tmux_nav.setup({
        disable_when_zoomed = true,
        -- defaults to false
        keybindings = {
          left = "<C-h>",
          down = "<C-j>",
          up = "<C-k>",
          right = "<C-l>",
          last_active = "<C-\\>",
          next = "<C-Space>",
        },
      })
    end,
  },
}
