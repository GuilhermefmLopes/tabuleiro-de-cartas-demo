package src

import rl "vendor:raylib"

main :: proc() {
	aS := AppState {
		state      = .BoardSelection,
		shouldQuit = false,
	}

	windowStart(&aS)
	for !aS.shouldQuit {
		scale = f32(rl.GetScreenHeight()) / REFERENCE_HEIGHT
		menuScale = f32(rl.GetMonitorHeight(rl.GetCurrentMonitor())) / MENU_REFERENCE_HEIGHT
		BOARD_LIST_RECT_WIDTH = f32(rl.GetScreenWidth()) / 10
		inputPhase(&aS)
		if rl.WindowShouldClose() {
			if len(aS.boards) > 0 {
				aS.cardSelectionBuff = 0
				aS.state = .AppExitWarning
			} else {
				break
			}
		}
		drawPhase(&aS)
	}
	windowClose(&aS)
}
