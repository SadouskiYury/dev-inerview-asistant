require "yaml"

class LessonCatalog
  CONTENT = Rails.root.join("content")
  RUSSIAN = YAML.safe_load_file(CONTENT.join("course.ru.yml"))
  TRANSLATIONS = YAML.safe_load_file(CONTENT.join("quizzes/ru.yml"))

  Entry = Data.define(:id, :title, :module_name) do
    def path
      CONTENT.join("readings", I18n.locale.to_s, "#{id}.md")
    end

    def reading = path.read

    def quiz
      data = YAML.safe_load_file(CONTENT.join("quizzes", "#{id}.yml"))
      return data if I18n.locale == :en

      # Both languages share the version, question IDs, code and exact answer key.
      data.fetch("questions").each do |question|
        text = TRANSLATIONS.fetch(question.fetch("id"))
        question.merge!(text.slice("prompt", "skill"))
        question.fetch("options").each_with_index do |option, i|
          option.merge!(text.fetch("options").fetch(i).slice("text", "explanation"))
        end
        question["code"] = text["code"] if text.key?("code")
      end
      data
    end

    def progress_key(quiz_data = quiz)
      "interview-prep:#{id}:#{quiz_data.fetch('version')}"
    end
  end

  def self.all
    module_name = nil
    Rails.root.join("docs/README.md").each_line.filter_map do |line|
      if (heading = line.match(/\A## (.+)/))
        module_name = heading[1]
        nil
      elsif (lesson = line.match(%r{\A\d+\. \[([^\]]+)\]\(sessions/([\w-]+)\.md\)\s*\z}))
        title = I18n.locale == :ru ? RUSSIAN["lessons"].fetch(lesson[2]) : lesson[1]
        group = I18n.locale == :ru ? RUSSIAN["modules"].fetch(module_name) : module_name
        Entry.new(id: lesson[2], title:, module_name: group)
      end
    end
  end
end
