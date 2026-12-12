package src

import "core:fmt"
import rl "vendor:raylib"

BOARD_LIST_RECT_WIDTH: f32
BOARD_LIST_RECT_HEIGHT :: 50

uiBoardListRect :: proc(i: int) -> rl.Rectangle {
	return rl.Rectangle {
		f32(i) * BOARD_LIST_RECT_WIDTH,
		0,
		BOARD_LIST_RECT_WIDTH,
		BOARD_LIST_RECT_HEIGHT * scale,
	}
}

uiBoardListDeleteRect :: proc(i: int) -> rl.Rectangle {
	return rl.Rectangle {
		(f32(i) + 1) * BOARD_LIST_RECT_WIDTH - ((BOARD_LIST_RECT_HEIGHT - 5) * scale),
		(0 + 5) * scale,
		(BOARD_LIST_RECT_HEIGHT - 10) * scale,
		(BOARD_LIST_RECT_HEIGHT - 10) * scale,
	}
}

uiBoardListAddRect :: proc(i: int) -> rl.Rectangle {
	if i == 1 {
		return rl.Rectangle {
			0 * (BOARD_LIST_RECT_WIDTH),
			0,
			BOARD_LIST_RECT_HEIGHT * scale,
			BOARD_LIST_RECT_HEIGHT * scale,
		}
	} else {
		return rl.Rectangle {
			f32(i) * (BOARD_LIST_RECT_WIDTH),
			0,
			BOARD_LIST_RECT_HEIGHT * scale,
			BOARD_LIST_RECT_HEIGHT * scale,
		}
	}
}

drawBoardListRect :: proc(i: int, color: rl.Color) {
	rect := uiBoardListRect(i)
	text := fmt.ctprintf("%d", i + 1)
	fontSize := (FONT_SIZE - 20) * scale
	rl.DrawRectanglePro(rect, {0, 0}, 0, color)
	rl.DrawRectangleLinesEx(rect, 2, rl.BLACK)
	rl.DrawTextEx(
		uiFONT,
		text,
		{
			(BOARD_LIST_RECT_WIDTH / 6) + (f32(i) * BOARD_LIST_RECT_WIDTH),
			rect.y + textCenterY(text, rect.height, fontSize),
		},
		fontSize,
		FONT_SPACING,
		rl.BLACK,
	)
}

drawBoardListRectTextCenter :: proc(rect: rl.Rectangle, text: cstring, color: rl.Color) {
	fontSize := (FONT_SIZE - 24) * scale
	rl.DrawRectanglePro(rect, {0, 0}, 0, color)
	rl.DrawRectangleLinesEx(rect, 2, rl.BLACK)
	rl.DrawTextEx(
		uiFONT,
		text,
		{
			rect.x + textCenterX(text, rect.width, fontSize),
			rect.y + textCenterY(text, rect.height, fontSize),
		},
		fontSize,
		FONT_SPACING,
		rl.BLACK,
	)
}

drawBoardListRectFocus :: proc(rect: rl.Rectangle, text: cstring, c1: rl.Color, c2: rl.Color) {
	if rl.CheckCollisionPointRec(rl.GetMousePosition(), rect) {
		drawBoardListRectTextCenter(rect, text, c1)
	} else {
		drawBoardListRectTextCenter(rect, text, c2)
	}
}

drawBoardList :: proc(boards: [dynamic]Board, cursor: i32) {
	mousePos := rl.GetMousePosition()
	textDelete := cstring("-")
	textAdd := cstring("+")
	if len(boards) > 1 {
		for _, i in boards {
			if i32(i) == cursor {
				drawBoardListRect(i, rl.SKYBLUE)
				drawBoardListRectFocus(uiBoardListDeleteRect(i), textDelete, rl.MAROON, rl.RED)
			} else {
				if rl.CheckCollisionPointRec(mousePos, uiBoardListRect(i)) {
					drawBoardListRect(i, rl.GOLD)
				} else {
					drawBoardListRect(i, BOARD_GOLD)
				}
			}
		}
	}
	if len(boards) < 10 {
		drawBoardListRectFocus(uiBoardListAddRect(len(boards)), textAdd, rl.BEIGE, rl.RAYWHITE)
	}
}
