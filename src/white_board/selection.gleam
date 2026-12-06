import gleam/list
import gleam/int
import gleam/float

import white_board/shapes.{type Shape}
import white_board/board.{type Model, Model}

pub fn select_at(
  shapes: List(Shape),
  point: #(Int, Int)
) -> List(String) {
  list.filter_map(shapes, fn(shape) {
    case contains_point(shape, point) {
      True -> Ok(shape.id)
      False -> Error(Nil)
    }
  })
}

pub fn delete_selection(
  model: Model
) -> Model {
  let remaining_shapes = list.filter(model.shapes, fn(shape) {
    !list.contains(model.selected_shapes, shape.id)
  })

  Model(..model, shapes: remaining_shapes, selected_shapes: [])
}

pub fn contains_point(
  shape: Shape,
  point: #(Int, Int)
) -> Bool {
  let #(px, py) = point

  case shape {
    shapes.Rectangle(_, x, y, w, h) -> {
      {px >= x} && {px <= x + w} &&
      {py >= y}&& {py <= y + h}
    }

    shapes.Circle(_, cx, cy, r) -> {
      let dx = px - cx
      let dy = py - cy

      dx*dx + dy*dy <= r*r 
    }

    shapes.Stroke(_, points) -> stroke_contains_point(points, point)
  }
}

fn stroke_contains_point(
  points: List(#(Int, Int)),
  point: #(Int, Int)
) -> Bool {
  case points {
    [a, b, ..rest] -> {
      let distance = distance_to_segment(point, a, b)

      case distance <=. 5.0 {
        True -> True
        False -> stroke_contains_point([b, ..rest], point)
      }
    }
    
    [a] -> distance_to_segment(point, a, a) <=. 5.0

    _ -> False
  }
}

fn distance_to_segment(
  point: #(Int, Int),
  start: #(Int, Int),
  end: #(Int, Int),
) -> Float {
  let ab = #(end.0 - start.0, end.1 - start.1)
  let ap = #(point.0 - start.0, point.1 - start.1)

  let dot = dot_product(ab, ap)
  let length_sqrd = dot_product(ab, ab)
  let t = case length_sqrd{
    0 -> 0.0
    _ -> int.to_float(dot) /. int.to_float(length_sqrd)
  }
  
  let t = float.clamp(t, min: 0.0, max:1.0)
  let q = #(
    int.to_float(start.0) +. {t *. int.to_float(ab.0)},
    int.to_float(start.1) +. {t *. int.to_float(ab.1)}
  )

  let dx = q.0 -. int.to_float(point.0)
  let dy = q.1 -. int.to_float(point.1)

  let assert Ok(d) = float.square_root(dx*.dx +. dy*.dy)
  d
}

fn dot_product(
  a: #(Int, Int),
  b: #(Int, Int)
) -> Int {
  {a.0 * b.0} + {a.1 * b.1}
}


