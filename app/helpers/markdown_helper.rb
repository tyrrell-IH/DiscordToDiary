module MarkdownHelper
  def render_markdown(text)
    html = Commonmarker.to_html(
      text,
      options: { render: { hardbreaks: true } }
    )

    sanitize(
      html,
      tags: %w[
        p br hr
        h1 h2 h3 h4 h5 h6
        strong em
        a
        ul ol li
        blockquote
        pre code
      ],
      attributes: %w[href title start]
    )
  end
end
