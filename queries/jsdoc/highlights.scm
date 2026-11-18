;; extends

((tag_name) @punctuation.bracket
  (#set! priority 105))

((tag_name) @keyword.declaration
  (#offset! @keyword.declaration 0 1 0 0)
  (#set! priority 106))

([
  "{"
  "}"
] @punctuation.bracket
  (#set! priority 105))

((type) @type
  (#set! priority 105))

((identifier) @variable
  (#set! priority 105))
