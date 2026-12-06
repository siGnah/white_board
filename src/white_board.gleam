//Gleam
import gleam/list
import gleam/option.{Some, None}

//Lustre
import lustre
import lustre/element/html
import lustre/element.{type Element}
import lustre/element/svg
import lustre/attribute
import lustre/event

//My stuff
import white_board/board.{type Model, Model}
import white_board/input.{type Message}
import white_board/misc
import white_board/renderer
import white_board/tools
import white_board/shapes

pub fn main() -> Nil {
  let app = lustre.simple(board.init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  
  Nil
}

fn update(model: Model, message: Message) -> Model {
  case message {
      input.NoOp -> model
      input.SelectTool(tool) -> Model(..model, selected_tool: tool)
      input.Clear -> Model(..model, shapes: [], preview: None)
      input.MouseDown(x, y) -> {
        case model.selected_tool {
          tools.Select -> {
            let indexed = list.index_map(model.shapes, fn(shape, i) {
              #(i, shape)
            })

            let s_shapes = list.filter_map(indexed, fn(item) {
              let #(i, shape) = item

              case misc.contains_point(shape, #(x, y)) {
                True -> Ok(i)
                False -> Error(Nil)
              }
            })

            Model(..model, selected_shapes: s_shapes)
          }
          tools.Pen -> Model(..model, drag_start: Some(#(x, y)), preview: Some(shapes.Stroke([#(x, y)])))
          _ -> Model(..model, drag_start: Some(#(x, y)))
        }
      }
      //mouse up
      input.MouseUp(x, y) -> {
        case model.drag_start {
          None -> model
          Some(start) -> {
            let shape = case model.selected_tool {
              tools.Pen -> model.preview
              _, -> tools.create_shape(model.selected_tool, start, #(x, y))
            }

            case shape {
              Some(new_shape) -> Model(
                ..model,
                shapes: [new_shape, ..model.shapes],
                drag_start: None,
                preview: None
              )
              None -> Model(..model, drag_start: None)
            }
          }
        }
      }
      //mouse down
      input.MouseMove(x, y) -> {
        case model.drag_start {
          None -> model
          Some(start) -> {
            case model.selected_tool {
              tools.Pen -> Model(..model, preview: shapes.extend_stroke(model.preview, #(x, y)))
              _ -> {
                let shape = tools.create_shape(model.selected_tool, start, #(x, y))
                Model(..model, preview: shape)
              }
            }
          }
        }
      }
  }
}

// VIEW

fn view(model: Model) -> Element(Message) {
  let drawbles = case model.preview {
    None -> model.shapes
    Some(shape) -> list.append(model.shapes, [shape])
  }

  html.div([
    attribute.attribute("tabindex", "0"),
    event.on_keydown(fn (key) {
      input.keyboard_shortcut(key)
    })
  ], [
    html.text("Whiteboard"),
    
    tool_bar(),

    svg.svg([
        attribute.attribute("width", "800"),
        attribute.attribute("height", "500"),
        attribute.attribute("style", "background: #202020"),
        event.on("mousedown", input.mouse_decoder(input.MouseDown)),
        event.on("mouseup", input.mouse_decoder(input.MouseUp)),
        event.on("mousemove", input.mouse_decoder(input.MouseMove))
    ], list.index_map(drawbles, fn(shape, i) {
      let selected = list.contains(model.selected_shapes, i)

      renderer.draw(shape, selected)
    })
  )])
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

fn create_button(name: String, message: Message) -> Element(Message) {
    html.button(
        [event.on_click(message)],
        [html.text(name)]
    )
}
