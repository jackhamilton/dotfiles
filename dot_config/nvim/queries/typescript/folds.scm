((import_statement)+) @fold

(program
  (function_declaration) @fold)

(program
  (function_declaration) @initially_open)

(class_body
  (method_definition) @fold)

(internal_module
  (statement_block
    (function_declaration) @fold))
