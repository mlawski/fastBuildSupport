; Targets: Library( 'core' ) { ... }
((call
  name: (identifier) @context
  arguments: (arguments . (string) @name)) @item
  (#any-of? @context
    "Alias" "Compiler" "Copy" "CopyDir" "CSAssembly" "DLL" "Exec" "Executable" "Library"
    "ListDependencies" "ObjectList" "RemoveDir" "Test" "TextFile" "Unity" "VCXProject"
    "VSProjectExternal" "VSSolution" "XCodeProject"))

; Settings { ... } has no arguments
((call
  name: (identifier) @name
  !arguments) @item
  (#eq? @name "Settings"))

; User functions
(function_definition
  "function" @context
  name: (identifier) @name) @item

; Top-level variable assignments (not += / -=)
(source_file
  (compound
    left: (usage variable: (identifier) @name)
    (assign)) @item)

; #define SYMBOL
; (the grammar aliases "#" and "define" separately, so do not capture them as @context)
(define variable: (identifier) @name) @item