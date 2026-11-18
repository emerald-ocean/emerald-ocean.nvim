;; extends

((string) @injection.content
  (#lua-match? @injection.content "^'[ \t]*[%[{].*[%]}][ \t]*'$")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.include-children)
  (#set! injection.language "json"))

((template_string) @injection.content
  (#lua-match? @injection.content "^`[ \t]*[%[{]")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.include-children)
  (#set! injection.language "json"))

((string_fragment) @injection.content
  (#lua-match? @injection.content "%%")
  (#set! injection.language "printf"))
