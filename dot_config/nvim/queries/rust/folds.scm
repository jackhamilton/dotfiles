((use_declaration)+) @fold

(source_file
  (function_item) @fold)

(source_file
  (function_item) @initially_open)

[
  (impl_item
    body: (declaration_list
      (function_item) @fold))
  (trait_item
    body: (declaration_list
      (function_item) @fold))
  (mod_item
    body: (declaration_list
      (function_item) @fold))
]
