import gleam/option.{type Option, Some, None}

import dream_uuid

import white_board/shapes.{type Shape}
import white_board/tools.{type Tool}
import white_board/board.{type Model, Model}

fn create_shape(
  tool: Tool,
  start: #(Int, Int),
  end: #(Int, Int)
) -> Option(Shape) {
  
  case tool {
    tools.Rectangle -> Some(shapes.rec_from_drag(start, end))
    tools.Circle -> Some(shapes.cir_from_drag(start, end))
    tools.Pen -> None
    tools.Select -> None
  }
}

pub fn begin_drag(
  model: Model,
  point: #(Int, Int)
) -> Model {
  let preview = case model.selected_tool {
    tools.Pen -> Some(shapes.Stroke("", [point]))
    _ -> None
  }

  Model(
    ..model,
    drag_start: Some(point),
    preview: preview
  )
}

pub fn update_drag(
  model: Model,
  point: #(Int, Int)
) -> Model {
  case model.drag_start {
    None -> model
    Some(start) -> {
      case model.selected_tool {
        tools.Pen -> Model(..model, preview: shapes.extend_stroke(model.preview, point))
        _ -> {
          let shape = create_shape(model.selected_tool, start, point)
          Model(..model, preview: shape)
        }
      }
    }
  }
}

pub fn finish_drag(
  model: Model,
  point: #(Int, Int)
) -> Model {
  case model.drag_start {
    None -> model
    Some(start) -> {
      let shape = case model.selected_tool {
        tools.Pen -> model.preview
        _, -> create_shape(model.selected_tool, start, point)
      }


      
      
      case shape {
        Some(new_shape) -> {
          let id = dream_uuid.v4() |> dream_uuid.to_string()

          let new_shape = shapes.set_id(new_shape, id)
          
          Model(
            ..model,
            shapes: [new_shape, ..model.shapes],
            drag_start: None,
            preview: None
          )
        }
        None -> Model(..model, drag_start: None, preview: None)
      }
    }
  }
}
