---@param client "opencode" | "lmstudio"
---@return table
local function ai_client_config(client)
    local presets = {
        opencode = {
            api_key = function() return vim.env.OPENCODE_GO_API_KEY or vim.env.OPENCODE_API_KEY end,
            end_point = "https://opencode.ai/zen/v1/chat/completions",
            model = "gemini-3.5-flash-lite",
            name = "OpenCode",
            stream = true,
        },
        lmstudio = {
            api_key = "TERM",
            end_point = "http://127.0.0.1:1234/v1/chat/completions",
            model = "gemma-4-e4b",
            name = "LM Studio",
        },
    }

    return {
        provider = "openai_compatible",
        provider_options = {
            openai_compatible = vim.tbl_deep_extend("force", presets[client], {
                optional = {
                    max_tokens = 256,
                    top_p = 0.9,
                    reasoning_effort = "none",
                },
            }),
        },
        duet = {
            provider = "openai_compatible",
            request_timeout = 15,
            provider_options = {
                openai_compatible = vim.tbl_deep_extend("force", presets[client], {
                    optional = {
                        -- Duet requires the full rewritten editable region
                        max_tokens = 2048,
                        reasoning_effort = "none",
                    },
                }),
            },
        },
    }
end

return {
  "milanglacier/minuet-ai.nvim",
  event = "BufReadPre",
  init = function() vim.api.nvim_set_hl(0, "MinuetVirtualText", { link = "CmpGhostText" }) end,
  opts = vim.tbl_deep_extend("force", {
    n_completions = 1,
    context_window = 16000,
    throttle = 1000,
    debounce = 400,
    request_timeout = 4,
    virtualtext = {
      auto_trigger_ft = { "lua", "javascript", "typescript", "ruby", "eruby", "html", "css" },
      auto_trigger_ignore_ft = {
        "",
        "NvimTree",
        "TelescopePrompt",
        "gitcommit",
        "markdown",
        "help",
        "lazy",
        "mason",
      },
      keymap = {
        accept = "<C-CR>",
        accept_line = "<A-l>",
        accept_word = "<A-w>",
        accept_n_lines = "<A-z>",
        prev = "<A-[>",
        next = "<A-]>",
        dismiss = "<A-x>",
      },
      show_on_completion_menu = false,
    },
    presets = {
      deepseek = {
        provider = "openai_compatible",
        provider_options = {
          openai_compatible = {
            model = "deepseek-v4.1-flash",
            end_point = "https://opencode.ai/zen/v1/chat/completions",
            api_key = function() return vim.env.OPENCODE_GO_API_KEY or vim.env.OPENCODE_API_KEY end,
            name = "OpenCode",
            optional = {
              max_tokens = 256,
              top_p = 0.9,
              reasoning_effort = "none",
            },
          },
        },
      },
      lmstudio = {
        provider = "openai_compatible",
        provider_options = {
          openai_compatible = {
            model = "gemma-4-e4b",
            end_point = "http://127.0.0.1:1234/v1/chat/completions",
            api_key = "TERM",
            name = "LM Studio",
            optional = {
              max_tokens = 256,
              top_p = 0.9,
              thinking = { type = "disabled" },
            },
          },
        },
      },
    },
  }, ai_client_config("opencode")),
  keys = {
    { "<Leader>mp", "<cmd>Minuet duet predict<CR>", mode = { "n", "v" }, desc = "[minuet] Duet predict" },
    { "<Leader>ma", "<cmd>Minuet duet apply<CR>", mode = { "n", "v" }, desc = "[minuet] Duet apply" },
    { "<Leader>md", "<cmd>Minuet duet dismiss<CR>", mode = { "n", "v" }, desc = "[minuet] Duet dismiss" },
    { "<Leader>mt", "<cmd>Minuet duet toggle<CR>", mode = { "n" }, desc = "[minuet] Duet toggle auto" },
  },
}
