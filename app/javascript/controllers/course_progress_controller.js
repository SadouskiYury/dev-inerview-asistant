import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["lesson", "summary"]

  connect() {
    this.refresh()
  }

  refresh() {
    let completed = 0

    for (const lesson of this.lessonTargets) {
      let attempts = null
      try {
        attempts = JSON.parse(localStorage.getItem(lesson.dataset.key))
      } catch {
        // Course navigation remains available without browser storage.
      }
      const total = Number(lesson.dataset.total)
      const checked = attempts === null ? Number(lesson.dataset.stored || 0) : Array.from({ length: total }, (_, index) => attempts[index])
        .filter(attempt => typeof attempt?.correct === "boolean").length
      const status = lesson.querySelector("[data-status]")
      status.textContent = checked > 0 ? `${checked}/${total}` : ""
      if (checked === total) completed++
    }

    this.summaryTarget.textContent = `Lessons completed: ${completed} of ${this.lessonTargets.length}`
  }
}
