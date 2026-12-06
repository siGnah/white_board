import gleam/option.{type Option, None, Some}

//my stuff
import white_board/shapes.{type Shape}
import white_board/tools.{type Tool}

pub fn init(_flags: Nil) -> Model {
  Model(
    shapes: [],
    selected_shapes: [],
    selected_tool: tools.Select,
    drag_start: None,
    preview: None
  )
}

pub type Model {
  Model(
    shapes: List(Shape),
    selected_shapes: List(Int),
    selected_tool: Tool,
    drag_start: Option(#(Int, Int)),
    preview: Option(Shape)
  )
}
