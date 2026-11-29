;; extends

((quoted_key) @property
  (#set! priority 105))

([
  (offset_date_time)
  (local_date_time)
  (local_date)
  (local_time)
] @constant
  (#set! priority 105))

; Table headers are the sections of the file.
([
  (table
    [
      (bare_key)
      (quoted_key)
    ] @label)
  (table_array_element
    [
      (bare_key)
      (quoted_key)
    ] @label)
  (table
    (dotted_key
      [
        (bare_key)
        (quoted_key)
      ] @label))
  (table_array_element
    (dotted_key
      [
        (bare_key)
        (quoted_key)
      ] @label))
  (table
    (dotted_key
      (dotted_key
        [
          (bare_key)
          (quoted_key)
        ] @label)))
]
  (#set! priority 106))

; The leading keys of a dotted key are namespaces, like packages elsewhere.
(dotted_key
  [
    (bare_key)
    (quoted_key)
  ] @module
  .
  "."
  (#set! priority 105))

(dotted_key
  (dotted_key
    [
      (bare_key)
      (quoted_key)
    ] @module)
  (#set! priority 105))

(string
  [
    "\""
    "'"
    "\"\"\""
    "'''"
  ] @string.quote
  (#set! priority 105))
