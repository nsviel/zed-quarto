((metadata body: (yaml) @injection.content)
 (#set! injection.language "yaml"))

; Each fence owns a continuous body and gets an independent parse.
(pandoc_code_block
  (info_string) @injection.language
  (code_fence_content) @injection.content)

; The first class specifies the language in attributed display blocks.
; Zed resolves a leading dot as a file suffix.
(pandoc_code_block
  (attribute_specifier
    (commonmark_specifier (attribute_class) @injection.language . (_)*))
  (code_fence_content) @injection.content)

([
  (pandoc_code_block
    (attribute_specifier (raw_specifier) @_format)
    (code_fence_content) @injection.content)
  (pandoc_code_span
    (content) @injection.content
    (attribute_specifier (raw_specifier) @_format))
 ]
 (#any-of? @_format "=html" "<html")
 (#set! injection.language "html"))

([
  (pandoc_code_block
    (attribute_specifier (raw_specifier) @_format)
    (code_fence_content) @injection.content)
  (pandoc_code_span
    (content) @injection.content
    (attribute_specifier (raw_specifier) @_format))
 ]
 (#any-of? @_format "=latex" "=tex" "<latex" "<tex")
 (#set! injection.language "latex"))

; Quarto 2 keeps executable-cell metadata in #| lines in the body.
((pandoc_code_block
  (attribute_specifier (language_specifier) @injection.language)
  (code_fence_content) @injection.content)
 (#match? @injection.language "^[A-Za-z0-9_-]+$")
 (#not-any-of? @injection.language "lmd" "ojs"))

((pandoc_code_block
  (attribute_specifier (language_specifier) @_engine)
  (code_fence_content) @injection.content)
 (#eq? @_engine "ojs")
 (#set! injection.language "javascript"))

((pandoc_code_block
  (attribute_specifier (language_specifier) @_engine)
  (code_fence_content) @injection.content)
 (#eq? @_engine "lmd")
 (#set! injection.language "lua"))

; LaTeX uses the delimiters to enter math mode.
([(pandoc_math) (pandoc_display_math)] @injection.content
 (#set! injection.language "latex"))

; The Quarto grammar exposes individual HTML tags inside prose.
((html_element) @injection.content
 (#set! injection.language "html"))
