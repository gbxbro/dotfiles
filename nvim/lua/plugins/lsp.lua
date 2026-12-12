-- LSP, declarative Mason tools, linting (ESLint Fix All / nvim-lint), and formatting (Prettier / native LSP)

local function format_buffer()
  local buf = vim.api.nvim_get_current_buf()
  local ft = vim.bo[buf].filetype
  local conform = require("conform")

  local cli_names = vim.tbl_map(function(f)
    return f.name
  end, conform.list_formatters_to_run(buf))

  local lsp_filter = function(client)
    return client.name ~= "eslint"
  end

  local lsp_names = vim.tbl_map(
    function(c)
      return c.name
    end,
    vim.tbl_filter(function(c)
      return lsp_filter(c) and c:supports_method("textDocument/formatting")
    end, vim.lsp.get_clients({ bufnr = buf }))
  )

  conform.format({
    bufnr = buf,
    async = false,
    timeout_ms = 3000,
    lsp_format = "fallback",
    filter = lsp_filter,
  }, function(err)
    if err then
      if err == "No formatters available for buffer" then
        vim.notify("No formatter available for " .. (ft ~= "" and ft or "buffer"), vim.log.levels.WARN, { title = "Format" })
      else
        vim.notify("Format failed: " .. tostring(err), vim.log.levels.ERROR, { title = "Format" })
      end
    elseif #cli_names > 0 then
      vim.notify("Format: " .. table.concat(cli_names, ", "), vim.log.levels.INFO, { title = "Format" })
    elseif #lsp_names > 0 then
      vim.notify("Format: LSP (" .. table.concat(lsp_names, ", ") .. ")", vim.log.levels.INFO, { title = "Format" })
    end
  end)
end

local function lint_and_fix()
  local buf = vim.api.nvim_get_current_buf()
  local ft = vim.bo[buf].filetype
  local ran = {}

  -- 1. ESLint LSP: apply all auto-fixable lint rules (ESLint Fix All)
  local eslint_clients = vim.lsp.get_clients({ bufnr = buf, name = "eslint" })
  if #eslint_clients > 0 then
    if vim.fn.exists(":LspEslintFixAll") == 2 then
      vim.cmd("LspEslintFixAll")
    else
      eslint_clients[1]:request_sync("workspace/executeCommand", {
        command = "eslint.applyAllFixes",
        arguments = {
          {
            uri = vim.uri_from_bufnr(buf),
            version = vim.lsp.util.buf_versions[buf],
          },
        },
      }, 3000, buf)
    end
    table.insert(ran, "ESLint (fix all)")
  end

  -- 2. nvim-lint (e.g. golangci-lint for Go, shellcheck for shell scripts)
  local ok_lint, lint = pcall(require, "lint")
  if ok_lint then
    local ctx = { filename = vim.api.nvim_buf_get_name(buf) }
    ctx.dirname = vim.fn.fnamemodify(ctx.filename, ":h")
    local names = vim.tbl_filter(function(name)
      local linter = lint.linters[name]
      return linter and not (type(linter) == "table" and linter.condition and not linter.condition(ctx))
    end, lint._resolve_linter_by_ft(ft))

    if #names > 0 then
      lint.try_lint(names)
      table.insert(ran, table.concat(names, ", "))
    end
  end

  if #ran > 0 then
    vim.notify("Lint: " .. table.concat(ran, " + "), vim.log.levels.INFO, { title = "Lint" })
  else
    local js_fts = {
      javascript = true,
      javascriptreact = true,
      typescript = true,
      typescriptreact = true,
      vue = true,
      svelte = true,
      astro = true,
    }
    if js_fts[ft] then
      vim.notify("ESLint LSP is not attached (check project eslint config)", vim.log.levels.WARN, { title = "Lint" })
    else
      vim.notify("No linter configured for " .. (ft ~= "" and ft or "buffer"), vim.log.levels.WARN, { title = "Lint" })
    end
  end
end

return {
  -- 1. Mason v2: declarative tool installation (no manual :Mason TUI needed)
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ui = vim.tbl_deep_extend("force", opts.ui or {}, {
        border = "rounded",
      })
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        -- Lua / Shell
        "stylua",
        "shfmt",
        "shellcheck",
        -- Web (HTML / CSS / Emmet / Prettier / ESLint; vtsls & tailwindcss come from LazyVim extras)
        "html-lsp",
        "css-lsp",
        "emmet-ls",
        "prettier",
        "eslint-lsp",
        -- Go (gopls comes from lang.go extra; requires Go in PATH)
        "goimports",
        "gofumpt",
        "golangci-lint",
        "gomodifytags",
        "impl",
      })
    end,
  },

  -- 2. LSP servers, shared keymaps, diagnostics, and inlay hints (LazyVim v15 / Neovim 0.11+)
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = {
        enabled = true, -- toggle via <leader>uh
      },
      diagnostics = {
        float = {
          border = "rounded",
          source = "if_many",
        },
      },
      servers = {
        -- Shared LSP keymaps across all attached servers
        ["*"] = {
          keys = {
            -- Free Ctrl+k in Insert mode for blink.cmp upward navigation (Signature Help remains on gK)
            { "<c-k>", false, mode = "i" },
            -- Open floating line diagnostics (in addition to <leader>cd)
            { "gl", vim.diagnostic.open_float, desc = "Line Diagnostics" },
          },
        },

        -- HTML / CSS / Emmet
        html = {},
        cssls = {},
        emmet_ls = {
          filetypes = {
            "html",
            "css",
            "scss",
            "javascriptreact",
            "typescriptreact",
          },
        },

        -- TypeScript / JavaScript / React (vtsls from lang.typescript extra)
        vtsls = {
          settings = {
            complete_function_calls = true,
            typescript = {
              inlayHints = {
                enumMemberValues = { enabled = true },
                functionLikeReturnTypes = { enabled = false },
                parameterNames = { enabled = "literals" },
                parameterTypes = { enabled = false },
                propertyDeclarationTypes = { enabled = true },
                variableTypes = { enabled = false },
              },
            },
            javascript = {
              inlayHints = {
                enumMemberValues = { enabled = true },
                functionLikeReturnTypes = { enabled = false },
                parameterNames = { enabled = "literals" },
                parameterTypes = { enabled = false },
                propertyDeclarationTypes = { enabled = true },
                variableTypes = { enabled = false },
              },
            },
          },
        },

        -- Go (gopls from lang.go extra)
        gopls = {
          settings = {
            gopls = {
              gofumpt = true,
              staticcheck = true,
              usePlaceholders = true,
              completeUnimported = true,
              analyses = {
                unusedparams = true,
                nilness = true,
                unusedwrite = true,
              },
              hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
              },
            },
          },
        },

        -- Lua (for Neovim configuration files)
        lua_ls = {
          settings = {
            Lua = {
              completion = {
                callSnippet = "Replace",
              },
              hint = {
                enable = true,
              },
            },
          },
        },
      },
    },
  },

  -- 3. Conform: Prettier by default for Web, native LSP for CSS/JSON/Go (+ Ctrl+Opt+P / <leader>cf)
  {
    "stevearc/conform.nvim",
    keys = {
      { "<C-M-p>", format_buffer, mode = { "n", "x", "i" }, desc = "Format (Prettier / LSP)" },
      { "<leader>cf", format_buffer, mode = { "n", "x" }, desc = "Format (Prettier / LSP)" },
    },
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      -- Clear CLI formatters for css/json/go so conform & LazyVim fall back to native LSP (cssls, jsonls, gopls)
      for _, ft in ipairs({ "css", "scss", "less", "json", "jsonc", "go" }) do
        opts.formatters_by_ft[ft] = {}
      end
    end,
  },

  -- 4. nvim-lint + ESLint Fix All on Ctrl+Opt+L / <leader>cL
  {
    "mfussenegger/nvim-lint",
    keys = {
      { "<C-M-l>", lint_and_fix, mode = { "n", "i" }, desc = "Lint / ESLint Fix All" },
      { "<leader>cL", lint_and_fix, mode = "n", desc = "Lint / ESLint Fix All" },
    },
    opts = {
      linters_by_ft = {
        sh = { "shellcheck" },
        bash = { "shellcheck" },
      },
    },
  },
}
