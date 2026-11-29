;; extends

; Doc comment tags like annotations, the names they introduce like variables.
((tag_name) @comment.tag
  (#set! priority 105))

(param_tag
  [
    "<"
    ">"
  ] @comment.tag.bracket
  (#set! priority 105))

(description
  [
    "{"
    "}"
  ] @comment.tag.bracket
  (#set! priority 105))

([
  (param_tag
    (identifier) @comment.tag.name)
  (type_parameter
    (identifier) @comment.tag.name)
  (type
    (identifier) @comment.tag.name)
  (reference
    (_
      (identifier) @comment.tag.name))
]
  (#set! priority 105))
