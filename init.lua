-- WAŻNE: termguicolors musi być true dla porządnych colorschemes
vim.opt.termguicolors = true
vim.o.equalalways = false
-- lazy.nvim bootstrap
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", lazypath
  })
end
vim.opt.rtp:prepend(lazypath)

-- pluginy — JEDNO wywołanie setup, łączące lista + folder plugins/
require("lazy").setup({
  -- inline plugins
  "williamboman/mason.nvim",
  "williamboman/mason-lspconfig.nvim",
  "nvim-tree/nvim-tree.lua",
  "nvim-tree/nvim-web-devicons",
  { "akinsho/toggleterm.nvim", version = "*", config = true },
  { "mrcjkb/rustaceanvim", version = "^5", lazy = false },
  {
  {
  "saghen/blink.cmp",
  dependencies = "rafamadriz/friendly-snippets",
  version = "*",
  opts = {
    keymap = { preset = "default" }, -- albo "super-tab" jak wolisz Tab-driven
    appearance = {
      use_nvim_cmp_as_default = true,
      nerd_font_variant = "mono",
    },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
    },
  },
  opts_extend = { "sources.default" },
}
  },
  {
    "chomosuke/typst-preview.nvim",
    ft = "typst",
    build = function() require("typst-preview").update() end,
    opts = {
      open_cmd = "zen-browser %s",
    },
  },
  -- import wszystkiego z lua/plugins/
  { import = "plugins" },
})

-- mason
require("mason").setup()
require("nvim-tree").setup()
require("mason-lspconfig").setup({
  ensure_installed = { "pyright" }
})
-- toggleterm: TYLKO dolny terminal + float (bez zmian)
-- ============================================
-- toggleterm: zostaje TYLKO do floata
-- ============================================
require("toggleterm").setup({
  start_in_insert = true,
})

local Terminal = require("toggleterm.terminal").Terminal
local float_term = Terminal:new({ direction = "float", hidden = true })

vim.keymap.set({ "n", "t" }, "<leader>]", function()
  float_term:toggle()
end, { desc = "Float terminal" })

-- ============================================
-- natywne terminale: wspólna funkcja toggle
-- ============================================
local function make_term_toggle(opts)
  local buf = nil

  return function()
    -- okno widoczne? -> schowaj
    if buf and vim.api.nvim_buf_is_valid(buf) then
      local win = vim.fn.bufwinid(buf)
      if win ~= -1 then
        vim.api.nvim_win_close(win, false)
        return
      end
      -- bufor żyje w tle -> pokaż ponownie
      vim.cmd(opts.split_cmd)
      vim.api.nvim_win_set_buf(0, buf)
    else
      -- (wewnątrz make_term_toggle, tuż przed vim.cmd(opts.split_cmd))
    	if vim.bo.buftype == "terminal" then
      		vim.cmd("wincmd h") -- ucieknij z terminala do okna z kodem
    	end
      -- pierwszy start
      vim.cmd(opts.split_cmd .. " | terminal " .. (opts.cmd or ""))
      buf = vim.api.nvim_get_current_buf()
      vim.bo[buf].bufhidden = "hide" -- schowanie okna nie ubija procesu
    end
    opts.resize()
    vim.cmd("startinsert")
  end
end

-- dolny terminal (zwykły shell)
-- dolny terminal (zwykły shell) — tylko pod oknem z kodem
local toggle_bottom = make_term_toggle({
  split_cmd = "belowright split", -- bez "bot"! split lokalny, nie globalny
  resize = function()
    vim.api.nvim_win_set_height(0, 15)
  end,
})
-- Claude Code po prawej
local toggle_claude = make_term_toggle({
  split_cmd = "botright vsplit",
  cmd = "claude",
  resize = function()
    vim.api.nvim_win_set_width(0, math.floor(vim.o.columns * 0.25))
  end,
})

vim.keymap.set({ "n", "t" }, [[<C-\>]], toggle_bottom, { desc = "Bottom terminal" })
vim.keymap.set({ "n", "t" }, "<leader>[", toggle_claude, { desc = "Claude Code terminal" })
-- LSP
vim.lsp.config("rust_analyzer", { enabled = false })
vim.lsp.config("pyright", {})
vim.lsp.config("tinymist", {
  cmd = { "tinymist" },
  filetypes = { "typst" },
  root_markers = { ".git", "typst.toml" },
  settings = {
    formatterMode = "typstyle",
    exportPdf = "onSave",
  },
})
vim.lsp.enable("pyright", "tinymist")

-- autocmds
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    require("nvim-tree.api").tree.open()
  end,
})

-- terminal keymaps
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Window left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Window down" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Window up" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- to samo z trybu terminal (żeby wyskoczyć z terminala bez Esc)
vim.keymap.set("t", "<C-h>", [[<C-\><C-n><C-w>h]], { desc = "Window left" })
vim.keymap.set("t", "<C-j>", [[<C-\><C-n><C-w>j]], { desc = "Window down" })
vim.keymap.set("t", "<C-k>", [[<C-\><C-n><C-w>k]], { desc = "Window up" })
vim.keymap.set("t", "<C-l>", [[<C-\><C-n><C-w>l]], { desc = "Window right" })
