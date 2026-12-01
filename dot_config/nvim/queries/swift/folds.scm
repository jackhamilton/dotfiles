((import_declaration)+) @fold

(source_file
  (function_declaration) @fold)

(source_file
  (function_declaration) @initially_open)

[
  (class_body
    (function_declaration
      body: (function_body) @fold))
  (enum_class_body
    (function_declaration
      body: (function_body) @fold))
]
