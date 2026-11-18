;; extends

(string
  [
    "\""
    "'"
  ] @string.quote
  (#set! priority 105))

(template_string
  "`" @string.quote
  (#set! priority 105))

(template_substitution
  [
    "${"
    "}"
  ] @string.special
  (#set! priority 105))

(lexical_declaration
  [
    "const"
    "let"
  ] @keyword.declaration
  (#set! priority 105))

(variable_declaration
  "var" @keyword.declaration
  (#set! priority 105))

(for_in_statement
  [
    "const"
    "let"
    "var"
  ] @keyword.declaration
  (#set! priority 105))

((identifier) @variable
  (#any-of? @variable "console" "document" "window")
  (#set! priority 105))

(import_clause
  (identifier) @variable.import
  (#set! priority 105))

(import_specifier
  [
    name: (identifier)
    alias: (identifier)
  ] @variable.import
  (#set! priority 105))

(namespace_import
  (identifier) @variable.import
  (#set! priority 105))

(meta_property
  "meta" @variable.member
  (#set! priority 105))

(meta_property
  "target" @function
  (#set! priority 105))

(import_specifier
  name: (string
    [
      "\""
      "'"
    ] @string)
  (#set! priority 106))

(namespace_export
  (identifier) @variable
  (#set! priority 105))
