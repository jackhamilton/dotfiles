(function_declaration) @fold

(table_constructor) @fold

(table_constructor) @initially_open

(function_declaration
  name: [
    (dot_index_expression)
    (method_index_expression)
  ]) @fold

(chunk
  (function_declaration
    name: (identifier)) @initially_open)

(assignment_statement
  (variable_list
    name: (dot_index_expression))
  (expression_list
    value: (function_definition) @fold))
