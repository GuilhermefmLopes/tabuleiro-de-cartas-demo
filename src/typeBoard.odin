package src

import c "core:c"
import rl "vendor:raylib"

boardType :: enum {
	Null   = 0,
	Board2 = 2, // 890 x 220
	Board3 = 3,
	Board5 = 5,
}

boardName :: enum {
	Tabuleiro3,
	Tabuleiro5,
	Perguntas_Palavras,
}

boardNameType := [boardName]boardType {
	.Tabuleiro3         = .Board3,
	.Tabuleiro5         = .Board5,
	.Perguntas_Palavras = .Board2,
}

boardNameDeckType := [boardName]DeckType {
	.Tabuleiro3         = .Principal,
	.Tabuleiro5         = .Principal,
	.Perguntas_Palavras = .Duplo,
}

boardDisplayName := [boardName]cstring {
	.Tabuleiro3         = "Tabuleiro de 3 Cartas",
	.Tabuleiro5         = "Tabuleiro de 5 Cartas",
	.Perguntas_Palavras = "Perguntas e Palavras",
}

Board :: struct {
	slots:       [dynamic]Slot,
	decks:       [dynamic]Deck,
	size:        i32,
	cursor:      i32,
	tradingSlot: i32,
	texture:     rl.Texture2D,
}

boardCreate :: proc(bt: boardType) -> Board {
	board := Board{}
	board.size = i32(bt)
	board.slots = make([dynamic]Slot, board.size)
	return board
}

setupBoard :: proc(selectedBoard: i32, boards: ^[dynamic]Board, cursor: ^i32) {
	bn := boardName(selectedBoard)
	append(boards, boardCreate(boardNameType[bn]))
	board := getCurrentBoardPtr(boards, i32(len(boards) - 1))
	cursor^ = i32(len(boards) - 1)
	createDecks(board, bn)
	tmpImage2 := rl.LoadImageFromMemory(
		".png",
		raw_data(backgroundPaths[bn]),
		c.int(len(backgroundPaths[bn])),
	)
	defer (rl.UnloadImage(tmpImage2))
	createSlots(board, &tmpImage2)
	board.texture = rl.LoadTextureFromImage(tmpImage2)
	// removes fuzziness from the background image
	rl.SetTextureFilter(board.texture, .BILINEAR)
}

boardDelete :: proc(board: ^Board) {
	if board.texture.id != 0 {
		rl.UnloadTexture(board.texture)
	}
	for slot in board.slots {
		if slot.texture.id != 0 {
			rl.UnloadTexture(slot.texture)
		}
	}
	for deck in board.decks {
		delete(deck.cards)
	}
	delete(board.slots)
	delete(board.decks)
	board^ = {}
}
