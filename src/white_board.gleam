//Gleam
import gleam/option.{Some, None}

//Lustre
import lustre

//My stuff
import white_board/board.{type Model, Model}
import white_board/input.{type Message}
import white_board/selection
import white_board/renderer
import white_board/tools
import white_board/shapes
import white_board/drawing

pub fn main() -> Nil {
  let app = lustre.simple(board.init, update, renderer.view)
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
          let s_shapes = selection.select_at(model.shapes, #(x, y))

          Model(..model, selected_shapes: s_shapes)
        }
        _, -> drawing.begin_drag(model, #(x, y))
      }
    }

    //mouse up
    input.MouseUp(x, y) -> {
      case model.drag_start {
        None -> model
        Some(start) -> {
          let shape = case model.selected_tool {
            tools.Pen -> model.preview
            _, -> drawing.create_shape(model.selected_tool, start, #(x, y))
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
              let shape = drawing.create_shape(model.selected_tool, start, #(x, y))
              Model(..model, preview: shape)
            }
          }
        }
      }
    }
  }
}

