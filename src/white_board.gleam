//Gleam
import gleam/option.{None}

//Lustre
import lustre

//My stuff
import white_board/board.{type Model, Model}
import white_board/input.{type Message}
import white_board/selection
import white_board/renderer
import white_board/tools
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

    input.DeleteSelection -> selection.delete_selection(model)

    input.Clear -> Model(
      ..model,
      shapes: [],
      selected_shapes: [],
      drag_start: None,
      preview: None,
    )

    //mose down
    input.MouseDown(x, y) -> {
      case model.selected_tool {
        tools.Select -> {
          let s_shapes = selection.select_at(model.shapes, #(x, y))

          Model(..model, selected_shapes: s_shapes)
        }
        _, -> drawing.begin_drag(model, #(x, y))
      }
    }

    //mouse move
    input.MouseMove(x, y) -> {
      drawing.update_drag(model, #(x, y))
    }

    //mouse up
    input.MouseUp(x, y) -> {
      drawing.finish_drag(model, #(x, y))
    }
  }
}

