require "net/http"

class Interviewer
  FALLBACK = ["What would you clarify first?", "How would you check the result?"]

  def self.ask(situation, reply, turn)
    # Local Ollama chat API. Never include a saved story or the imported document.
    http = Net::HTTP.new("127.0.0.1", 11434, nil)
    http.open_timeout = 2
    http.read_timeout = 12
    http.max_retries = 0
    body = { model: ENV.fetch("INTERVIEW_MODEL", "llama3.2"), stream: false, options: { num_predict: 90 },
             messages: [{ role: "system", content: "Ask one short English follow-up about #{situation}. Focus on #{FALLBACK[turn]}" },
                        { role: "user", content: reply }] }
    response = http.post("/api/chat", body.to_json, "Content-Type" => "application/json")
    return FALLBACK[turn] unless response.is_a?(Net::HTTPSuccess)
    JSON.parse(response.body).dig("message", "content").to_s.first(500).presence || FALLBACK[turn]
  rescue IOError, SystemCallError, Timeout::Error, JSON::ParserError, TypeError, Net::ProtocolError
    FALLBACK[turn]
  end
end
