((preproc_include)+) @fold

(translation_unit
  (function_definition) @fold)

(translation_unit
  (function_definition) @initially_open)

(namespace_definition
  body: (declaration_list
    (function_definition) @fold))

(class_specifier
  body: (field_declaration_list
    (function_definition) @fold))

(function_definition
  declarator: (function_declarator
    declarator: (qualified_identifier))) @fold
