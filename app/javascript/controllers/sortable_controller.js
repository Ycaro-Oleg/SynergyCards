import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

export default class extends Controller {
  static values = {
    columnId: Number,
    boardId: String
  }

  connect() {
    this.sortable = Sortable.create(this.element, {
      group: "cards",
      animation: 150,
      ghostClass: "opacity-40",
      dragClass: "shadow-2xl",
      onEnd: this.onEnd.bind(this)
    })
  }

  disconnect() {
    this.sortable.destroy()
  }

  onEnd(event) {
    const cardId = event.item.dataset.cardId
    const newColumnId = event.to.dataset.sortableColumnIdValue
    const items = Array.from(event.to.children)
    const index = items.indexOf(event.item)

    const aboveCard = items[index - 1]
    const belowCard = items[index + 1]

    const body = {
      move: {
        column_id: newColumnId,
        above_card_id: aboveCard?.dataset.cardId || "",
        below_card_id: belowCard?.dataset.cardId || ""
      }
    }

    fetch(`/boards/${this.boardIdValue}/cards/${cardId}/move`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content
      },
      body: JSON.stringify(body)
    }).then(response => {
      if (response.status === 422) {
        response.json().then(data => {
          // WIP limit exceeded — revert the drag
          event.from.insertBefore(event.item, event.from.children[event.oldIndex])
          this.showFlash(data.error, "error")
        })
      } else if (response.status === 409) {
        // Stale card — reload the page to get fresh state
        window.location.reload()
      }
    })
  }

  showFlash(message, type) {
    const flash = document.createElement("div")
    flash.className = type === "error"
      ? "fixed top-4 right-4 z-50 bg-red-900 border border-red-700 text-red-200 text-sm px-4 py-3 rounded shadow-lg"
      : "fixed top-4 right-4 z-50 bg-green-900 border border-green-700 text-green-200 text-sm px-4 py-3 rounded shadow-lg"
    flash.textContent = message
    document.body.appendChild(flash)
    setTimeout(() => flash.remove(), 3500)
  }
}
