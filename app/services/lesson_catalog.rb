require "yaml"

class LessonCatalog
  DOCS = Rails.root.join("docs")
  ROOT = DOCS.join("sessions")
  PRACTICE_HEADINGS = ["Knowledge Check", "Interactive Knowledge Check"].freeze
  Entry = Data.define(:id, :title, :module_name) do
    def path
      ROOT.join("#{id}.md")
    end

    def quiz
      YAML.safe_load_file(Rails.root.join("content/quizzes", "#{id}.yml"))
    end

    def progress_key(quiz_data = quiz)
      "interview-prep:#{id}:#{quiz_data.fetch('version')}"
    end

    def reading
      practice = false
      fence = nil
      path.each_line.with_index.reject do |line, index|
        if (marker = line.match(/\A(~{3,})(.*)/))
          if fence
            fence = nil if marker[1] == fence && marker[2].strip.empty?
          else
            fence = marker[1]
          end
          next practice
        end
        next practice if fence

        if (heading = line.match(/\A## (.+)/))
          practice = PRACTICE_HEADINGS.include?(heading[1].strip)
        end
        practice || (index.zero? && line.start_with?("# ")) ||
          line.start_with?("[Next:", "[Interactive Knowledge Check]")
      end.map(&:first).join
    end
  end

  def self.all
    module_name = nil
    DOCS.join("README.md").each_line.filter_map do |line|
      if (heading = line.match(/\A## (.+)/))
        module_name = heading[1]
        nil
      elsif (lesson = line.match(%r{\A\d+\. \[([^\]]+)\]\(sessions/([\w-]+)\.md\)\s*\z}))
        Entry.new(id: lesson[2], title: lesson[1], module_name: module_name)
      end
    end
  end
end
