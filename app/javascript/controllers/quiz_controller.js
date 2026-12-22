import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["question", "summary"]
  static values = { key: String, saved: Object, guest: Boolean, labels: Object }

  connect() {
    this.results = {}
    this.queue = Promise.resolve()
    this.token = crypto.randomUUID()
    try {
      const saved = JSON.parse(localStorage.getItem(this.keyValue))
      if (saved && typeof saved === "object" && !Array.isArray(saved)) {
        this.results = saved
        this.token = localStorage.getItem(this.keyValue + ":token") || this.token
      } else if (this.savedValue.rows) {
        this.token = this.savedValue.token
        this.savedValue.rows.forEach((selected, i) => {
          this.results[i] = { selected, correct: this.savedValue.results[i] }
        })
      }
    } catch {
      // The quiz still works when storage is unavailable.
    }
    const imported = this.savedValue.token === this.token && this.savedValue.rows?.length === Object.keys(this.results).length
    this.element.querySelector("[data-import]").hidden = this.guestValue || imported || !Object.keys(this.results).length
    this.render()
  }

  check(event) {
    event.preventDefault()
    const form = event.currentTarget
    if (form !== this.questionTargets[this.index]?.querySelector("form")) return

    const boxes = this.boxes(form)
    const selected = boxes.flatMap((box, index) => box.checked ? [index] : [])
    if (selected.length === 0) {
      form.querySelector("[data-result]").textContent = this.labelsValue.empty
      return
    }

    const correct = boxes.every(box => box.checked === (box.dataset.correct === "true"))
    this.results[this.index] = { correct, selected }
    this.save()
    this.render(true)
  }

  restart() {
    this.token = crypto.randomUUID()
    this.element.querySelector("[data-import]").hidden = true
    this.results = {}
    this.element.querySelector("[data-sync]").textContent = ""
    this.save()
    this.render(true)
  }

  save() {
    try {
      localStorage.setItem(this.keyValue + ":token", this.token)
      localStorage.setItem(this.keyValue, JSON.stringify(this.results))
    } catch {
      // Keep the result in memory when storage is unavailable.
    }
    this.dispatch("progress")
    if (!this.guestValue && Object.keys(this.results).length) this.importProgress()
  }

  importProgress() {
    const [, slug, version] = this.keyValue.split(":")
    const token = this.token
    const rows = Object.values(this.results).map(answer => answer.selected)
    const status = this.element.querySelector("[data-sync]")
    const button = this.element.querySelector("[data-import]")
    button.hidden = true
    status.textContent = this.labelsValue.saving
    this.queue = this.queue.then(async () => {
      const response = await fetch("/study/attempts", {
        method: "POST", keepalive: true,
        headers: { "Content-Type": "application/json", "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]')?.content || "" },
        body: JSON.stringify({ slug, token, rows, version: Number(version) })
      })
      if (!response.ok) throw new Error()
      const results = await response.json()
      if (token !== this.token || rows.length !== Object.keys(this.results).length) return
      results.forEach((correct, i) => { this.results[i].correct = correct })
      button.hidden = true
      this.render()
      status.textContent = this.labelsValue.saved
    }).catch(() => {
      if (this.token !== token) return
      status.textContent = this.labelsValue.failed
      button.hidden = false
    })
  }

  render(advance = false) {
    const attempts = this.questionTargets.map((_, index) => this.attempt(index))
    this.index = attempts.indexOf(null)
    const finished = this.index === -1
    this.element.classList.toggle("quiz-finished", finished)
    this.summaryTarget.hidden = !finished
    const score = this.summaryTarget.querySelector("[data-score]")
    score.textContent = finished ? this.labelsValue.score.replace("{score}", attempts.filter(a => a.correct).length).replace("{total}", attempts.length) : ""

    this.questionTargets.forEach((question, index) => {
      question.hidden = !finished && index !== this.index
      const form = question.querySelector("form")
      const attempt = attempts[index]
      this.boxes(form).forEach((box, option) => {
        box.checked = attempt?.selected.includes(option) ?? false
        box.disabled = finished
        const answer = box.closest("[data-answer]")
        if (finished) {
          answer.dataset.state = box.dataset.correct === "true" ? "correct" : (box.checked ? "incorrect" : "neutral")
        } else {
          delete answer.dataset.state
        }
      })
      form.querySelectorAll("[data-explanation]").forEach(node => { node.hidden = !finished })
      form.querySelector("[data-instruction]").hidden = finished
      form.querySelector("[data-submit]").hidden = finished
      form.querySelector("[data-result]").textContent = ""
    })

    if (advance) {
      const panel = finished ? this.summaryTarget : this.questionTargets[this.index]
      const heading = finished ? score : panel.querySelector(".quiz-hint")
      const reduceMotion = matchMedia("(prefers-reduced-motion: reduce)").matches
      if (!reduceMotion) {
        panel.animate([{ opacity: 0.35, transform: "translateX(16px)" }, { opacity: 1, transform: "translateX(0)" }],
          { duration: 230, easing: "ease-out" })
      }
      heading.focus({ preventScroll: true })
      this.element.scrollIntoView({ behavior: reduceMotion ? "instant" : "smooth", block: "start" })
    }
  }

  attempt(index) {
    const attempt = this.results[index]
    return typeof attempt?.correct === "boolean" && Array.isArray(attempt.selected) ? attempt : null
  }

  boxes(form) {
    return [...form.querySelectorAll("input[type=checkbox]")]
  }
}
