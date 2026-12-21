class PracticeCatalog
  REVIEW = ["Воспроизведение", "Причина", "Проверяемый промпт", "Вердикт", "Регрессионный тест"]
  DIAGNOSTICS = [
    ["Databases", "Как избежать двойного бронирования места?", "Уникальное ограничение, транзакция, конфликт двух клиентов."],
    ["Ruby and Rails", "Как найти лишние запросы при выводе списка?", "Лог SQL, preload, сравнение числа запросов на разных размерах списка."],
    ["Networking and API", "Клиент получил таймаут после POST. Что делать?", "Неизвестный результат, ключ идемпотентности, проверка статуса."],
    ["Brokers and Data Stores", "Брокер повторяет событие после сбоя. Что проверить?", "Момент подтверждения, дедупликация, атомарность записи."],
    ["System Design", "Как выдержать всплеск запросов на checkout?", "Оценка нагрузки, ограничение потока, очередь, метрики и деградация."],
    ["Пробное интервью · 45 минут", "5 мин — знакомство. 15 — ревью повторной доставки. 15 — дизайн бронирования. 10 — история ошибки и уточнения на английском.", "Запиши две цели недели и дату повторной проверки."]
  ]

  def self.cards
    cards = {}
    Rails.root.join("docs/plans/behavioral-practice-draft.md").read.scan(/^(\d+)\. \*\*(.+?)\*\* (.+)$/) do |n, title, example|
      marks = case n.to_i
      when 5..15 then %w[Контекст Действие Результат Вывод]
      when 20..23 then %w[Уточнение Варианты Решение Проверка]
      else %w[Конкретика Пример Связность Ясность]
      end
      cards["b-#{n}"] = { title:, key: example, marks: }
    end
    YAML.safe_load_file(Rails.root.join("content/reviews.yml")).each_with_index do |row, i|
      cards["r-#{i+1}"] = row.symbolize_keys.merge(marks: REVIEW)
    end
    DIAGNOSTICS.each_with_index do |(title, task, key), i|
      cards["d-#{i+1}"] = { title:, task:, key:, marks: %w[Объяснение Пример Компромиссы Проверка] }
    end
    cards
  end
end
