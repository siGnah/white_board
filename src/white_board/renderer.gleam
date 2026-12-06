//gleam
import gleam/int
import gleam/string
import gleam/list
import gleam/option.{Some, None}

//lustre
import lustre/element.{type Element}
import lustre/element/html
import lustre/element/svg
import lustre/attribute
import lustre/event

//my stuff
import white_board/shapes.{type Shape}
import white_board/board.{type Model}
import white_board/input.{type Message}
import white_board/tools

fn draw(shape: Shape, selected: Bool) -> Element(msg) {
  let stroke_width = case selected {
    True -> "5"
    False -> "3"
  }

  let stroke_color = case selected {
    True -> "orange"
    False -> "purple"
  }

  case shape {
    shapes.Rectangle(_id, x, y, w, h) -> {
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
    shapes.Circle(_id, x, y, rad) -> {
      svg.circle([
        attribute.attribute("cx", int.to_string(x)),
        attribute.attribute("cy", int.to_string(y)),
        attribute.attribute("r", int.to_string(rad)),
        attribute.attribute("fill", "none"),
        attribute.attribute("stroke", stroke_color),
        attribute.attribute("stroke-width", stroke_width)
      ])
    }
    shapes.Stroke(_id, points) -> {
      svg.polyline([
        attribute.attribute("points", points_to_str(points)),
        attribute.attribute("stroke", stroke_color),
        attribute.attribute("stroke-width", stroke_width),
        attribute.attribute("stroke-linecap", "round"),
        attribute.attribute("stroke-linejoin", "round"),
        attribute.attribute("fill", "none")
      ])
    }
  }
}

fn points_to_str(points: List(#(Int, Int)))  -> String {
  let strings = list.map(points, fn(point) {
    let #(x, y) = point

    int.to_string(x) <> "," <> int.to_string(y)
  })

  string.join(strings, " ")
}

pub fn view(model: Model) -> Element(Message) {
  let drawbles = case model.preview {
    None -> model.shapes
    Some(shape) -> list.append(model.shapes, [shape])
  }

  html.div([
    attribute.attribute("tabindex", "0"),
    event.on_keydown(input.keyboard_shortcut)
  ],

  [
    html.text("Whiteboard"),
    
    tool_bar(),

    svg.svg([
        attribute.attribute("width", "800"),
        attribute.attribute("height", "500"),
        attribute.attribute("style", "background: #202020"),
        event.on("mousedown", input.mouse_decoder(input.MouseDown)),
        event.on("mouseup", input.mouse_decoder(input.MouseUp)),
        event.on("mousemove", input.mouse_decoder(input.MouseMove))
    ], list.map(drawbles, fn(shape) {
      let selected = list.contains(model.selected_shapes, shape.id)

      draw(shape, selected)
    })
  )])
}

fn create_button(name: String, message: Message) -> Element(Message) {
  html.button(
      [event.on_click(message)],
      [html.text(name)]
  )
}

fn tool_bar() -> Element(Message) {  
  html.div([], [
    create_button("Pen", input.SelectTool(tools.Pen)),
    create_button("Rectangle", input.SelectTool(tools.Rectangle)),
    create_button("Circle", input.SelectTool(tools.Circle)),
    create_button("Select", input.SelectTool(tools.Select)),
    create_button("Clear", input.Clear)
  ])
}


