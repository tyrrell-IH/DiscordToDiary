require "rails_helper"

RSpec.describe MarkdownHelper, type: :helper do
  describe "#render_markdown" do
    it "renders Markdown as HTML" do
      html = helper.render_markdown("**こんにちは**")

      expect(html).to include("<strong>こんにちは</strong>")
    end

    it "renders links" do
      html = helper.render_markdown("[リンク](https://example.com)")

      expect(html).to include('<a href="https://example.com">リンク</a>')
    end

    it "does not render script tags" do
      html = helper.render_markdown(
        "<script>alert('危険な処理')</script>"
      )

      expect(html).not_to include("<script")
    end

    it "does not allow JavaScript URLs in links" do
      html = helper.render_markdown("[リンク](javascript:alert%281%29)")

      expect(html).not_to include('href="javascript:')
    end

    it "preserves line breaks in the text" do
      html = helper.render_markdown("朝食を食べた\n散歩に行った")

      expect(html).to match(/朝食を食べた<br\s*\/?>\s*散歩に行った/)
    end

    it "renders strikethrough text" do
      html = helper.render_markdown("~~取り消した文章~~")

      expect(html).to include("<del>取り消した文章</del>")
    end
  end
end
