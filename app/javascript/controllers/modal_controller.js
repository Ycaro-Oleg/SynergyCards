import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    document.addEventListener("keydown", this.handleKeydown)
    this.element.addEventListener("click", this.handleBackdropClick)
  }

  disconnect() {
    document.removeEventListener("keydown", this.handleKeydown)
  }

  handleKeydown = (event) => {
    if (event.key === "Escape") this.close()
  }

  handleBackdropClick = (event) => {
    if (event.target === this.element) this.close()
  }

  close() {
    const frame = document.getElementById("card_modal")
    if (frame) frame.innerHTML = ""
  }
}
