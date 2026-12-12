package src

import "base:runtime"
import "core:image"

CurrentState :: enum {
	BoardSelection,
	MainLoop,
	SlotSelected,
	SlotTextureTrade,
	CardZoom,
	AppExitWarning,
}

BOARD_SCENE_STATES :: bit_set[CurrentState] {
	.MainLoop,
	.SlotSelected,
	.SlotTextureTrade,
	.CardZoom,
	.AppExitWarning,
}

AppState :: struct {
	state:             CurrentState,
	boards:            [dynamic]Board,
	boardsCursor:      i32,
	selectedBoard:     i32,
	shouldQuit:        bool,
	cardSelectionBuff: i32,
	error:             Error,
}

// new errors added here should immediately work with already built error handling
ErrorType :: union #shared_nil {
	image.Error,
}

Error :: struct {
	error: ErrorType,
	loc:   runtime.Source_Code_Location,
}

errorCreate :: proc(err: image.Error, loc := #caller_location) -> Error {
	return Error{error = err, loc = loc}
}

errorCreateDebug :: proc(loc := #caller_location) -> Error {
	return Error{error = image.JPEG_Error.Invalid_Quantization_Table_Precision, loc = loc}
}
