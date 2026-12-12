package src

import rl "vendor:raylib"

cardZoomRect :: proc(texture: rl.Texture2D) -> rl.Rectangle {
	maxW := f32(.85) * f32(rl.GetScreenWidth())
	maxH := f32(.85) * f32(rl.GetScreenHeight())
	cardZoomScale := min(maxW / f32(texture.width), maxH / f32(texture.height))
	zoomedW := f32(texture.width) * cardZoomScale
	zoomedH := f32(texture.height) * cardZoomScale
	return rl.Rectangle {
		f32((f32(rl.GetScreenWidth()) - zoomedW) / 2),
		f32((f32(rl.GetScreenHeight()) - zoomedH) / 2),
		zoomedW,
		zoomedH,
	}
}

drawCardZoom :: proc(slot: Slot) {
	zoomRect := cardZoomRect(slot.texture)
	rl.DrawRectangle(0, 0, rl.GetScreenWidth(), rl.GetScreenHeight(), rl.Color{0, 0, 0, 160})
	rl.DrawTexturePro(
		slot.texture,
		rl.Rectangle{0, 0, f32(slot.texture.width), f32(slot.texture.height)},
		zoomRect,
		{0, 0},
		0,
		rl.WHITE,
	)
}
