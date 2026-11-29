;; extends

(let_declaration
  "let" @keyword.declaration
  (#set! priority 105))

(string_literal
  "\"" @string.quote
  (#set! priority 105))

((raw_string_literal) @string.quote
  (#set! priority 104))

(raw_string_literal
  (string_content) @string
  (#set! priority 105))

(lifetime
  "'" @attribute
  (#set! priority 105))

([
  (crate)
  (super)
  (self)
] @keyword
  (#set! priority 105))

("_" @variable
  (#set! priority 105))

((remaining_field_pattern) @operator
  (#set! priority 105))

(use_wildcard
  "*" @operator
  (#set! priority 105))

((fragment_specifier) @type.builtin
  (#set! priority 105))

((token_tree
  (identifier) @function.call
  .
  (token_tree) @_args)
  (#lua-match? @_args "^%(")
  (#set! priority 105))

(let_condition
  "let" @keyword.declaration
  (#set! priority 105))

(closure_parameters
  "|" @punctuation.bracket.closure
  (#set! priority 105))
