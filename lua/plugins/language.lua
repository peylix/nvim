local map = vim.keymap.set
local autocmd = vim.api.nvim_create_autocmd
local add = vim.pack.add

-- nvim-treesitter
Config.on_packchanged("nvim-treesitter", { "update" }, function()
  vim.cmd("TSUpdate")
end, ":TSUpdate")

add({
  Config.gh("nvim-treesitter/nvim-treesitter"),
  Config.gh("nvim-treesitter/nvim-treesitter-textobjects"),
  Config.gh("nvim-treesitter/nvim-treesitter-context"),
})

local ts_parsers_default = {
  "lua",
  "vim",
  "vimdoc",
  "query",
  "bash",
  "json",
  "toml",
  "yaml",
  "python",
  "c",
  "cpp",
  "javascript",
  "typescript",
  "tsx",
  "html",
  "css",
  "markdown",
  "markdown_inline",
  "mermaid",
  "typst",
  "comment",
  "diff",
  "gitcommit",
  "regex",
}

local ts_parsers_reduced = {
  "lua",
  "vim",
  "bash",
  "json",
  "comment",
  "markdown",
  "markdown_inline",
}

local parsers = Config.profile_is_reduced and ts_parsers_reduced or ts_parsers_default

-- skip parser installation if tree-setter cli is not available
if vim.fn.executable("tree-sitter") == 1 then
  require("nvim-treesitter").install(parsers)
else
  vim.notify("Tree-sitter CLI not found. Skipping parser install.", vim.log.levels.WARN)
end

-- VimTex relies on legacy syntax
local ts_skip = { tex = true, plaintex = true }

autocmd("FileType", {
  group = Config.augr,
  callback = function(args)
    if ts_skip[args.match] then return end

    local lang = vim.treesitter.language.get_lang(args.match)
    -- language.add() returns nil (no error) when there's no parser
    if not lang or not vim.treesitter.language.add(lang) then return end
    if not pcall(vim.treesitter.start, args.buf, lang) then return end

    -- only use treesitter folds/indent when the language ships those queries
    if vim.treesitter.query.get(lang, "folds") then
      vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
      vim.wo[0][0].foldmethod = "expr"
    end
    if vim.treesitter.query.get(lang, "indents") then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- nvim-lspconfig
add({ Config.gh("neovim/nvim-lspconfig") })

-- mason.nvim
add({ Config.gh("mason-org/mason.nvim") })

require("mason").setup({
  ui = {
    icons = {
      package_installed = "✓",
      package_pending = "➜",
      package_uninstalled = "✗",
    },
  },
})

-- for diagnostics icons
vim.diagnostic.config({
  virtual_text = false,
  severity_sort = true,
  float = true,
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  virtual_lines = {
    current_line = true,
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.INFO] = " ",
      [vim.diagnostic.severity.HINT] = "󰌵",
    },
  },
})

vim.lsp.enable({
  "ty",
  "lua_ls",
  "clangd",
  "tinymist",
  "cssls",
  "html",
  "tsc",
  "jsonls",
})

vim.lsp.codelens.enable(true) -- enable codelens
vim.lsp.inlay_hint.enable(true) -- enable inlay hints
vim.lsp.semantic_tokens.enable(true) -- enable semantic tokens
vim.lsp.document_color.enable(true, nil, { style = "virtual" })

-- nvim-lint
add({ Config.gh("mfussenegger/nvim-lint") })

require("lint").linters_by_ft = {
  lua = { "selene" },
  python = { "ruff" },
  javascript = { "oxlint" },
  typescript = { "oxlint" },
}

autocmd({ "FileType", "BufWritePost", "InsertLeave" }, {
  group = Config.augr,
  callback = function()
    require("lint").try_lint()
  end,
})

-- conform.nvim
add({ Config.gh("stevearc/conform.nvim") })

require("conform").setup({
  default_format_opts = {
    lsp_format = "fallback",
  },
  formatters_by_ft = {
    lua = { "stylua" },
    python = { "ruff" },
    javascript = { "oxfmt" },
    typescript = { "oxfmt" },
    css = { "oxfmt" },
    html = { "oxfmt" },
    json = { "oxfmt" },
  },
})

-- Keymap for formatting
map("n", "<leader>lf", function()
  require("conform").format({ async = true })
end, { desc = "Format this buffer" })

-- render-markdown.nvim
autocmd("FileType", {
  group = Config.augr,
  pattern = "markdown",
  once = true,
  callback = function()
    add({
      Config.gh("nvim-treesitter/nvim-treesitter"),
      Config.gh("nvim-mini/mini.nvim"),
      Config.gh("MeanderingProgrammer/render-markdown.nvim"),
    })
    require("render-markdown").setup()
  end,
})

if not Config.profile_is_reduced then
  -- VimTex
  autocmd("FileType", {
    group = Config.augr,
    pattern = { "plaintex", "tex" },
    once = true,
    callback = function(args)
      add({
        Config.gh("lervag/vimtex"),
      })

      vim.g.vimtex_view_method = "skim"
      vim.api.nvim_exec_autocmds("FileType", { pattern = args.match })
    end,
  })

  -- typst-preview.nvim
  autocmd("FileType", {
    group = Config.augr,
    pattern = "typst",
    once = true,
    callback = function(args)
      add({
        {
          src = Config.gh("chomosuke/typst-preview.nvim"),
          version = vim.version.range("^1"),
        },
      })

      require("typst-preview").setup({
        dependencies_bin = { tinymist = "tinymist" },
      })
      vim.api.nvim_exec_autocmds("FileType", { pattern = args.match })
    end,
  })
end
