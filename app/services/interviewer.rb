require "net/http"

class Interviewer

  def self.ask(situation, reply, turn)
    fallback = I18n.t("messages.followups").fetch(turn)
    language = I18n.locale == :ru ? "Russian" : "English"
    # Local Ollama chat API. Never include a saved story or the imported document.
    http = Net::HTTP.new("127.0.0.1", 11434, nil)
    http.open_timeout = 2
    http.read_timeout = 12
    http.max_retries = 0
    body = { model: ENV.fetch("INTERVIEW_MODEL", "llama3.2"), stream: false, options: { num_predict: 90 },
             messages: [{ role: "system", content: "Ask one short #{language} follow-up about #{situation}. Focus on #{fallback}" },
                        { role: "user", content: reply }] }
    response = http.post("/api/chat", body.to_json, "Content-Type" => "application/json")
    return fallback unless response.is_a?(Net::HTTPSuccess)
    JSON.parse(response.body).dig("message", "content").to_s.first(500).presence || fallback
  rescue IOError, SystemCallError, Timeout::Error, JSON::ParserError, TypeError, Net::ProtocolError
    fallback
  end
end
