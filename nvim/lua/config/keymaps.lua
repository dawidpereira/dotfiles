-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
local keymap = vim.keymap
local defaultOpts = { noremap = true, silent = true }

local function map(mode, lhs, rhs, desc, opts)
  local outer_opts = vim.tbl_extend("force", { noremap = true, silent = true, desc = desc or "" }, opts or {})
  vim.keymap.set(mode, lhs, rhs, outer_opts)
end

map("i", "jj", "<Esc>")
map("i", "kk", "<Esc>")

if not vim.env.REX_BLOCK or vim.env.TMUX then
  keymap.set("n", "<C-h>", "<Cmd>NvimTmuxNavigateLeft<CR>", { silent = true })
  keymap.set("n", "<C-j>", "<Cmd>NvimTmuxNavigateDown<CR>", { silent = true })
  keymap.set("n", "<C-k>", "<Cmd>NvimTmuxNavigateUp<CR>", { silent = true })
  keymap.set("n", "<C-l>", "<Cmd>NvimTmuxNavigateRight<CR>", { silent = true })
  keymap.set("n", "<C-\\>", "<Cmd>NvimTmuxNavigateLastActive<CR>", { silent = true })
  keymap.set("n", "<C-Space>", "<Cmd>NvimTmuxNavigateNavigateNext<CR>", { silent = true })
end

-- Press 'U' for redo
keymap.set("n", "U", "<C-r>", defaultOpts)

-- Snacks Explorer keymaps
local snacks_explorer = require("snacks.explorer")

vim.keymap.set("n", "<leader>e", function()
  snacks_explorer.open({ root = true })
end, { desc = "Explorer Snacks (root dir)" })

vim.keymap.set("n", "<leader>E", function()
  snacks_explorer.open({ root = false })
end, { desc = "Explorer Snacks (cwd)" })

-- Global quit keybinding (close nvim)
vim.keymap.set("n", "<C-q>", "<cmd>qa<cr>", { desc = "Quit nvim" })

-- Let Neovim handle its own splits before crossing a Rex pane boundary.
if vim.env.REX_BLOCK and not vim.env.TMUX and vim.fn.executable("rex") == 1 then
  local function focus_rex(direction)
    local args = { "rex", "focus", direction, "-s", vim.env.REX_BLOCK }
    if direction == "next" or direction == "prev" then
      table.insert(args, "--wrap")
    end
    vim.system(args, { text = true }, function(result)
      if result.code ~= 0 then
        vim.schedule(function()
          vim.notify(result.stderr, vim.log.levels.WARN)
        end)
      end
    end)
  end

  for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    map("n", "<C-" .. key .. ">", function()
      if vim.fn.winnr(key) == vim.fn.winnr() then
        focus_rex(direction)
      else
        vim.cmd("wincmd " .. key)
      end
    end, "Focus " .. direction .. " in Neovim or Rex")
  end
  map("n", "<C-Space>", function()
    focus_rex("next")
  end, "Next Rex pane")
  map("n", "<C-\\>", function()
    focus_rex("prev")
  end, "Previous Rex pane")
end
