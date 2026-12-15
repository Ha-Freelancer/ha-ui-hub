const board = document.querySelector(".typography-board");
const actualSize = document.querySelector("#actual-size");
const specimens = document.querySelectorAll(".type-viewport");

function updateSpecimens() {
  board.dataset.face = document.querySelector('input[name="font-face"]:checked').value;
  board.dataset.size = actualSize.checked ? "actual" : "fit";
  specimens.forEach((specimen) => {
    if (actualSize.checked) {
      specimen.tabIndex = 0;
    } else {
      specimen.scrollLeft = 0;
      specimen.removeAttribute("tabindex");
    }
  });
}

board.querySelector(".type-controls").addEventListener("change", updateSpecimens);
updateSpecimens();
