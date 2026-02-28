-- Push pylsp settings on attach, in case mason starts the server before
-- lspconfig.setup() is called (which would leave settings as vim.empty_dict()).
local settings = {
  pylsp = {
    plugins = {
      pycodestyle = { enabled = false },
      pyflakes    = { enabled = true },
      pylsp_mypy  = { enabled = false },
    },
  },
}

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client then
      return
    end
    if client.name == "pylsp" then
      client.notify("workspace/didChangeConfiguration", { settings = settings })
    end
  end,
})
