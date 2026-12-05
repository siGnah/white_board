import gleam/option.{type Option, Some, None}
import white_board/shapes.{type Shape}

pub type Tool {
  Select
  Rectangle
  Circle
  Pen
}

pub fn create_shape(
  tool: Tool,
  start: #(Int, Int),
  end: #(Int, Int)
) -> Option(Shape){
  
  case tool {
    Rectangle -> Some(shapes.rec_from_drag(start, end))
    Circle -> Some(shapes.cir_from_drag(start, end))
    Pen -> None
    Select -> None
  }
}
