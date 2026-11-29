-- Colours parts of strings that tree-sitter and language servers see as plain string text: the
-- quotes inside Go struct tags (`json:"name"`), Zig format placeholders, and route placeholders in
-- JavaScript, TypeScript and Go paths (/:id, /$id, /$(id), /{id}), coloured like ${}
-- interpolation. They are marked with extmarks.
local M = {}

local ns = vim.api.nvim_create_namespace("emerald-ocean.strings")
local group = vim.api.nvim_create_augroup("emerald-ocean.strings", { clear = true })

-- Each scan returns { first byte, last byte, highlight group } ranges within the node's text.
local function struct_tag_quotes(text)
  local marks = {}
  for open, close in text:gmatch('[^%s:"`]+:()"[^"]*()"') do
    table.insert(marks, { open, open, "@string.quote.go" })
    table.insert(marks, { close, close, "@string.quote.go" })
  end
  return marks
end

-- Zig format placeholders ({s}, {d}, {any}, {d:.2}), coloured like format verbs elsewhere.
local function zig_placeholders(text)
  local marks = {}
  for open, close in text:gmatch('(){[^{}%s"]*}()') do
    if text:sub(open - 1, open - 1) ~= "{" then
      table.insert(marks, { open, close - 1, "@character.printf" })
    end
  end
  return marks
end

local function route_placeholders(text)
  local marks = {}
  local slash = text:find("/", 1, true)
  while slash do
    local i = slash + 1
    local name, stop = text:match("^%$%(()[%a_][%w_]*()%)", i)
    -- {name}, {name...} and {name:regex}, as in net/http, chi and gorilla/mux.
    local brace, after, rest, close = text:match("^{()[%a_][%w_]*()([^}]*)}()", i)
    if brace and not (rest == "" or rest == "..." or rest:sub(1, 1) == ":") then
      brace = nil
    end
    if name then
      table.insert(marks, { i, i + 1, "@string.special" })
      table.insert(marks, { name, stop - 1, "@string.placeholder" })
      table.insert(marks, { stop, stop, "@string.special" })
    elseif brace then
      table.insert(marks, { i, i, "@string.special" })
      table.insert(marks, { brace, after - 1, "@string.placeholder" })
      table.insert(marks, { after, close - 1, "@string.special" })
    else
      name, stop = text:match("^[:$]()[%a_][%w_]*()", i)
      if name then
        table.insert(marks, { i, i, "@string.special" })
        table.insert(marks, { name, stop - 1, "@string.placeholder" })
      end
    end
    slash = text:find("/", i, true)
  end
  return marks
end

local ecma = { { query = "(string_fragment) @text", scan = route_placeholders } }
local rules = {
  go = {
    { query = "(field_declaration tag: (raw_string_literal) @text)", scan = struct_tag_quotes },
    { query = "[(interpreted_string_literal) (raw_string_literal)] @text", scan = route_placeholders },
  },
  zig = { { query = "(string (string_content) @text)", scan = zig_placeholders } },
  javascript = ecma,
  typescript = ecma,
  tsx = ecma,
}

local function update(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
  local ok, parser = pcall(vim.treesitter.get_parser, buf, lang)
  if not rules[lang] or not ok or not parser then
    return
  end
  local root = parser:parse()[1]:root()
  for _, rule in ipairs(rules[lang]) do
    rule.parsed = rule.parsed or vim.treesitter.query.parse(lang, rule.query)
    for _, node in rule.parsed:iter_captures(root, buf) do
      local row, col = node:range()
      local text = vim.treesitter.get_node_text(node, buf)
      -- Byte offset of each line of the text, so a range can be turned into a row and column.
      local starts = { 1 }
      for nl in text:gmatch("()\n") do
        table.insert(starts, nl + 1)
      end
      for _, mark in ipairs(rule.scan(text)) do
        local line = 1
        while starts[line + 1] and starts[line + 1] <= mark[1] do
          line = line + 1
        end
        local start_col = (line == 1 and col or 0) + mark[1] - starts[line]
        vim.api.nvim_buf_set_extmark(buf, ns, row + line - 1, start_col, {
          end_col = start_col + mark[2] - mark[1] + 1,
          hl_group = mark[3],
          priority = 130,
        })
      end
    end
  end
end

local function attach(buf)
  vim.api.nvim_create_autocmd({ "BufEnter", "TextChanged", "TextChangedI" }, {
    group = group,
    buffer = buf,
    callback = function()
      update(buf)
    end,
  })
  update(buf)
end

local filetypes = {
  "go",
  "javascript",
  "javascriptreact",
  "typescript",
  "typescriptreact",
  "zig",
}

function M.setup()
  vim.api.nvim_clear_autocmds({ group = group })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = filetypes,
    callback = function(ev)
      attach(ev.buf)
    end,
  })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      if vim.g.colors_name ~= "emerald-ocean" then
        vim.api.nvim_clear_autocmds({ group = group })
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
        end
      end
    end,
  })
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.tbl_contains(filetypes, vim.bo[buf].filetype) then
      attach(buf)
    end
  end
end

return M
