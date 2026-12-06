import gleam/dynamic/decode

import white_board/tools.{type Tool}

pub type Message {
  NoOp
  SelectTool(Tool)
  Clear
  MouseDown(x: Int, y:Int)
  MouseUp(x:Int, y:Int)
  MouseMove(x:Int, y:Int)
  DeleteSelection
}

pub fn mouse_decoder(
  message: fn(Int, Int) -> Message
) -> decode.Decoder(Message) {
  use x <- decode.field("offsetX", decode.int)
  use y <- decode.field("offsetY", decode.int)

  decode.success(message(x, y))
}

pub fn keyboard_shortcut(key: String) -> Message {
  case key {
    "p" -> SelectTool(tools.Pen)
    "r" -> SelectTool(tools.Rectangle)
    "c" -> SelectTool(tools.Circle)
    "s" -> SelectTool(tools.Select)
    "Delete" -> DeleteSelection
    _ -> NoOp
  }
}
