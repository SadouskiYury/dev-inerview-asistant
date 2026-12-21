import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "count", "explanation"]

  select({ currentTarget }) {
    const count = Number(currentTarget.dataset.count)
    this.buttonTargets.forEach(button => button.setAttribute("aria-pressed", String(button === currentTarget)))
    this.countTarget.textContent = count
    this.explanationTarget.textContent = count === 3
      ? "Пополнение зафиксировано до начала SELECT. Новый снимок видит обновлённый остаток."
      : "Пополнение ещё не зафиксировано. Снимок видит прежний остаток."
  }
}
