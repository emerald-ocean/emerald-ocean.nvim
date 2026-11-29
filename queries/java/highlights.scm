;; extends

; jdtls sends these as modifiers, which VS Code colours like keywords.
([
  "class"
  "interface"
  "enum"
  "record"
] @keyword
  (#set! priority 105))

("@interface" @attribute
  (#set! priority 106))

(string_literal
  [
    "\""
    "\"\"\""
  ] @string.quote
  (#set! priority 105))

(switch_label
  (identifier) @keyword
  (#eq? @keyword "default")
  (#set! priority 105))

([
  (break_statement
    (identifier) @label)
  (continue_statement
    (identifier) @label)
]
  (#set! priority 105))

; The colon of an enhanced for reads like `in`.
(enhanced_for_statement
  ":" @keyword.repeat
  (#set! priority 105))
