-- Colours parts of strings that tree-sitter and language servers see as plain string text: the
-- quotes inside Go struct tags (`json:"name"`), the quotes of single-quoted shell strings (one
-- tree-sitter token, so a capture would hide the printf and trap injections inside), escapes in
-- shell strings, Zig format placeholders, GitHub Actions expressions in YAML, closing TOML triple
-- quotes, HTML comment markers, and route placeholders in JavaScript, TypeScript and Go paths
-- (/:id, /$id, /$(id), /{id}), coloured like ${} interpolation. They are marked with extmarks.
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

local function quote_ends(text)
  local open = text:sub(1, 1) == "$" and 2 or 1
  return { { 1, open, "@string.quote" }, { #text, #text, "@string.quote" } }
end

-- Escapes in shell strings, which tree-sitter keeps inside the string text. len(text, i) gives the
-- length of the escape starting with the backslash at i, or nil when it is not one.
local function escapes(len)
  return function(text)
    local marks = {}
    local i = text:find("\\", 1, true)
    while i do
      local n = len(text, i)
      if n then
        table.insert(marks, { i, i + n - 1, "@string.escape" })
      end
      i = text:find("\\", i + (n or 1), true)
    end
    return marks
  end
end

-- In double quotes, a backslash only escapes \ " $ and `.
local double_quoted = escapes(function(text, i)
  return text:sub(i + 1, i + 1):match('[\\"$`]') and 2
end)

-- In $'...': \n and the like, \xHH, \uHHHH, \UHHHHHHHH, \nnn and \cX.
local ansi_c = escapes(function(text, i)
  local rest = text:sub(i + 1)
  local m = rest:match("^x%x%x?")
    or rest:match("^u%x%x?%x?%x?")
    or rest:match("^U%x%x?%x?%x?%x?%x?%x?%x?")
    or rest:match("^[0-7][0-7]?[0-7]?")
    or rest:match("^c.")
    or rest:match("^.")
  return m and #m + 1
end)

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

-- GitHub Actions expressions (${{ env.NAME }}): interpolation markers, names like variables.
local function github_expressions(text)
  local marks = {}
  for open, close in text:gmatch("()%${{.-()}}") do
    table.insert(marks, { open, open + 2, "@string.special" })
    local i = open + 3
    while i < close do
      local quoted = text:match("^'[^']*'", i)
      local name = text:match("^[%a_][%w_-]*", i)
      local other = text:match("^[^%w_%s']+", i)
      local part = quoted or name or other
      if part then
        table.insert(
          marks,
          { i, i + #part - 1, quoted and "@string" or name and "@variable.github" or "@punctuation.delimiter" }
        )
        i = i + #part
      else
        i = i + 1
      end
    end
    table.insert(marks, { close, close + 1, "@string.special" })
  end
  return marks
end

-- TOML multi-line strings: tree-sitter has a node for the opening """ or ''' but not the closing one.
local function closing_triple_quote(text)
  local open = text:sub(1, 3)
  if (open == '"""' or open == "'''") and #text >= 6 then
    return { { #text - 2, #text, "@string.quote" } }
  end
  return {}
end

-- HTML comment markers (<!-- -->), which tree-sitter keeps inside the comment.
local function comment_markers(text)
  local marks = {}
  for open, close in text:gmatch("()<!%-%-.-()%-%->") do
    table.insert(marks, { open, open + 3, "@comment.delimiter" })
    table.insert(marks, { close, close + 2, "@comment.delimiter" })
  end
  return marks
end

local function ansi_c_string(text)
  return vim.list_extend(quote_ends(text), ansi_c(text:sub(1, -2)))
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
local shell = {
  { query = "(raw_string) @text", scan = quote_ends },
  { query = "(ansi_c_string) @text", scan = ansi_c_string },
  { query = "(string_content) @text", scan = double_quoted },
}
-- zsh gives the quotes of single-quoted strings their own nodes.
local zsh = {
  { query = "(ansi_c_string) @text", scan = ansi_c_string },
  { query = "(string_content) @text", scan = double_quoted },
}
local rules = {
  go = {
    { query = "(field_declaration tag: (raw_string_literal) @text)", scan = struct_tag_quotes },
    { query = "[(interpreted_string_literal) (raw_string_literal)] @text", scan = route_placeholders },
  },
  bash = shell,
  zsh = zsh,
  toml = { { query = "(string) @text", scan = closing_triple_quote } },
  yaml = { { query = "[(string_scalar) (double_quote_scalar) (block_scalar)] @text", scan = github_expressions } },
  html = { { query = "(comment) @text", scan = comment_markers } },
  markdown = { { query = "(html_block) @text", scan = comment_markers } },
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
  "sh",
  "bash",
  "zsh",
  "javascript",
  "javascriptreact",
  "typescript",
  "typescriptreact",
  "zig",
  "yaml",
  "toml",
  "html",
  "markdown",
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
