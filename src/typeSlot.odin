package src

import "core:fmt"
import jpeg "core:image/jpeg"
import rl "vendor:raylib"

SLOT_BORDER_PIXEL_DIST :: 20.0
SLOT_BORDER_THICKNESS :: 15

@(private = "file")
SLOT_MARKER :: rl.Color{255, 0, 255, 255}

Slot :: struct {
	using rectangle: rl.Rectangle,
	texture:         rl.Texture2D,
}

findMarkers :: proc(image: ^rl.Image, numberMarkers: i32) -> [dynamic]rl.Vector2 {
	markers := [dynamic]rl.Vector2{}
	width := image.width
	height := image.height
	count := width * height
	bgColors := rl.LoadImageColors(image^)
	defer (rl.UnloadImageColors(bgColors))
	for c, i in bgColors[:count] {
		if (c == SLOT_MARKER) {
			append(&markers, rl.Vector2{f32(i32(i) % width), f32(i32(i) / width)})
			if (i == 0) {
				rl.ImageDrawPixel(image, i32(i) % width, i32(i) / width, rl.WHITE)
			} else {
				rl.ImageDrawPixel(image, i32(i) % width, i32(i) / width, bgColors[i - 1])
			}
		}
	}
	if (i32(len(markers)) != numberMarkers) {
		fmt.eprintfln(
			"Incorrect number of markers for board type. Expected: %d; Got: %d.",
			numberMarkers,
			len(markers),
		)
		panic("Incorrect number of markers for board type.")
	}
	return markers
}

createSlots :: proc(board: ^Board, image: ^rl.Image) {
	markers := findMarkers(image, board.size * 2)
	defer (delete(markers))
	for &slot in board.slots {
		topLeft := markers[0]
		botRight := rl.Vector2{}
		botRightIndex := 0
		for marker, i in markers {
			if marker.y > topLeft.y {
				botRight = marker
				botRightIndex = i
				break
			}
		}
		slot.rectangle = rl.Rectangle {
			x      = f32(topLeft.x) / f32(image.width),
			y      = f32(topLeft.y) / f32(image.height),
			width  = f32(botRight.x - topLeft.x) / f32(image.width),
			height = f32(botRight.y - topLeft.y) / f32(image.height),
		}
		ordered_remove(&markers, botRightIndex)
		ordered_remove(&markers, 0)
	}
}

slotTextureClear :: proc(slot: ^Slot) {
	if slot.texture.id != 0 {
		rl.UnloadTexture(slot.texture)
	}
	slot.texture = {}
}

@(require_results)
slotTextureLoad :: proc(deck: ^Deck, slot: ^Slot, cardIndex: i32) -> (error: jpeg.Error) {
	if cardIndex < i32(len(deck.cards)) {
		tmpText, err := loadJPG(deck.path[deck.cards[cardIndex]].data)
		if err == nil {
			slot.texture = tmpText
			ordered_remove(&deck.cards, cardIndex)
		} else {
			return err
		}
	}
	return nil
}

slotTextureTrade :: proc(currentSlot: ^Slot, tradingSlot: ^Slot) {
	currentSlot.texture, tradingSlot.texture = tradingSlot.texture, currentSlot.texture
}
