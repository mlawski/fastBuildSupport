; Target-producing function: call body is the "function"
(call
  body: (array "{" (_)* @function.inside "}")) @function.around

(function_definition
  body: (array "{" (_)* @function.inside "}")) @function.around

; Declarations without a body: Settings, Using(...), Print(...)
(call !body) @function.around

; Structs act as classes
(struct "[" (_)* @class.inside "]") @class.around

(comment)+ @comment.around