(atx_heading) @title
[
  (atx_h1_marker)
  (atx_h2_marker)
  (atx_h3_marker)
  (atx_h4_marker)
  (atx_h5_marker)
  (atx_h6_marker)
] @punctuation.special

(pandoc_emph) @emphasis
(pandoc_strong) @emphasis.strong
(pandoc_strikeout) @text.strike
(pandoc_subscript) @text.subscript
(pandoc_superscript) @text.super

(pandoc_span (content) @link_text (target))
(pandoc_image (content) @link_text)
(pandoc_span (content) @tag . (attribute_specifier))
(url) @link_uri
(autolink) @link_uri
(target (title) @string)

(attribute_id) @label
(attribute_class) @attribute
(key_value_key) @property
(key_value_value) @string

[
  (info_string)
  (language_specifier)
  (raw_specifier)
] @label

(fenced_code_block_delimiter) @punctuation.delimiter
(pandoc_code_span (content) @string)
(code_span_delimiter) @punctuation.delimiter

[
  (shortcode_name)
  (shortcode_string)
  (shortcode_naked_string)
] @string
(shortcode_number) @number
(shortcode_delimiter) @punctuation.special
(shortcode (shortcode_delimiter) . (shortcode_name) @function)
(shortcode_escaped) @string.escape

[
  (pandoc_math)
  (pandoc_display_math)
] @string
(pandoc_math "$" @punctuation.delimiter)
(pandoc_display_math "$$" @punctuation.delimiter)

(html_element) @tag
[(comment) (edit_comment)] @comment

[
  (insert_delimiter)
  (delete_delimiter)
  (highlight_delimiter)
  (edit_comment_delimiter)
  (block_quote_marker)
  (pandoc_horizontal_rule)
  (citation_delimiter)
] @punctuation.special

[
  (citation_id_author_in_text)
  (citation_id_suppress_author)
] @variable.parameter

[
  (list_marker_plus)
  (list_marker_minus)
  (list_marker_star)
  (list_marker_dot)
  (list_marker_parenthesis)
  (list_marker_example)
] @punctuation.list_marker
