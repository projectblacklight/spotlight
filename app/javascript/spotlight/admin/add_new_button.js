export default class {
  connect() {
    document
      .querySelectorAll("[data-expanded-add-button]")
      .forEach((el) => this.addExpandBehaviorToButton(el))
  }

  addExpandBehaviorToButton(button) {
    var settings = {
      speed: parseInt(button.dataset.speed || "450", 10),
      animate_width: parseInt(button.dataset.animateWidth || "425", 10),
    }
    var target = document.querySelector(button.dataset.fieldTarget)
    var save = target.querySelector("input[data-behavior='save']")
    var cancel = target.querySelector("input[data-behavior='cancel']")
    var input = target.querySelector("input[type='text']")
    var original_width
    // closed -> opening -> open -> closing -> closed
    var state = "closed"

    // Animate button open when the mouse enters or
    // the button is given focus (i.e. clicked/tabbed)
    button.addEventListener("mouseenter", expandButton)
    button.addEventListener("focus", expandButton)

    // Don't allow blank titles
    save.addEventListener("click", function (e) {
      if (inputEmpty()) {
        e.preventDefault()
        e.stopPropagation()
      }
    })

    // Empty input and collapse
    // button on cancel click
    cancel.addEventListener("click", function (e) {
      e.preventDefault()
      input.value = ""
      collapseButton()
    })

    // Collapse the button when focus leaves it (e.g. clicking elsewhere on
    // the page) and the input is empty. Moving focus within the button, such
    // as clicking its label, keeps it open.
    button.addEventListener("focusout", function (e) {
      if (inputEmpty() && !button.contains(e.relatedTarget)) {
        collapseButton()
      }
    })

    function expandButton() {
      // Only open from fully closed. Hovering and then clicking (focusing)
      // fires this twice, and a second overlapping animation would squeeze
      // the button after the input shows.
      if (state !== "closed") return
      state = "opening"
      // Measure on first open, since the button may have been hidden
      // (e.g. in an inactive tab) when this was connected.
      original_width ??= buttonWidth()
      var anim = button.animate(
        { width: settings.animate_width + "px" },
        { duration: settings.speed },
      )
      anim.onfinish = function () {
        state = "open"
        button.style.width = settings.animate_width + "px"
        showElement(target)
        input.focus()
        // Set the button to auto width to make
        // sure it has room for any inputs
        button.style.width = "auto"
        // Explicitly set the width of the button
        // so the close animation works properly
        button.style.width = buttonWidth() + "px"
      }
    }
    function collapseButton() {
      // Cancel triggers both its click and the focus leaving the button
      if (state !== "open") return
      state = "closing"
      target.style.display = "none"
      var anim = button.animate(
        { width: original_width + "px" },
        { duration: settings.speed },
      )
      anim.onfinish = function () {
        // Return to the natural width so the label never wraps
        button.style.width = ""
        state = "closed"
      }
    }
    // Show an element that may be hidden via a CSS class by overriding with an
    // appropriate inline display value (mirrors jQuery's .show()).
    function showElement(el) {
      el.style.display = ""
      if (window.getComputedStyle(el).display === "none") {
        el.style.display = "inline-block"
      }
    }
    // offsetWidth rounds to an integer, which can be narrower than the
    // rendered width and cause the label to wrap.
    function buttonWidth() {
      return button.getBoundingClientRect().width
    }
    function inputEmpty() {
      return input.value.trim() == ""
    }
  }
}
