package src

import rl "vendor:raylib"

inputPhase :: proc(aS: ^AppState) {
	switch aS.state {
	case .BoardSelection:
		inputBoardSelection(aS)
	case .MainLoop:
		inputMainLoop(aS)
	case .SlotSelected:
		inputSlotSelected(aS)
	case .SlotTextureTrade:
		inputSlotTextureTrade(aS)
	case .CardZoom:
		inputCardZoom(&aS.state)
	case .AppExitWarning:
		inputExitWarning(&aS.state, &aS.shouldQuit)
	}
}

keyboardCursorMovement :: proc(cursor: ^i32, delta: i32, hi: i32, key: rl.KeyboardKey) {
	if (rl.IsKeyPressed(key)) {
		cursor^ = clamp(cursor^ + delta, 0, hi)
	}
}

didMouseNotMove :: proc() -> bool {
	return rl.GetMouseDelta() == 0
}

mousePress :: proc(button: rl.MouseButton, focus: rl.Rectangle) -> bool {
	return(
		rl.IsMouseButtonPressed(button) &&
		rl.CheckCollisionPointRec(rl.GetMousePosition(), focus) \
	)
}

mouseBoardSelection :: proc(cursor: ^i32) {
	if didMouseNotMove() {
		return
	}
	mousePos := rl.GetMousePosition()
	for bn in boardName {
		if rl.CheckCollisionPointRec(mousePos, uiBoardFocusRect(i32(bn))) {
			cursor^ = i32(bn)
			break
		}
	}
}

mouseSlotFinder :: proc(slots: [dynamic]Slot, cursor: ^i32) {
	if didMouseNotMove() {
		return
	}
	mousePos := rl.GetMousePosition()
	for slot, i in slots {
		if (rl.CheckCollisionPointRec(mousePos, normalizedToPixel(slot.rectangle))) {
			cursor^ = i32(i)
			break
		}
	}
}

inputBoardSelection :: proc(aS: ^AppState) {
	mouseBoardSelection(&aS.selectedBoard)
	keyboardCursorMovement(&aS.selectedBoard, -1, len(boardName) - 1, .UP)
	keyboardCursorMovement(&aS.selectedBoard, +1, len(boardName) - 1, .DOWN)
	if (rl.IsKeyPressed(.ENTER) || mousePress(.LEFT, uiBoardFocusRect(aS.selectedBoard))) {
		aS.state = .MainLoop
		if len(aS.boards) == 0 {
			rl.MaximizeWindow()
		}
		setupBoard(aS.selectedBoard, &aS.boards, &aS.boardsCursor)
		aS.selectedBoard = 0
	} else if rl.IsKeyPressed(.ESCAPE) && len(aS.boards) == 0 {
		aS.shouldQuit = true
	} else if rl.IsKeyPressed(.ESCAPE) && len(aS.boards) > 0 {
		aS.state = .MainLoop
	}
}

inputMainLoop :: proc(aS: ^AppState) {
	if inputSelectBoard(aS) { 	// only run the main loop if the state was not changed
		currentBoard := getCurrentBoardPtr(&aS.boards, aS.boardsCursor)
		mouseSlotFinder(currentBoard.slots, &currentBoard.cursor)
		keyboardCursorMovement(&currentBoard.cursor, -1, currentBoard.size - 1, .LEFT)
		keyboardCursorMovement(&currentBoard.cursor, +1, currentBoard.size - 1, .RIGHT)
		if rl.IsKeyPressed(.ESCAPE) {
			aS.state = .AppExitWarning
		} else if !checkSlotTexture(getCurrentSlot(currentBoard^)) &&
		   (rl.IsKeyPressed(.ENTER) ||
				   mousePress(.LEFT, getSlotRect(getCurrentSlot(currentBoard^)))) {
			aS.state = .SlotSelected
		}
		if checkSlotTexture(getCurrentSlot(currentBoard^)) {
			if (rl.IsKeyPressed(.ENTER) ||
				   mousePress(.LEFT, getSlotRect(getCurrentSlot(currentBoard^)))) {
				aS.state = .CardZoom
			} else if (rl.IsKeyPressed(.SPACE) && len(currentBoard.decks) == 1) {
				currentBoard.tradingSlot = currentBoard.cursor
				aS.state = .SlotTextureTrade
			} else if (rl.IsKeyPressed(.BACKSPACE)) {
				slotTextureClear(getCurrentSlotPtr(currentBoard))
			}
		}
		when ODIN_DEBUG { 	// for debugging the error / log system
			if rl.IsKeyPressed(.U) {
				aS.error = errorCreateDebug()
				aS.shouldQuit = true
			}
		}
	}
}

inputSelectBoard :: proc(aS: ^AppState) -> bool { 	// false means state was changed
	if (rl.IsKeyPressed(.R) || mousePress(.LEFT, uiBoardListDeleteRect(int(aS.boardsCursor)))) &&
	   len(aS.boards) > 1 {
		boardDelete(getCurrentBoardPtr(&aS.boards, aS.boardsCursor))
		ordered_remove(&aS.boards, aS.boardsCursor)
		aS.boardsCursor = max(aS.boardsCursor - 1, 0)
	}
	for i in 0 ..< len(aS.boards) {
		if (mousePress(.LEFT, uiBoardListRect(i))) {
			aS.boardsCursor = i32(i)
		}
	}
	for c := rl.GetCharPressed(); c >= '0' && c <= '9'; c = rl.GetCharPressed() {
		cursor := i32(c - '0') - 1
		if cursor == -1 && len(aS.boards) == 10 {
			aS.boardsCursor = 9
		} else if cursor > -1 && int(cursor) < len(aS.boards) {
			aS.boardsCursor = cursor
		}
	}
	if (rl.IsKeyPressed(.T) || mousePress(.LEFT, uiBoardListAddRect(len(aS.boards)))) &&
	   len(aS.boards) < 10 {
		aS.state = .BoardSelection
		return false
	}
	return true
}

inputSlotSelected :: proc(aS: ^AppState) {
	currentBoard := getCurrentBoardPtr(&aS.boards, aS.boardsCursor)
	if checkSlotTexture(getCurrentSlot(currentBoard^)) ||
	   rl.IsKeyPressed(.ESCAPE) ||
	   mousePress(.RIGHT, getSlotRect(getCurrentSlot(currentBoard^))) {
		aS.cardSelectionBuff = 0
		aS.state = .MainLoop
	} else if (rl.IsKeyPressed(.ENTER) ||
		   mousePress(.LEFT, getSlotRect(getCurrentSlot(currentBoard^)))) &&
	   aS.cardSelectionBuff >= 1 {
		err := slotTextureLoad(
			getCurrentDeckPtr(currentBoard),
			getCurrentSlotPtr(currentBoard),
			aS.cardSelectionBuff - 1,
		)
		if err == nil {
			aS.cardSelectionBuff = 0
			aS.state = .MainLoop
		} else {
			aS.error = errorCreate(err)
			aS.shouldQuit = true
		}
	} else if (rl.IsKeyPressed(.BACKSPACE)) {
		if aS.cardSelectionBuff > 0 {
			aS.cardSelectionBuff /= 10
		}
	} else {
		for c := rl.GetCharPressed(); c != 0; c = rl.GetCharPressed() {
			if c >= '0' && c <= '9' {
				aS.cardSelectionBuff = (aS.cardSelectionBuff * 10) + i32((c - '0'))
			}
		}
		buffOOB(&aS.cardSelectionBuff, getCurrentDeck(currentBoard^))
	}
}

inputSlotTextureTrade :: proc(aS: ^AppState) {
	currentBoard := getCurrentBoardPtr(&aS.boards, aS.boardsCursor)
	mouseSlotFinder(currentBoard.slots, &currentBoard.tradingSlot)
	keyboardCursorMovement(&currentBoard.tradingSlot, -1, currentBoard.size - 1, .LEFT)
	keyboardCursorMovement(&currentBoard.tradingSlot, +1, currentBoard.size - 1, .RIGHT)
	if (rl.IsKeyPressed(.ESCAPE)) {
		aS.state = .MainLoop
	} else if (rl.IsKeyPressed(.SPACE) ||
		   mousePress(.LEFT, getSlotRect(getTradingSlot(currentBoard^)))) {
		slotTextureTrade(getCurrentSlotPtr(currentBoard), getTradingSlotPtr(currentBoard))
		currentBoard.cursor = currentBoard.tradingSlot
		aS.state = .MainLoop
	}
}

inputCardZoom :: proc(state: ^CurrentState) {
	if (rl.IsKeyPressed(.ENTER) || mousePress(.LEFT, getScreenRect())) {
		state^ = .MainLoop
	} else if (rl.IsKeyPressed(.ESCAPE)) {
		state^ = .MainLoop
	}
}

inputExitWarning :: proc(state: ^CurrentState, shouldQuit: ^bool) {
	if (rl.IsKeyPressed(.ESCAPE) || rl.IsMouseButtonPressed(.LEFT)) {
		state^ = .MainLoop
	} else if (rl.IsKeyPressed(.ENTER)) {
		shouldQuit^ = true
	}
}
