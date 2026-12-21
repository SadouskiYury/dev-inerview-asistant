import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { id: String }
  static targets = ["history", "reply", "player", "transcript", "status"]

  connect() {
    this.turn = 0
  }

  async post(path, body, headers = {}) {
    headers["X-CSRF-Token"] = document.querySelector('meta[name="csrf-token"]')?.content || ""
    const response = await fetch(path, { method: "POST", headers, body })
    if (!response.ok) throw new Error()
    return response
  }

  async ask(event) {
    const reply = this.replyTarget.value.trim()
    if (!reply || this.turn >= 2) return
    const button = event.currentTarget
    button.disabled = true
    try {
      const response = await this.post("/study/live", JSON.stringify({ id: this.idValue, reply, consent: true }),
        { "Content-Type": "application/json" })
      const { question } = await response.json()
      const line = document.createElement("p")
      line.textContent = reply + " → " + question
      this.historyTarget.append(line)
      this.replyTarget.value = ""
      this.turn++
      this.statusTarget.textContent = this.turn === 2 ? "Ответь вслух и проверь критерии выше." : ""
    } catch {
      this.statusTarget.textContent = "Нет связи. What would you check first?"
    } finally {
      button.disabled = this.turn >= 2
    }
  }

  async start() {
    if (this.busy) return
    this.busy = true
    try {
      this.stream = await navigator.mediaDevices.getUserMedia({ audio: true })
      if (!this.element.isConnected || !this.busy) return this.stop()
      this.recorder = new MediaRecorder(this.stream, { mimeType: "audio/webm" })
      this.blob = null
      const chunks = []
      this.recorder.ondataavailable = event => chunks.push(event.data)
      this.recorder.onstop = () => {
        if (!this.element.isConnected) return
        this.blob = new Blob(chunks, { type: "audio/webm" })
        URL.revokeObjectURL(this.url)
        this.url = URL.createObjectURL(this.blob)
        this.playerTarget.src = this.url
        this.statusTarget.textContent = "Можно прослушать запись"
      }
      this.recorder.start()
      this.statusTarget.textContent = "Идёт запись"
      this.timer = setTimeout(() => this.stop(), 90000)
    } catch {
      this.stop()
      this.statusTarget.textContent = "Запись недоступна. Можно ответить текстом."
    }
  }

  stop() {
    clearTimeout(this.timer)
    if (this.recorder?.state === "recording") this.recorder.stop()
    this.stream?.getTracks().forEach(track => track.stop())
    this.busy = false
  }

  async save() {
    if (!this.blob || this.busy) {
      this.statusTarget.textContent = "Сначала запиши ответ и останови запись"
      return
    }
    const form = new FormData()
    form.append("recording", this.blob, "answer.webm")
    form.append("transcript", this.transcriptTarget.value)
    try {
      await this.post("/study/audio/" + this.idValue, form)
      location.reload()
    } catch {
      this.statusTarget.textContent = "Не удалось сохранить. Ограничение 6 МБ."
    }
  }

  disconnect() {
    this.stop()
    URL.revokeObjectURL(this.url)
  }
}
