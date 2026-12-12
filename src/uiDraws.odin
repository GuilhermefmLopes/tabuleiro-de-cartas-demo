package src

import "core:fmt"
import rl "vendor:raylib"

CARD_INDEX_PADDING :: 105

REMAINING_CARDS_PADDING :: 75

BG_SELECT_ROW_HEIGHT :: 100
BG_SELECT_PADDING :: 100


drawPhase :: proc(aS: ^AppState) {
	currentSlot: Slot
	drawFrameStart(aS.state, aS.boards, aS.boardsCursor)
	if aS.state in BOARD_SCENE_STATES {
		currentSlot = getCurrentSlot(getCurrentBoard(aS.boards, aS.boardsCursor))
	}
	switch aS.state {
	case .BoardSelection:
		drawBoardSelectionFocus(aS.selectedBoard)
		drawBoardSelection()
	case .MainLoop:
		drawSlotFocus(currentSlot, rl.SKYBLUE)
	case .SlotSelected:
		drawSlotFocus(currentSlot, rl.LIME)
		drawCardSelectionBuff(currentSlot, aS.cardSelectionBuff)
	case .SlotTextureTrade:
		drawSlotFocus(currentSlot, rl.LIME)
		drawSlotFocus(getTradingSlot(getCurrentBoard(aS.boards, aS.boardsCursor)), rl.GREEN)
	case .CardZoom:
		drawCardZoom(currentSlot)
	case .AppExitWarning:
		drawExitWarning()
	}
	rl.EndDrawing()
	free_all(context.temp_allocator)
}

drawFrameStart :: proc(state: CurrentState, boards: [dynamic]Board, cursor: i32) {
	rl.BeginDrawing()
	rl.ClearBackground(BOARD_CREAM)
	if state in BOARD_SCENE_STATES {
		board := getCurrentBoard(boards, cursor)
		drawBoard(board.texture)
		for slot in board.slots {
			if slot.texture.id != 0 {
				drawSlotTexture(slot)
			} else if boardType(board.size) == .Board2 {
				drawCardBackSlim(slot)
			} else {
				drawCardBackLarge(slot)
			}
		}
		drawBoardList(boards, cursor)
		drawRemainingCards(board.decks)
	}
}

drawCardBackLarge :: proc(slot: Slot) {
	rl.DrawTexturePro(
		cardBackTextureLarge,
		rl.Rectangle{0, 0, f32(cardBackTextureLarge.width), f32(cardBackTextureLarge.height)},
		normalizedToPixel(slot.rectangle),
		{0, 0},
		0,
		rl.WHITE,
	)
}

drawCardBackSlim :: proc(slot: Slot) {
	rl.DrawTexturePro(
		cardBackTextureSlim,
		rl.Rectangle{0, 0, f32(cardBackTextureSlim.width), f32(cardBackTextureSlim.height)},
		normalizedToPixel(slot.rectangle),
		{0, 0},
		0,
		rl.WHITE,
	)
}

drawBoard :: proc(boardTexture: rl.Texture2D) {
	rl.DrawTexturePro(
		boardTexture,
		rl.Rectangle{0, 0, f32(boardTexture.width), f32(boardTexture.height)},
		rl.Rectangle{0, 0, f32(rl.GetScreenWidth()), f32(rl.GetScreenHeight())},
		{0, 0},
		0,
		rl.WHITE,
	)
}

drawSlotTexture :: proc(slot: Slot) {
	rl.DrawTexturePro(
		slot.texture,
		rl.Rectangle{0, 0, f32(slot.texture.width), f32(slot.texture.height)},
		normalizedToPixel(slot.rectangle),
		{0, 0},
		0,
		rl.WHITE,
	)
}

drawSlotFocus :: proc(slot: Slot, color: rl.Color) {
	focusRect := normalizedToPixel(slot.rectangle)
	focusRect.x -= SLOT_BORDER_PIXEL_DIST * scale
	focusRect.y -= SLOT_BORDER_PIXEL_DIST * scale
	focusRect.width += (SLOT_BORDER_PIXEL_DIST * 2) * scale
	focusRect.height += (SLOT_BORDER_PIXEL_DIST * 2) * scale
	rl.DrawRectangleLinesEx(focusRect, SLOT_BORDER_THICKNESS * scale, color)
}

drawCardSelectionBuff :: proc(currentSlot: Slot, buff: i32) {
	if (buff != 0) {
		text := fmt.ctprintf("%i", buff)
		slotRect := normalizedToPixel(currentSlot.rectangle)
		rl.DrawTextEx(
			uiFONT,
			text,
			{
				slotRect.x + textCenterX(text, slotRect.width, FONT_SIZE * scale),
				slotRect.y + slotRect.height - CARD_INDEX_PADDING * scale,
			},
			FONT_SIZE * scale,
			FONT_SPACING,
			BOARD_NAVY,
		)
	}
}

drawRemainingCards :: proc(decks: [dynamic]Deck) {
	for deck, i in decks {
		tmpStr := fmt.ctprintf("Cartas no baralho %s: %i", deck.name, len(deck.cards))
		rl.DrawTextEx(
			uiFONT,
			tmpStr,
			{
				10 * scale,
				f32(rl.GetScreenHeight()) -
				(REMAINING_CARDS_PADDING * scale) * f32(len(decks) - i),
			},
			(FONT_SIZE - 24) * scale,
			FONT_SPACING,
			BOARD_NAVY,
		)
	}
}
