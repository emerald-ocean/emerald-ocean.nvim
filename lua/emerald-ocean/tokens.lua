-- Colours semantic tokens by a combination of modifiers, which highlight groups cannot express.
-- Constants glow (biolume3), each by its server's notion of a constant: gopls readonly variables
-- except builtins (nil, true, iota stay emerald like other languages' literals), rust-analyzer
-- consts and statics except `static mut`, jdtls `static final` fields, and zls container-level
-- `const` values.
local M = {}

local group = vim.api.nvim_create_augroup("emerald-ocean.tokens", { clear = true })

local constant = {
  go = function(t)
    return t.type == "variable" and t.modifiers.readonly and not t.modifiers.defaultLibrary
  end,
  rust = function(t)
    return t.type == "const" or (t.type == "static" and not t.modifiers.mutable)
  end,
  java = function(t)
    return t.type == "property" and t.modifiers.readonly and t.modifiers.static
  end,
  zig = function(t)
    return t.type == "variable" and t.modifiers.static and not t.modifiers.mutable
  end,
}

function M.setup()
  vim.api.nvim_clear_autocmds({ group = group })
  vim.api.nvim_create_autocmd("LspTokenUpdate", {
    group = group,
    callback = function(ev)
      local ft = vim.bo[ev.buf].filetype
      local token = ev.data.token
      if constant[ft] and constant[ft](token) then
        vim.lsp.semantic_tokens.highlight_token(token, ev.buf, ev.data.client_id, "@constant." .. ft)
      end
    end,
  })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      if vim.g.colors_name ~= "emerald-ocean" then
        vim.api.nvim_clear_autocmds({ group = group })
      end
    end,
  })
end

return M
