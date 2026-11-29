;; extends

((backslash_escape) @string.escape
  (#set! priority 105))

([
  (entity_reference)
  (numeric_character_reference)
] @character.special
  (#set! priority 105))
