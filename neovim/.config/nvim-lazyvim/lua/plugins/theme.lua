-- Configure the LazyVim colorscheme. todark/tolight only rewrite
-- vim.opt.background in options.lua; the colorscheme follows it.
return {
  "LazyVim/LazyVim",
  opts = {
    -- colorscheme = "catppuccin-macchiato",
    -- colorscheme = "everforest",
    -- colorscheme = "zenbones",
    -- colorscheme = "melange",
    -- colorscheme = "tokyonight-day",
    colorscheme = function()
      vim.cmd.colorscheme(vim.o.background == "dark" and "gruvbox-material" or "token-ultra")
    end,
  },
}
