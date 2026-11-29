;; extends

(template_literal_type
  "`" @string.quote
  (#set! priority 105))

(template_type
  [
    "${"
    "}"
  ] @string.special
  (#set! priority 105))

(literal_type
  [
    (null)
    (undefined)
  ] @type.builtin
  (#set! priority 105))
