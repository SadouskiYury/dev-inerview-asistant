module LessonsHelper
  def render_lesson(html, lessons)
    document = Nokogiri::HTML.fragment(html)
    ids = lessons.map(&:id)
    document.css("a[href]").each do |link|
      href = link["href"]
      next if href.start_with?("https://", "http://", "#")

      match = href.match(%r{\A(?:\./)?([\w-]+)\.md(#[\w-]+)?\z})
      if match && ids.include?(match[1])
        link["href"] = lesson_path(match[1]) + match[2].to_s
      else
        link.replace(Nokogiri::XML::Text.new(link.text, document.document))
      end
    end
    document.css("table").each do |table|
      wrapper = Nokogiri::XML::Node.new("div", document.document)
      wrapper["class"] = "lesson-table-scroll"
      wrapper["tabindex"] = "0"
      wrapper["role"] = "region"
      wrapper["aria-label"] = t("course.table")
      table.add_previous_sibling(wrapper)
      wrapper.add_child(table)
    end
    sanitize(document.to_html,
      tags: %w[div p h2 h3 h4 ul ol li pre code strong em a blockquote table thead tbody tr th td details summary hr br],
      attributes: %w[href title id class tabindex role aria-label])
  end
end
