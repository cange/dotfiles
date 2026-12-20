local ts_ls_settings = {
  inlayHints = {
    includeInlayEnumMemberValueHints = true,
    includeInlayFunctionLikeReturnTypeHints = true,
    includeInlayFunctionParameterTypeHints = true,
    includeInlayParameterNameHints = "all",
    includeInlayParameterNameHintsWhenArgumentMatchesName = true,
    includeInlayPropertyDeclarationTypeHints = true,
    includeInlayVariableTypeHints = true,
    includeInlayVariableTypeHintsWhenTypeMatchesName = true,
  },
  implementationsCodeLens = { enabled = true },
  referencesCodeLens = { enabled = true },
  suggestionActions = { enabled = true },
}

--- Prefer this to `get_package`, since the package might not always be
--- available yet and trigger errors.
---@param pkg string
---@param path string
local function get_pkg_path(pkg, path)
  pcall(require, "mason") -- make sure Mason is loaded. Will fail when generating docs
  local root = vim.env.MASON or (vim.fn.stdpath("data") .. "/mason")
  local pkg_path = root .. "/packages/" .. pkg .. "/" .. path

  if not vim.loop.fs_stat(pkg_path) then
    vim.notify(
      ("Package path not found for **%s**:\n- `%s`\nForce update the package."):format(pkg, path),
      vim.log.levels.INFO
    )
  end
  return pkg_path
end
return {
  {
    "neovim/nvim-lspconfig",
    lazy = true,
    event = { "BufEnter", "BufNewFile" },
    dependencies = {
      "mason-org/mason-lspconfig.nvim",
      "b0o/SchemaStore.nvim",
      "mason-org/mason.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      vim.g.markdown_fenced_languages = { "ts=typescript" } -- appropriately highlight codefences returned from denols,

      local servers = {
        lua_ls = {
          ---@type lspconfig.settings.lua_ls
          settings = {
            Lua = {
              runtime = {
                version = "LuaJIT",
              },
              workspace = {
                preloadFileSize = 10000,
                library = {
                  vim.env.VIMRUNTIME,
                },
              },
            },
          },
        },
        -- CSS
        css_variables = { filetypes = { "css", "scss", "vue", "eruby" } },
        cssls = {},
        tailwindcss = {},

        -- ruby
        herb_ls = {},
        ruby_lsp = {},
        stimulus_ls = {},

        -- JavaScript / TypeScript, etc.
        ts_ls = {
          -- ensure that workspace config files are used
          root_dir = require("lspconfig").util.root_pattern("tsconfig.json", "jsconfig.json", "package.json", ".git"),
          init_options = {
            preferences = { disableSuggestions = true },
            completions = { completeFunctionCalls = true },
          },
          settings = {
            typescript = ts_ls_settings,
            javascript = ts_ls_settings,
          },
          filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact" },
        },
        -- https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#vtsls
        vtsls = {
          settings = {
            vtsls = {
              tsserver = {
                globalPlugins = {
                  {
                    name = "@vue/typescript-plugin",
                    location = get_pkg_path("vue-language-server", "node_modules/@vue/language-server"),
                    languages = { "vue" },
                    configNamespace = "typescript",
                  },
                },
              },
            },
          },
          filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" },
        },
        vue_ls = {},

        -- misc
        oxlint = { -- eslint replacement
          on_attach = function(client, bufnr)
            local base_on_attach = vim.lsp.config.oxlint and vim.lsp.config.oxlint.on_attach
            if base_on_attach then base_on_attach(client, bufnr) end
            vim.api.nvim_create_autocmd("BufWritePre", {
              buffer = bufnr,
              command = "LspOxlintFixAll",
            })
          end,
        },
        html = {},
        markdown_oxide = {},
        jsonls = {
          settings = {
            json = {
              schemas = require("schemastore").json.schemas(),
              validate = { enable = true },
            },
          },
          filetypes = { "json" },
        },
        yamlls = {
          settings = {
            yaml = {
              schemaStore = {
                -- You must disable built-in schemaStore support if you want to use
                -- this plugin and its advanced options like `ignore`.
                enable = false,
                -- Avoid TypeError: Cannot read properties of undefined (reading 'length')
                url = "",
              },
              schemas = require("schemastore").yaml.schemas(),
            },
          },
        },
      }

      local capabilities = vim.lsp.protocol.make_client_capabilities()
      --Enable (broadcasting) snippet capability for completion
      capabilities.textDocument.completion.completionItem.snippetSupport = true
      capabilities = vim.tbl_deep_extend("force", capabilities, require("cmp_nvim_lsp").default_capabilities())

      for server, cfg in pairs(servers) do
        cfg.capabilities = vim.tbl_deep_extend("force", {}, capabilities, cfg.capabilities or {})
        vim.lsp.config(server, cfg)
        vim.lsp.enable(server)
      end

      require("user.lsp").update_diagnostics()
      require("mason-lspconfig").setup({ ensure_installed = vim.tbl_keys(servers) })
    end,
    -- stylua: ignore
    keys = require("user.lsp").keymaps,
  },

  { -- managing & installing LSP servers, linters & formatters
    "mason-org/mason.nvim",
    dependencies = {
      "WhoIsSethDaniel/mason-tool-installer.nvim",
    },
    opts = {
      ui = {
        border = User.get_config("ui.border"),
        icons = {
          package_installed = Icon.ui.Check,
          package_pending = Icon.ui.Sync,
          package_uninstalled = Icon.ui.Close,
        },
      },
      log_level = vim.log.levels.INFO,
      max_concurrent_installers = 4,
    },
    keys = { { "<Leader>e2", "<cmd>Mason<CR>", desc = "Mason info" } },
    config = function(_, opts)
      require("mason").setup(opts)
      local linter = {
        "jsonlint",
        "markdown_oxide",
        "markdownlint",
        "markuplint",
        "stylelint",
        "yamllint",
      }
      local formatter = {
        "oxfmt", -- prettier replacement
        "shfmt",
        "stylua",
        "html",
      }
      require("mason-tool-installer").setup({
        -- loads formatter and linter
        ensure_installed = vim.list_extend(vim.list_extend({}, linter), formatter),
        auto_update = true,
      })
    end,
  },
}
