class MarkdownRenderer
  RENDERER = Redcarpet::Render::HTML.new(
    no_images: true,
    hard_wrap: true,
    safe_links_only: true
  )

  MARKDOWN = Redcarpet::Markdown.new(
    RENDERER,
    autolink: true,
    tables: true,
    fenced_code_blocks: true,
    strikethrough: true
  )

  def self.render(text)
    MARKDOWN.render(text.to_s).html_safe
  end
end
