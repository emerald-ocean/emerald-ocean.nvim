;; extends

("error" @keyword.type
  (#set! priority 105))

("export" @keyword.modifier
  (#set! priority 105))

((builtin_identifier) @function.builtin
  (#any-of? @function.builtin "@import" "@cImport")
  (#set! priority 105))

((identifier) @variable
  (#eq? @variable "_")
  (#set! priority 105))

(character
  (escape_sequence) @character
  (#set! priority 105))

(payload
  "|" @punctuation.bracket.closure
  (#set! priority 105))
