import gleam/list

import white_board/shapes.{type Shape}

pub fn select_at(
  shapes: List(Shape),
  point: #(Int, Int)
) -> List(Int) {
  let indexed = list.index_map(shapes, fn(shape, i) {
    #(i, shape)
  })

  list.filter_map(indexed, fn(item) {
    let #(i, shape) = item

    case contains_point(shape, point) {
      True -> Ok(i)
      False -> Error(Nil)
    }
  })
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
