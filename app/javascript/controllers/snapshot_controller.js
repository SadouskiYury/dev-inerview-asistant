import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "count", "explanation"]

  select({ currentTarget }) {
    const count = Number(currentTarget.dataset.count)
    this.buttonTargets.forEach(button => button.setAttribute("aria-pressed", String(button === currentTarget)))
    this.countTarget.textContent = count
    this.explanationTarget.textContent = count === 3
      ? "The update committed before SELECT began. The new snapshot includes the extra unit."
      : "The update is uncommitted. The snapshot still shows the old quantity."
  }
}
