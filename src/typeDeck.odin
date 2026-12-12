package src

import "base:runtime"
import rand "core:math/rand"

DeckType :: enum {
	Principal,
	Duplo,
}

Deck :: struct {
	cards: [dynamic]u8,
	path:  []runtime.Load_Directory_File,
	name:  cstring,
}

makeDeck :: proc(deck: ^Deck, path: []runtime.Load_Directory_File, name: cstring) {
	deck.path = path
	for i in 0 ..< len(path) {
		append(&deck.cards, u8(i))
	}
	rand.shuffle(deck.cards[:])
	deck.name = name
}

createDecks :: proc(board: ^Board, bn: boardName) {
	switch boardNameDeckType[bn] {
	case .Principal:
		board.decks = make([dynamic]Deck, 1)
		makeDeck(&board.decks[0], cardPathsPrincipal, "Principal")
	case .Duplo:
		board.decks = make([dynamic]Deck, 2)
		makeDeck(&board.decks[0], cardPathsQuestions, "Perguntas")
		makeDeck(&board.decks[1], cardPathsWords, "Palavras")
	}
}

getCurrentDeck :: proc(board: Board) -> Deck {
	return board.decks[min(int(board.cursor), len(board.decks) - 1)]
}

getCurrentDeckPtr :: proc(board: ^Board) -> ^Deck {
	return &board.decks[min(int(board.cursor), len(board.decks) - 1)]
}
