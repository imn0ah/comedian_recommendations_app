import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="header"
export default class extends Controller {

  static targets = ["menu", "button"]

  connect() {
    console.log("header controller connected")
  }

  toggle() {
    const isOpen = this.menuTarget.classList.toggle("is-open")
    this.buttonTarget.setAttribute("aria-expanded", isOpen)
  }
}
