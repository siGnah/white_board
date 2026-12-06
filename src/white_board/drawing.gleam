import gleam/option.{type Option, Some, None}

import white_board/shapes.{type Shape}
import white_board/tools.{type Tool}
import white_board/board.{type Model, Model}

pub fn create_shape(
  tool: Tool,
  start: #(Int, Int),
  end: #(Int, Int)
) -> Option(Shape){
  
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
    tools.Pen -> Some(shapes.Stroke([point]))
    _ -> None
  }

  Model(
    ..model,
    drag_start: Some(point),
    preview: preview
  )
}
