import gleam/int
import gleam/float
import gleam/list
import gleam/string
import gleam/option.{type Option, Some}

pub type Shape {
  Rectangle(
    x: Int,
    y: Int,
    w: Int,
    h: Int
  )

  Circle(
    x: Int,
    y: Int,
    rad: Int
  )

  Stroke(points: List(#(Int, Int)))
}



pub fn rec_from_drag(
  start: #(Int, Int),
  end: #(Int, Int)
) -> Shape {
  let #(s_x, s_y) = start
  let #(e_x, e_y) = end

  let x = int.min(s_x, e_x)
  let y = int.min(s_y, e_y)

  let w = int.absolute_value(e_x - s_x)
  let h = int.absolute_value(e_y - s_y)

  Rectangle(x, y, w, h)
}

pub fn cir_from_drag(
  start: #(Int, Int),
  end: #(Int, Int)
) -> Shape {
  let #(s_x, s_y) = start
  let #(e_x, e_y) = end
  let dx = e_x - s_x
  let dy = e_y - s_y


  let assert Ok(radius) = int.square_root(dx*dx + dy*dy)

  Circle(s_x, s_y, float.round(radius))
}

pub fn extend_stroke(
  preview: Option(Shape),
  point: #(Int, Int)
) -> Option(Shape){
  case preview {
    Some(Stroke(points)) -> {
      let new_points = [point, ..points]
      Some(Stroke(new_points))
    }
    _ -> preview
  }
}

pub fn points_to_str(points: List(#(Int, Int)))  -> String {
  let strings = list.map(points, fn(point) {
    let #(x, y) = point

    int.to_string(x) <> "," <> int.to_string(y)
  })

  string.join(strings, " ")
}
