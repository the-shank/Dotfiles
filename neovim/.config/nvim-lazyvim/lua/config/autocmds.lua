-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

local function augroup(name)
  return vim.api.nvim_create_augroup("lazyvim_shank_" .. name, { clear = true })
end

-- obisidian
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("obsidian_open"),
  pattern = {
    "/home/shank/Sync/MyBrain/**.md",
  },
  callback = function()
    vim.keymap.set("n", "<leader>oo", "<cmd>ObsidianOpen<cr>", { desc = "ObsidianOpen" })
    vim.keymap.set("n", "<leader>on", ":ObsidianNew ", { desc = "ObsidianNew" })
    vim.keymap.set("n", "<leader>os", "<cmd>ObsidianSearch<cr>", { desc = "ObsidianSearch" })
    vim.keymap.set("n", "<leader>ob", "<cmd>ObsidianBacklinks<cr>", { desc = "ObsidianBacklinks" })
  end,
})

-- -- rust
-- vim.api.nvim_create_autocmd("BufEnter", {
--   group = augroup("rust-tools"),
--   pattern = "*.rs",
--   callback = function()
--     local bufnr = vim.api.nvim_get_current_buf()
--     vim.api.nvim_buf_set_keymap(
--       bufnr,
--       "n",
--       "<leader>K",
--       "<cmd>RustOpenExternalDocs<cr>",
--       { desc = "Rust - Open External Docs" }
--     )
--   end,
-- })

-- -- disable autoformat for python files
-- vim.api.nvim_create_autocmd({ "FileType" }, {
--   pattern = { "python" },
--   callback = function()
--     vim.b.autoformat = false
--   end,
-- })

-- disable autoformat for markdown files
vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "markdown" },
  callback = function()
    vim.b.autoformat = false
  end,
})

-- vifm
vim.api.nvim_create_autocmd({ "BufReadPost", "BufEnter" }, {
  group = augroup("vifmrc_open"),
  pattern = {
    "**/vifmrc",
  },
  callback = function()
    vim.api.nvim_command("set syntax=vim")
  end,
})

-- disable copilot at startup if available
if vim.fn.exists(":Copilot") == 2 then
  vim.cmd("Copilot disable")
end

-- rust: hir syntax highlighting
vim.api.nvim_create_autocmd({ "BufReadPost", "BufEnter" }, {
  group = augroup("rustc_hir"),
  pattern = {
    "**/*.hir",
    "**/*.hir.identified",
    "**/*.hir.typed",
  },
  callback = function()
    vim.api.nvim_command("set syntax=rust")
  end,
})
vim.api.nvim_create_autocmd({ "BufReadPost", "BufEnter" }, {
  group = augroup("rustc_hir_tree"),
  pattern = {
    "**/*.hir-tree",
    "**/*.thir-tree",
  },
  callback = function()
    vim.api.nvim_command("set syntax=json")
  end,
})

-- waybar config is jsonc
vim.api.nvim_create_autocmd({ "BufReadPost", "BufEnter" }, {
  group = augroup("waybar_config"),
  pattern = {
    "**/waybar/config",
  },
  callback = function()
    vim.api.nvim_command("set filetype=jsonc")
  end,
})

-- latex
vim.api.nvim_create_autocmd("FileType", {
  pattern = "tex",
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- cursorline underline
local function blend_color(fg, bg, alpha)
  local r1, g1, b1 = bit.rshift(fg, 16), bit.band(bit.rshift(fg, 8), 0xff), bit.band(fg, 0xff)
  local r2, g2, b2 = bit.rshift(bg, 16), bit.band(bit.rshift(bg, 8), 0xff), bit.band(bg, 0xff)
  local r = math.floor(r1 * alpha + r2 * (1 - alpha) + 0.5)
  local g = math.floor(g1 * alpha + g2 * (1 - alpha) + 0.5)
  local b = math.floor(b1 * alpha + b2 * (1 - alpha) + 0.5)
  return string.format("#%02x%02x%02x", r, g, b)
end

local function set_cursorline_underline()
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local sp = (normal.fg and normal.bg) and blend_color(normal.fg, normal.bg, 0.5) or nil
  vim.api.nvim_set_hl(0, "CursorLine", { underline = true, sp = sp })
end

set_cursorline_underline()
vim.api.nvim_create_autocmd("ColorScheme", {
  group = augroup("cursorline_underline"),
  pattern = "*",
  callback = set_cursorline_underline,
})

-- open path:line, path:line:col, or path:start-end (with range highlight)
local range_ns = vim.api.nvim_create_namespace("file_line_range")

vim.api.nvim_create_autocmd("BufNewFile", {
  group = augroup("open_file_line_range"),
  nested = true,
  callback = function(ev)
    local name = vim.api.nvim_buf_get_name(ev.buf)
    local path, s, e = name:match("^(.+):(%d+)%-(%d+)$")
    local col
    if not path then
      path, s, col = name:match("^(.+):(%d+):(%d+)$")
    end
    if not path then
      path, s = name:match("^(.+):(%d+)$")
    end
    if not path or vim.fn.filereadable(path) ~= 1 then
      return
    end

    vim.cmd("keepalt edit " .. vim.fn.fnameescape(path))
    vim.cmd.bwipeout({ count = ev.buf, bang = true })

    local buf = vim.api.nvim_get_current_buf()
    local max_line = vim.api.nvim_buf_line_count(buf)
    local start_line = math.min(tonumber(s), max_line)
    local end_line = e and math.min(tonumber(e), max_line)

    vim.api.nvim_buf_clear_namespace(buf, range_ns, 0, -1)
    vim.api.nvim_win_set_cursor(0, { start_line, col and (tonumber(col) - 1) or 0 })

    if end_line then
      vim.cmd(string.format("silent! %d,%dfoldopen!", start_line, end_line))
      for l = start_line - 1, end_line - 1 do
        vim.api.nvim_buf_set_extmark(buf, range_ns, l, 0, { line_hl_group = "Visual" })
      end
      vim.keymap.set("n", "<Esc>", function()
        vim.api.nvim_buf_clear_namespace(buf, range_ns, 0, -1)
        vim.keymap.del("n", "<Esc>", { buffer = buf })
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "m", false)
      end, { buffer = buf, desc = "Clear file line-range highlight" })
    else
      vim.cmd("normal! zv")
    end

    vim.cmd("normal! zz")
  end,
})
