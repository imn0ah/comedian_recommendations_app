import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="loading"
export default class extends Controller {
  static targets = ["form", "loading"]
  show() {
    this.formTarget.classList.add("d-none")
    this.loadingTarget.classList.remove("d-none")
  }
  hide() {
    this.formTarget.classList.remove("d-none")
    this.loadingTarget.classList.add("d-none")
  }
}
