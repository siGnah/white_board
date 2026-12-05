import gleam/option.{type Option, Some, None}
import white_board/tools.{type Tool}
import white_board/shapes.{type Shape}

pub fn keyboard_shortcut(key: String) -> Option(Tool) {
  case key {
    "p" -> Some(tools.Pen)
    "r" -> Some(tools.Rectangle)
    "c" -> Some(tools.Circle)
    "s" -> Some(tools.Select)
    _ -> None
  }
}

pub fn contains_point(
  shape: Shape,
  point: #(Int, Int)
) -> Bool {
  let #(px, py) = point

  case shape {
    shapes.Rectangle(x, y, w, h) -> {
      {px >= x} && {px <= x + w} &&
      {py >= y}&& {py <= y + h}
    }

    shapes.Circle(cx, cy, r) -> {
      let dx = px - cx
      let dy = py - cy

      dx*dx + dy*dy <= r*r 
    }
     _ -> False
  }
}
