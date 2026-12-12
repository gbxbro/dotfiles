-- Treesitter: declarative parser bundle for Web, Go, Configs, DevOps, and Neovim/Lua

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        -- Web / TS / React
        "typescript",
        "tsx",
        "javascript",
        "jsdoc",
        "html",
        "css",
        "scss",
        -- Go
        "go",
        "gomod",
        "gowork",
        "gosum",
        -- Configs, data, docs & DevOps
        "json",
        "json5",
        "yaml",
        "toml",
        "markdown",
        "markdown_inline",
        "dockerfile",
        "bash",
        "sql",
        "http",
        "gitignore",
        "diff",
        "regex",
        "query",
        -- Neovim / Lua
        "lua",
        "luadoc",
        "vim",
        "vimdoc",
      })
      return opts
    end,
  },
}
