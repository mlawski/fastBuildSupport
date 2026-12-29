; Comments
(comment) @comment

; Preprocessor
[
  "#define"
  "#undef"
  "#if"
  "#elif"
  "#import"
  "#include"
  "#error"
] @preproc

[
  (else)
  (endif)
  (once)
  (unknown)
] @preproc

(define variable: (identifier) @constant)
(undef variable: (identifier) @constant)
(import variable: (identifier) @constant)
(if condition: (identifier) @constant)
(elif condition: (identifier) @constant)
(include filename: (string) @string.special)
(message) @string

((identifier) @constant.builtin
  (#any-of? @constant.builtin "__LINUX__" "__OSX__" "__WINDOWS__"))

(if condition: (call name: (identifier) @function.builtin @function))
(elif condition: (call name: (identifier) @function.builtin @function))

; Variables and properties
(usage variable: (identifier) @variable)
(usage variable: (string) @variable)
(usage scope: _ @punctuation.special)

(call
  body: (array
    (compound
      left: (usage variable: (identifier) @property))))

(struct
  (compound
    left: (usage variable: (identifier) @property)))

((identifier) @constant.builtin
  (#any-of? @constant.builtin
    "_CURRENT_BFF_DIR_" "_FASTBUILD_VERSION_STRING_" "_FASTBUILD_VERSION_"
    "_FASTBUILD_EXE_PATH_" "_WORKING_DIR_"))

; Functions
(function_definition "function" @keyword)
(function_definition name: (identifier) @function)
(function_definition (arguments (usage variable: (identifier) @variable.parameter)))

(call name: (identifier) @function)

((call name: (identifier) @keyword)
  (#any-of? @keyword "If" "ForEach"))

((call name: (identifier) @function.builtin @function)
  (#any-of? @function.builtin
    "Alias" "Compiler" "Copy" "CopyDir" "CSAssembly" "DLL" "Error" "Exec" "Executable"
    "Library" "ListDependencies" "ObjectList" "Print" "RemoveDir" "Settings" "Test"
    "TextFile" "Unity" "Using" "VCXProject" "VSProjectExternal" "VSSolution" "XCodeProject"))

; ForEach( .Item in .Items )
(call
  name: (identifier) @_fn
  arguments: (arguments (in left: (usage variable: (identifier) @variable.parameter)))
  (#eq? @_fn "ForEach"))

; Strings
(string) @string
(escape_sequence) @string.escape
(placeholder) @string.special
(interpolation) @embedded
(interpolation variable: (identifier) @variable)

; Literals and operators
(decimal) @number
(boolean) @boolean

[
  "+" "-" "=" "!" "&&" "||" "==" "!=" ">" "<" ">=" "<="
] @operator

[ "in" "not in" ] @keyword

[ "[" "]" "(" ")" "{" "}" ] @punctuation.bracket