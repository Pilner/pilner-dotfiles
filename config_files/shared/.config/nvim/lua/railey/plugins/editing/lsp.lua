return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"williamboman/mason.nvim",
		"williamboman/mason-lspconfig.nvim",
	},
	config = function()
		-- Enable showing errors/warnings while in insert mode
		vim.diagnostic.config({
			update_in_insert = true,
		})

		vim.api.nvim_create_autocmd("CursorHold", {
			callback = function()
				vim.diagnostic.open_float(nil, {
					focusable = false, -- Prevents your cursor from jumping into the window
					close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
					source = "always", -- Shows which LSP sent the error (e.g., gopls)
					prefix = " ",
				})
			end,
		})

		vim.api.nvim_create_autocmd("LspAttach", {
			desc = "LSP actions",
			callback = function(event)
				local opts = { buffer = event.buf }
				local client = vim.lsp.get_client_by_id(event.data.client_id)
				client.server_capabilities.semanticTokensProvider = nil
				vim.keymap.set("n", "gd", function()
					require("snacks").picker.lsp_definitions()
				end, { desc = "Go to Definition" }, opts)
				vim.keymap.set("n", "gD", function()
					require("snacks").picker.lsp_declarations()
				end, { desc = "Go to Declaration" }, opts)
				vim.keymap.set("n", "gri", function()
					require("snacks").picker.lsp_implementations()
				end, { desc = "Go to Implementation" }, opts)
				vim.keymap.set("n", "grt", function()
					require("snacks").picker.lsp_type_definitions()
				end, { desc = "Go to Type Definition" }, opts)
				vim.keymap.set("n", "grr", function()
					require("snacks").picker.lsp_references()
				end, { desc = "Go to References" }, opts)
				vim.keymap.set("n", "gs", vim.lsp.buf.signature_help, opts)
				vim.keymap.set("n", "<F2>", vim.lsp.buf.rename, opts)
				vim.keymap.set({ "n", "x" }, "<F3>", function()
					vim.lsp.buf.format({ async = true })
				end, opts)
				vim.keymap.set("n", "<F4>", vim.lsp.buf.code_action, opts)

				vim.keymap.set("n", "]d", function()
					vim.diagnostic.goto_next()
				end, { desc = "Jump to next diagnostic" }, opts)

				vim.keymap.set("n", "[d", function()
					vim.diagnostic.goto_prev()
				end, { desc = "Jump to previous diagnostic" }, opts)

				vim.keymap.set("n", "]e", function()
					vim.diagnostic.goto_next({ severity = vim.diagnostic.severity.ERROR })
				end, { desc = "Jump to next error" }, opts)

				vim.keymap.set("n", "[e", function()
					vim.diagnostic.goto_prev({ severity = vim.diagnostic.severity.ERROR })
				end, { desc = "Jump to previous error" }, opts)

				vim.keymap.set("n", "]w", function()
					vim.diagnostic.goto_next({ severity = vim.diagnostic.severity.WARN })
				end, { desc = "Jump to next warning" }, opts)

				vim.keymap.set("n", "[w", function()
					vim.diagnostic.goto_prev({ severity = vim.diagnostic.severity.WARN })
				end, { desc = "Jump to previous warning" }, opts)

				vim.keymap.set("n", "<leader>dc", function()
					local diags = vim.diagnostic.get(0, { lnum = vim.fn.line(".") - 1 })
					if #diags > 0 then
						vim.fn.setreg("+", diags[1].message)
						vim.notify("Copied: " .. diags[1].message, vim.log.levels.INFO)
					end
				end, { buffer = event.buf, desc = "Copy diagnostic message" })
			end,
		})

		require("mason").setup()

		-- Tell our LSP servers that we support advanced autocomplete capabilities.
		-- The "*" wildcard applies these defaults to every server config.
		vim.lsp.config("*", {
			capabilities = require("cmp_nvim_lsp").default_capabilities(),
		})

		-- Per-server overrides are merged on top of the wildcard/shipped config.
		vim.lsp.config("gopls", {
			settings = {
				gopls = {
					gofumpt = true, -- Tells gopls to use gofumpt instead of standard gofmt
				},
			},
		})

		require("mason-lspconfig").setup({
			ensure_installed = { "gopls" },

			-- Every server installed via Mason is enabled automatically.
			-- Set to false (or an explicit include/exclude list) to opt out.
			automatic_enable = true,
		})
	end,
}
