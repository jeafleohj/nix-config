; extends

(table
  (bare_key) @label)

(table
  (quoted_key) @label)

; (table_array_element
;   (bare_key) @label)

(table_array_element
  (quoted_key) @label)

(pair
  (bare_key) @property)

(dotted_key
  (quoted_key) @label)

(dotted_key
  (bare_key) @label)
