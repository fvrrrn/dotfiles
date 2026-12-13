local M = {}

function M.read(buf, uri)
  local client = vim.lsp.get_clients({ name = "kotlin_lsp" })[1]
  assert(client and client.initialized, "Kotlin LSP is not ready to load " .. uri)
  -- Navigation needs the contents before Neovim positions the cursor.
  local response, err = client:request_sync("workspace/executeCommand", {
    command = "decompile",
    arguments = { uri },
  }, 10000)
  local result = response and response.result
  assert(result and type(result.code) == "string",
    "Could not load Kotlin library source: " .. vim.inspect(err or (response and response.err)))
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(result.code, "\n", { plain = true }))
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = result.language or "kotlin"
  vim.bo[buf].modified = false
  vim.bo[buf].readonly = true
  vim.bo[buf].modifiable = false
end

function M.setup()
  vim.api.nvim_create_autocmd("BufReadCmd", {
    group = vim.api.nvim_create_augroup("kotlin_virtual_documents", { clear = true }),
    pattern = { "jar:/*", "jrt:/*" },
    callback = function(ev) M.read(ev.buf, ev.match) end,
    desc = "Load Kotlin library sources through JetBrains LSP",
  })
end

return M
