;; extends

(string
  "\"" @string.quote
  (#set! priority 105))

(raw_string
  "'" @string.quote
  (#set! priority 105))

("export" @keyword
  (#set! priority 105))

; Like bash: $1, $@ and $? are values, not builtins.
((special_variable_name) @constant.builtin
  (#set! priority 105))

((expansion_style) @operator
  (#set! priority 105))

(expansion_default
  [
    ":-"
    ":+"
    ":="
    ":?"
  ] @operator
  (#set! priority 105))

(expansion_default_list
  (word) @variable
  (#set! priority 105))

(array
  (word) @string
  (#set! priority 105))

(array
  (word) @number
  (#lua-match? @number "^[%d.]+$")
  (#set! priority 106))

(arithmetic_expansion
  [
    (word) @variable
    (binary_expression
      (word) @variable)
  ]
  (#set! priority 105))

(expansion_default_list
  (concatenation
    (word) @variable)
  (#set! priority 105))

; Expansions and substitutions are interpolation, coloured like ${} in JavaScript template literals.
(variable_ref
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

; $1, $2: positional parameters are variables, as in bash.
((special_variable_name) @variable
  (#lua-match? @variable "^%d+$")
  (#set! priority 106))

(declaration_command
  (word) @variable.parameter.option
  (#lua-match? @variable.parameter.option "^%-")
  (#set! priority 105))

(command
  argument: (concatenation
    .
    (word) @variable.parameter.option
    (#lua-match? @variable.parameter.option "^%-"))
  (#set! priority 105))
