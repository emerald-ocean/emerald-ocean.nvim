;; extends

(string
  "\"" @string.quote
  (#set! priority 105))

("export" @keyword
  (#set! priority 105))

(expansion
  [
    (word)
    (concatenation)
  ] @variable
  (#set! priority 105))

(c_style_for_statement
  (_
    (word) @variable)
  (#set! priority 105))

(subscript
  index: (word) @operator
  (#any-of? @operator "@" "*")
  (#set! priority 105))

(file_redirect
  (number) @operator.flow
  (#set! priority 105))

; Expansions and substitutions are interpolation, coloured like ${} in JavaScript template literals.
(simple_expansion
  "$" @string.special
  (#set! priority 105))

(expansion
  [
    "${"
    "}"
  ] @string.special
  (#set! priority 105))

(command_substitution
  [
    "$("
    ")"
    "`"
  ] @string.special
  (#set! priority 105))

(arithmetic_expansion
  "$((" @string.special
  (#set! priority 105))

(arithmetic_expansion
  "$(("
  "))" @string.special
  (#set! priority 105))

(process_substitution
  [
    "<("
    ">("
    ")"
  ] @string.special
  (#set! priority 105))

(command
  argument: (word) @variable.parameter.option
  (#lua-match? @variable.parameter.option "^%-")
  (#set! priority 105))

; Pipes, command lists and redirects are a script's control flow.
(pipeline
  [
    "|"
    "|&"
  ] @operator.flow
  (#set! priority 105))

(list
  [
    "&&"
    "||"
  ] @operator.flow
  (#set! priority 105))

(file_redirect
  [
    ">"
    ">>"
    "&>"
    "&>>"
    "<"
    ">&"
    "<&"
    ">|"
  ] @operator.flow
  (#set! priority 105))

(herestring_redirect
  "<<<" @operator.flow
  (#set! priority 105))

(declaration_command
  (word) @variable.parameter.option
  (#lua-match? @variable.parameter.option "^%-")
  (#set! priority 105))

; $?, $@ and the like are values; UPPER_CASE names are variables like any other.
((special_variable_name) @constant.builtin
  (#set! priority 105))

(command
  argument: (concatenation
    .
    (word) @variable.parameter.option
    (#lua-match? @variable.parameter.option "^%-"))
  (#set! priority 105))
