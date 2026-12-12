package src

import rl "vendor:raylib"

drawExitWarning :: proc() {
	exitWarningRect := rl.Rectangle {
		x      = f32((rl.GetScreenWidth() / 2)) - 250 * scale,
		y      = f32((rl.GetScreenHeight() / 2)) - 300 * scale,
		width  = 500 * scale,
		height = 350 * scale,
	}
	rl.DrawRectangleRec(exitWarningRect, BOARD_CREAM)
	rl.DrawRectangleLinesEx(exitWarningRect, 16 * scale, BOARD_GOLD)
	drawTextInRect("Sair", exitWarningRect, exitWarningRect.y + 50 * scale, FONT_SIZE * scale)
	drawTextInRect(
		"Confirmar (ENTER)",
		exitWarningRect,
		exitWarningRect.y + 150 * scale,
		(FONT_SIZE - 16) * scale,
	)
	drawTextInRect(
		"Cancelar (ESC)",
		exitWarningRect,
		exitWarningRect.y + 250 * scale,
		(FONT_SIZE - 16) * scale,
	)
}

drawTextInRect :: proc(str: cstring, rect: rl.Rectangle, y: f32, fontSize: f32) {
	rl.DrawTextEx(
		uiFONT,
		str,
		{rect.x + textCenterX(str, rect.width, fontSize), y},
		fontSize,
		FONT_SPACING,
		BOARD_NAVY,
	)
}
