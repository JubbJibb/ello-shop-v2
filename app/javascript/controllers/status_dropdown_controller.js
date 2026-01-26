import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu"]

  toggle(event) {
    event.stopPropagation()
    this.menuTarget.classList.toggle("hidden")
    
    // Close when clicking outside
    if (!this.menuTarget.classList.contains("hidden")) {
      document.addEventListener("click", this.close.bind(this), { once: true })
    }
  }

  close(event) {
    if (event && !this.element.contains(event.target)) {
      this.menuTarget.classList.add("hidden")
    }
  }
}
