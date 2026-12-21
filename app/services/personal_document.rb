require "zip"

class PersonalDocument
  def self.parse(upload)
    raise ArgumentError unless upload && upload.size.between?(1, 3.megabytes)
    Zip::File.open(upload.path) do |zip|
      entry = zip.find_entry("word/document.xml")
      raise ArgumentError unless entry && entry.size < 2.megabytes
      xml = entry.get_input_stream.read(2.megabytes)
      raise ArgumentError if xml.bytesize >= 2.megabytes
      doc = Nokogiri::XML(xml) { |config| config.strict.nonet }
      paragraphs = doc.remove_namespaces!.xpath("//p").map { |p| p.xpath(".//t").map(&:text).join.strip }
      answers = {}
      current = nil
      paragraphs.each do |line|
        if (match = line.match(/\A(\d+)\.\s+(.+)/))
          current = "b-#{match[1]}"
          answers[current] = [match[2]]
        elsif ["Situational questions", "Questions to ask the interviewer"].include?(line)
          current = nil
        elsif current && line.present?
          answers[current] << line
        end
      end
      raise ArgumentError unless answers.keys == (1..23).map { |n| "b-#{n}" } && answers.values.all? { |a| a.size > 1 }
      answers.transform_values { |lines| lines.join("\n") }
    end
  rescue Zip::Error, Nokogiri::XML::SyntaxError, Zlib::Error
    raise ArgumentError
  end
end
