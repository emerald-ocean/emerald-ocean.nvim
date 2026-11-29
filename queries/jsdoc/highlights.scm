;; extends

; Doc comment tags like annotations, the names they introduce like variables.
((tag_name) @comment.tag
  (#set! priority 105))

([
  "{"
  "}"
] @comment.tag.bracket
  (#set! priority 105))

([
  (type)
  (identifier)
] @comment.tag.name
  (#set! priority 105))
