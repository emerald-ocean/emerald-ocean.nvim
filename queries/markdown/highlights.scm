;; extends

((task_list_marker_checked) @markup.list.checked.mark
  (#offset! @markup.list.checked.mark 0 1 0 -1)
  (#set! priority 105))

; Body text, a step lighter than the editor's plain text; everything else is captured above it.
([
  (paragraph)
  (pipe_table_cell)
] @markup.text
  (#set! priority 99))

(block_quote
  (paragraph) @markup.quote
  (#set! priority 100))

; Setext headings: the === or --- underline in emerald3, the text as body text. VS Code reads one
; line at a time and cannot tell the text is a heading before it reaches the underline.
([
  (setext_h1_underline)
  (setext_h2_underline)
] @markup.heading.setext
  (#set! priority 105))

(setext_heading
  (paragraph) @markup.text.setext
  (#set! priority 105))
