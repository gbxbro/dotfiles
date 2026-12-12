-- Treesitter: parser bundle for TS/JS/React/HTML/CSS, Go, JSON/YAML/Markdown/Docker, and configs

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
        -- Configs, data, documentation, DevOps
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
    end,
  },
}
