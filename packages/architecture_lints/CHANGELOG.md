## Unreleased

- Moved here from `vaibe_piano`.
- Added `avoid_dart_io`: only `platform_io` imports `dart:io`.
- Added `class_says_what`, `records_in_records_folder` and
  `avoid_static_classes`.
- Added `blank_line_after_brace`, `blank_line_after_variables`,
  `blank_line_before_control_flow`,
  `blank_line_before_last_return`,
  `avoid_arrow_builders` and
  `private_method_says_what`.
- `avoid_records` has no exceptions: patterns and what a `switch` looks at too.
- Removed `space_out_methods`: a share of blank lines didn't say where they go.
  `blank_line_before_control_flow` takes its place.
- `max_lines` counts only the lines that end with `;` or `}`, except in
  a `build`, where every line but blank ones and comments counts.
- `avoid_comments` allows `BUG:`, `TODO:` and `REFACTOR:`, and `///` only right
  before a declaration.
- `avoid_widget_methods` no longer reports a method that returns a `GlobalKey`.

## 0.1.0

- `store_state_names`, `store_starts_initial`, `result_variable_suffix`,
  `repository_returns_result`, `handle_every_result`, `use_caught_error`,
  `respect_layers`, `avoid_implementation_types`,
  `locator_only_in_routes`, `const_controllers`,
  `avoid_controllers_in_components`, `one_class_per_ui_file`,
  `avoid_widget_variables`, `avoid_hardcoded_text`, `avoid_constructor_logic`,
  `enum_names`, `avoid_records`, `max_lines`,
  `space_out_methods`, `avoid_comments`, `avoid_widget_methods`,
  `name_what_it_is`, `avoid_one_letter_names`.

## 0.0.1

- `avoid_static_values`, `avoid_mutable_fields` and
  `avoid_private_repository_methods`.
