package src

import rl "vendor:raylib"

getCurrentSlot :: proc(board: Board) -> Slot {
	return board.slots[board.cursor]
}

getCurrentSlotPtr :: proc(board: ^Board) -> ^Slot {
	return &board.slots[board.cursor]
}

getTradingSlot :: proc(board: Board) -> Slot {
	return board.slots[board.tradingSlot]
}

getTradingSlotPtr :: proc(board: ^Board) -> ^Slot {
	return &board.slots[board.tradingSlot]
}

checkSlotTexture :: proc(slot: Slot) -> bool {
	return slot.texture.id != 0
}

getSlotRect :: proc(slot: Slot) -> rl.Rectangle {
	return normalizedToPixel(slot.rectangle)
}

getScreenRect :: proc() -> rl.Rectangle {
	return rl.Rectangle{0, 0, f32(rl.GetScreenWidth()), f32(rl.GetScreenHeight())}
}

getCurrentBoard :: proc(boards: [dynamic]Board, cursor: i32) -> Board {
	return boards[cursor]
}

getCurrentBoardPtr :: proc(boards: ^[dynamic]Board, cursor: i32) -> ^Board {
	return &boards[cursor]
}

textCenterX :: proc(text: cstring, width: f32, fontSize: f32) -> f32 {
	return (width / 2) - (textMeasure(text, fontSize).x / 2)
}

textCenterY :: proc(text: cstring, height: f32, fontSize: f32) -> f32 {
	return (height / 2) - (textMeasure(text, fontSize).y / 2)
}

textMeasure :: proc(
	text: cstring,
	fontSize: f32,
	font := uiFONT,
	fontSpacing := FONT_SPACING,
) -> rl.Vector2 {
	return rl.MeasureTextEx(font, text, fontSize, f32(fontSpacing))
}

normalizedToPixel :: proc(r: rl.Rectangle) -> rl.Rectangle {
	return rl.Rectangle {
		r.x * f32(rl.GetScreenWidth()),
		r.y * f32(rl.GetScreenHeight()),
		r.width * f32(rl.GetScreenWidth()),
		r.height * f32(rl.GetScreenHeight()),
	}
}

buffOOB :: proc(buff: ^i32, deck: Deck) {
	if (buff^ > i32(len(deck.cards))) {
		buff^ = 0
	}
}
