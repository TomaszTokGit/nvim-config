vim.notify("PLUGINS COLORSCHEME LOADED!", vim.log.levels.WARN)
return {
  "loctvl842/monokai-pro.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    require("monokai-pro").setup({ filter = "classic" })
    vim.cmd.colorscheme("monokai-pro-classic")
  end,
}
