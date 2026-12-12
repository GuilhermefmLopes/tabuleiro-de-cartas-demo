package src

import rl "vendor:raylib"

// HL = horizontal line
HL_PAD_X :: 20
HL_PAD_Y :: 10

uiLargestBoardDisplayName :: proc() -> f32 {
	largestWidth := f32(0)
	for bn in boardDisplayName {
		currentWidth := (rl.MeasureTextEx(uiFONT, bn, FONT_SIZE * menuScale, FONT_SPACING).x)
		if largestWidth < currentWidth {
			largestWidth = currentWidth
		}
	}
	return largestWidth
}

uiBoardSelectionListHeight :: proc() -> f32 {
	return f32(len(boardName) - 1) * (BG_SELECT_ROW_HEIGHT * menuScale) + (FONT_SIZE * menuScale)
}

uiBoardSelectionHeight :: proc(board: i32) -> f32 {
	startY := max(
		(f32(rl.GetScreenHeight()) - uiBoardSelectionListHeight()) / 2.0,
		BG_SELECT_PADDING * menuScale,
	)
	return startY + (f32(board) * (BG_SELECT_ROW_HEIGHT * menuScale))
}

uiBoardFocusRect :: proc(focus: i32) -> rl.Rectangle {
	pos, size := uiBoardDisplayNamePosition(focus)
	return rl.Rectangle {
		x = pos.x - (HL_PAD_X * menuScale),
		y = pos.y - (HL_PAD_Y * menuScale),
		width = size.x + 2 * (HL_PAD_X * menuScale),
		height = (FONT_SIZE * menuScale) + 2 * (HL_PAD_Y * menuScale),
	}
}

uiBoardDisplayNamePosition :: proc(board: i32) -> (pos: rl.Vector2, size: rl.Vector2) {
	currentBoardMeasures := textMeasure(boardDisplayName[boardName(board)], FONT_SIZE * menuScale)
	return {
			textCenterX(
				boardDisplayName[boardName(board)],
				f32(rl.GetScreenWidth()),
				FONT_SIZE * menuScale,
			),
			uiBoardSelectionHeight(board),
		},
		currentBoardMeasures
}

drawBoardSelection :: proc() {
	monitor := rl.GetCurrentMonitor()
	minWidth := f32(rl.GetMonitorWidth(monitor)) / 3.0
	minHeight := f32(rl.GetMonitorHeight(monitor)) * 0.40
	contentWidth := uiLargestBoardDisplayName() + (BG_SELECT_PADDING * menuScale)
	contentHeight := uiBoardSelectionListHeight() + (2 * BG_SELECT_PADDING * menuScale)
	targetWidth := max(contentWidth, minWidth)
	targetHeight := max(contentHeight, minHeight)

	for bn in boardName {
		bnText := boardDisplayName[bn]
		height := uiBoardSelectionHeight(i32(bn))
		rl.DrawTextEx(
			uiFONT,
			bnText,
			{textCenterX(bnText, f32(rl.GetScreenWidth()), FONT_SIZE * menuScale), height},
			FONT_SIZE * menuScale,
			FONT_SPACING,
			BOARD_NAVY,
		)
	}
	if ((rl.GetScreenWidth() != i32(targetWidth) || rl.GetScreenHeight() != i32(targetHeight)) &&
		   !rl.IsWindowMaximized()) {
		rl.SetWindowSize(i32(targetWidth), i32(targetHeight))
	}
}

drawBoardSelectionFocus :: proc(currentBoard: i32) {
	rl.DrawRectanglePro(uiBoardFocusRect(currentBoard), {0, 0}, 0, BOARD_GOLD)
}
