; Redact string values assigned to sensitive-looking properties
((compound
  left: (usage variable: (identifier) @_name)
  (assign right: (string) @redact))
  (#match? @_name "(?i)(secret|token|password|credential|apikey)"))