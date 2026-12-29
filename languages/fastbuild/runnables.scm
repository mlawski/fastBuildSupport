((call
  name: (identifier) @_fn
  arguments: (arguments
    . (string . [(single_quoted) (double_quoted)] @run @fastbuild_target .)))
  (#any-of? @_fn
    "Alias" "Copy" "CopyDir" "CSAssembly" "DLL" "Exec" "Executable" "Library"
    "ListDependencies" "ObjectList" "RemoveDir" "Test" "TextFile" "Unity" "VCXProject"
    "VSProjectExternal" "VSSolution" "XCodeProject")
  (#set! tag fastbuild-target))