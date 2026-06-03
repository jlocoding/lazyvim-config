return {
  "neovim/nvim-lspconfig",
  event = "LazyFile",
  dependencies = {
    "yioneko/nvim-vtsls",
  },
  opts = function(_, opts)
    opts.servers = opts.servers or {}
    opts.servers["*"] = opts.servers["*"] or {}
    opts.servers["*"].keys = {
      { "gd", "<cmd>Lspsaga peek_definition<CR>", desc = "Peek Definition", has = "definition" },
      { "gr", false },
      { "gI", false },
      { "gy", false },
      { "K", false },
      { "<c-k>", false },
      { "<leader>ca", false },
      { "<leader>cA", false },
      { "<leader>cr", false },
    }

    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(event)
        local buffer = event.buf

        local map = function(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, {
            buffer = buffer,
            silent = true,
            noremap = true,
            desc = desc,
          })
        end

        map("gf", "<cmd>Lspsaga finder<CR>", "Lspsaga Finder")
        map("gd", "<cmd>Lspsaga peek_definition<CR>", "Peek Definition")
        map("gi", "<cmd>Lspsaga finder imp<CR>", "Implementation")
        map("<leader>ca", "<cmd>Lspsaga code_action<CR>", "Code Action")
        map("<leader>rn", "<cmd>Lspsaga rename<CR>", "Rename")
        map("<leader>D", "<cmd>Lspsaga show_workspace_diagnostics<CR>", "Workspace Diagnostics")
        map("<leader>d", "<cmd>Lspsaga show_line_diagnostics<CR>", "Line Diagnostics")
        map("[d", "<cmd>Lspsaga diagnostic_jump_prev<CR>", "Previous Diagnostic")
        map("]d", "<cmd>Lspsaga diagnostic_jump_next<CR>", "Next Diagnostic")
        map("K", "<cmd>Lspsaga hover_doc<CR>", "Hover")
        map("<leader>oo", "<cmd>Lspsaga outline<CR>", "Outline")
      end,
    })

    -- Snacks.util.lsp.on_attach(function(_, buffer)
    --   local map_opts = { noremap = true, silent = true, buffer = buffer }
    --   keymap.set("n", "gf", "<cmd>Lspsaga finder<CR>", map_opts) -- Show LSP methods search results
    --   -- keymap.set("n", "gD", "<Cmd>lua vim.lsp.buf.definition()<CR>", opts) -- jump directly to definition
    --   keymap.set("n", "gd", "<cmd>Lspsaga peek_definition<CR>", map_opts) -- see definition and make edits in window
    --   keymap.set("n", "gi", "<cmd>Lspsaga finder imp<CR>", map_opts) -- Search and preview implementation of interfaces
    --   keymap.set("n", "<leader>ca", "<cmd>Lspsaga code_action<CR>", map_opts) -- see available code actions
    --   keymap.set("n", "<leader>rn", "<cmd>Lspsaga rename<CR>", map_opts) -- smart rename
    --   keymap.set("n", "<leader>D", "<cmd>Lspsaga show_workspace_diagnostics<CR>", map_opts) -- show  diagnostics for line
    --   keymap.set("n", "<leader>d", "<cmd>Lspsaga show_line_diagnostics<CR>", map_opts) -- show diagnostics for cursor
    --   keymap.set("n", "[d", "<cmd>Lspsaga diagnostic_jump_prev<CR>", map_opts) -- jump to previous diagnostic in buffer
    --   keymap.set("n", "]d", "<cmd>Lspsaga diagnostic_jump_next<CR>", map_opts) -- jump to next diagnostic in buffer
    --   keymap.set("n", "K", "<cmd>Lspsaga hover_doc<CR>", map_opts) -- show documentation for what is under cursor
    --   keymap.set("n", "<leader>oo", "<cmd>Lspsaga outline<CR>", map_opts) -- see outline on right hand si
    -- end)

    -- options for vim.diagnostic.config()
    ---@type vim.diagnostic.Opts
    opts.diagnostics = {
      underline = true,
      update_in_insert = false,
      virtual_text = {
        spacing = 4,
        source = "if_many",
        prefix = "●",
        -- this will set set the prefix to a function that returns the diagnostics icon based on the severity
        -- this only works on a recent 0.10.0 build. Will be set to "●" when not supported
        -- prefix = "icons",
      },
      severity_sort = true,
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = LazyVim.config.icons.diagnostics.Error,
          [vim.diagnostic.severity.WARN] = LazyVim.config.icons.diagnostics.Warn,
          [vim.diagnostic.severity.HINT] = LazyVim.config.icons.diagnostics.Hint,
          [vim.diagnostic.severity.INFO] = LazyVim.config.icons.diagnostics.Info,
        },
      },
    }

    -- Enable this to enable the builtin LSP inlay hints on Neovim >= 0.10.0
    -- Be aware that you also will need to properly configure your LSP server to
    -- provide the inlay hints.
    opts.inlay_hints = {
      enabled = true,
      exclude = {}, -- filetypes for which you don't want to enable inlay hints
    }

    -- Enable this to enable the builtin LSP code lenses on Neovim >= 0.10.0
    -- Be aware that you also will need to properly configure your LSP server to
    -- provide the code lenses.
    opts.codelens = {
      enabled = false,
    }

    -- Enable lsp cursor word highlighting
    opts.document_highlight = {
      enabled = true,
    }

    -- add any global capabilities here
    opts.servers = opts.servers or {}
    opts.servers["*"] = opts.servers["*"] or {}
    opts.servers["*"].capabilities = vim.tbl_deep_extend("force", opts.servers["*"].capabilities or {}, {
      workspace = {
        fileOperations = {
          didRename = true,
          willRename = true,
        },
      },
    })

    -- options for vim.lsp.buf.format
    -- `bufnr` and `filter` is handled by the LazyVim formatter,
    -- but can be also overridden when specified
    opts.format = {
      formatting_options = nil,
      timeout_ms = nil,
    }

    -- LSP Server Settings
    ---@type lspconfig.options
    opts.servers = vim.tbl_deep_extend("force", opts.servers or {}, {
      tsserver = { enabled = false },
      ts_ls = { enabled = false },

      vtsls = {
        keys = {
          {
            "<leader>oi",
            function()
              require("vtsls").commands.organize_imports(0)
            end,
            desc = "Organize Imports",
          },
          {
            "<leader>ru",
            function()
              require("vtsls").commands.remove_unused()
            end,
            desc = "Remove unused",
          },
        },
      },

      tailwindcss = {},
      helm_ls = {},
      yamlls = {},
    })

    -- you can do any additional lsp server setup here
    -- return true if you don't want this server to be setup with lspconfig
    ---@type table<string, fun(server:string, opts:_.lspconfig.options):boolean?>
    opts.setup = opts.setup or {}

    opts.setup.tailwindcss = function(_, server_opts)
      local original_on_attach = server_opts.on_attach

      server_opts.on_attach = function(client, bufnr)
        if original_on_attach then
          original_on_attach(client, bufnr)
        end

        require("tailwindcss-colors").buf_attach(bufnr)
      end
    end

    return opts
  end,
}
