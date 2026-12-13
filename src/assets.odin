package src

import "base:intrinsics"
import c "core:c"
import jpeg "core:image/jpeg"
import rl "vendor:raylib"

backgroundPaths := [boardName][]u8 {
	.Tabuleiro3         = #load("../assets/background/Tabuleiro_3.png"),
	.Tabuleiro5         = #load("../assets/background/Tabuleiro_5.png"),
	.Perguntas_Palavras = #load("../assets/background/Perguntas_Palavras.png"),
}

cardBackLargePath := #load("../assets/CardBack.jpg")
cardBackSlimPath := #load("../assets/CardBackSlim.jpg")

cardPathsPrincipal := #load_directory("../assets/cards/Principal")
cardPathsQuestions := #load_directory("../assets/cards/Duplo/Perguntas")
cardPathsWords := #load_directory("../assets/cards/Duplo/Palavras")

POPPINS_LOAD := #load("../assets/fonts/Poppins/Poppins-Bold.ttf")

cardBackTextureLarge: rl.Texture2D
cardBackTextureSlim: rl.Texture2D

REFERENCE_HEIGHT :: 1788.0 // real height of test monitor window
MENU_REFERENCE_HEIGHT :: 1836.0 // measured monitor height on test monitor

scale: f32
menuScale: f32

uiFONT: rl.Font
FONT_SIZE :: 64
FONT_BAKE_SIZE :: 128
FONT_SPACING :: 0

BOARD_CREAM :: rl.Color{246, 247, 241, 255}
BOARD_GOLD :: rl.Color{213, 186, 144, 255}
BOARD_NAVY :: rl.Color{33, 35, 56, 255}

// core:image changed Image.pixels from bytes.Buffer (with .buf) to [dynamic]u8;
// handle both so the project builds on Odin dev-2026-10 and newer releases.
@(private = "file")
pixelsRawData :: proc(pixels: $T) -> rawptr {
	when intrinsics.type_has_field(T, "buf") {
		return raw_data(pixels.buf)
	} else {
		return raw_data(pixels)
	}
}

@(require_results)
loadJPG :: proc(path: []u8) -> (texture: rl.Texture2D, err: jpeg.Error) {
	tmpImg := jpeg.load_from_bytes(path) or_return
	texture = rl.LoadTextureFromImage(
		rl.Image {
			data = pixelsRawData(tmpImg.pixels),
			width = c.int(tmpImg.width),
			height = c.int(tmpImg.height),
			mipmaps = 1,
			format = .UNCOMPRESSED_R8G8B8,
		},
	)
	rl.GenTextureMipmaps(&texture)
	rl.SetTextureFilter(texture, .TRILINEAR)
	jpeg.destroy(tmpImg)
	return texture, nil
}

@(require_results)
loadCardBacks :: proc() -> (error: jpeg.Error) {
	if textureLarge, err := loadJPG(cardBackLargePath); err == nil {
		cardBackTextureLarge = textureLarge
	} else {
		return err
	}
	if textureSlim, err := loadJPG(cardBackSlimPath); err == nil {
		cardBackTextureSlim = textureSlim
	} else {
		return err
	}
	return nil
}

unloadCardBacks :: proc() {
	rl.UnloadTexture(cardBackTextureSlim)
	rl.UnloadTexture(cardBackTextureLarge)
}

loadUIFont :: proc() {
	uiFONT = rl.LoadFontFromMemory(
		".ttf",
		raw_data(POPPINS_LOAD),
		c.int(len(POPPINS_LOAD)),
		FONT_BAKE_SIZE,
		nil,
		0,
	)
	rl.SetTextureFilter(uiFONT.texture, .BILINEAR)
}
