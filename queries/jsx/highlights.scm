;; extends

(jsx_opening_element
  name: (member_expression
    "." @tag.builtin)
  (#set! priority 105))

(jsx_closing_element
  name: (member_expression
    "." @tag.builtin)
  (#set! priority 105))

(jsx_self_closing_element
  name: (member_expression
    "." @tag.builtin)
  (#set! priority 105))
