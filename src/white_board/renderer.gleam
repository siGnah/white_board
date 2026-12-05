import white_board/shapes.{type Shape}

//lustre
import lustre/element.{type Element}
import lustre/element/svg
import lustre/attribute

pub fn draw(shape: Shape, selected: Bool) -> Element(msg) {
  let stroke_width = case selected {
    True -> "5"
    False -> "3"
  }

  let stroke_color = case selected {
    True -> "orange"
    False -> "purple"
  }

  case shape {
    Rectangle(x, y, w, h) -> {
      svg.rect([
        attribute.attribute("x", int.to_string(x)),
        attribute.attribute("y", int.to_string(y)),
        attribute.attribute("width", int.to_string(w)),
        attribute.attribute("height", int.to_string(h)),
        attribute.attribute("fill", "none"),
        attribute.attribute("stroke", stroke_color),
        attribute.attribute("stroke-width", stroke_width)
      ])

    }
    Circle(x, y, rad) -> {
      svg.circle([
        attribute.attribute("cx", int.to_string(x)),
        attribute.attribute("cy", int.to_string(y)),
        attribute.attribute("r", int.to_string(rad)),
        attribute.attribute("fill", "none"),
        attribute.attribute("stroke", stroke_color),
        attribute.attribute("stroke-width", stroke_width)
      ])
    }
    Stroke(points) -> {
      svg.polyline([
        attribute.attribute("points", shapes.points_to_str(points)),
        attribute.attribute("stroke", "purple"),
        attribute.attribute("stroke-width", "3"),
        attribute.attribute("stroke-linecap", "round"),
        attribute.attribute("stroke-linejoin", "round"),
        attribute.attribute("fill", "none")
      ])
    }
  }
}
