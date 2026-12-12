package src

import "core:fmt"
import "core:os"
import "core:time"
import rl "vendor:raylib"

APP_TITLE :: "Tabuleiro de Cartas"
ERROR_LOG_FILENAME :: "Tabuleiro-Cartas-Error.txt"

windowStart :: proc(aS: ^AppState) {
	rl.InitWindow(720, 720, APP_TITLE + " (Demo)")
	rl.SetTargetFPS(60)
	rl.EnableEventWaiting()
	rl.SetExitKey(.KEY_NULL)
	rl.SetWindowState({.WINDOW_RESIZABLE})

	loadUIFont()
	err := loadCardBacks()
	if err != nil {
		aS.shouldQuit = true
		aS.error = errorCreate(err)
	}
}

windowClose :: proc(aS: ^AppState) {
	for &board in aS.boards {
		boardDelete(&board)
	}
	delete(aS.boards)
	unloadCardBacks()
	rl.UnloadFont(uiFONT)
	if aS.error.error != nil {
		path, now := handleErrors(aS.error)
		text := fmt.ctprintf(
			"%v\n%s - Error: %v\nAt:%v\n%s\nSave this message!",
			now,
			APP_TITLE,
			aS.error.error,
			aS.error.loc,
			path,
		)
		textSize := textMeasure(text, 40, rl.GetFontDefault(), 5)
		targetWidth := i32((textSize.x + 50))
		targetHeight := i32((textSize.y + 30))
		rl.RestoreWindow()
		if rl.GetScreenWidth() != targetWidth || rl.GetScreenHeight() != targetHeight {
			rl.SetWindowSize(
				clamp(targetWidth, 0, rl.GetMonitorWidth(rl.GetCurrentMonitor())),
				clamp(targetHeight, 0, rl.GetMonitorHeight(rl.GetCurrentMonitor())),
			)
		}
		for {
			drawErrorMessage(text)
			if rl.IsKeyPressed(.ENTER) || rl.IsKeyPressed(.ESCAPE) || rl.WindowShouldClose() {
				break
			}
		}
	}
	free_all(context.temp_allocator)
	rl.CloseWindow()
}

handleErrors :: proc(error: Error) -> (cstring, time.Time) {
	finalPath: cstring
	now := time.now()
	path := rl.GetApplicationDirectory()
	if ok := writeLogFile(path, now, error); ok {
		finalPath = fmt.ctprintf("Path: %s%s", path, ERROR_LOG_FILENAME)
	} else {
		fallbackPath, found := os.user_log_dir(context.temp_allocator)
		if found == nil {
			if ok2 := writeLogFile(fmt.ctprintf("%s/", fallbackPath), now, error); ok2 {
				finalPath = fmt.ctprintf("Path: %s/%s", fallbackPath, ERROR_LOG_FILENAME)
			} else {
				finalPath = fmt.ctprintf("Error: all writes fail. Save this message!")
			}
		} else {
			finalPath = fmt.ctprintf(
				"Error: '%v', fallback path not found. Save this message!",
				found,
			)
		}
	}
	return finalPath, now
}

drawErrorMessage :: proc(text: cstring) {
	rl.BeginDrawing()
	rl.ClearBackground(BOARD_CREAM)
	rl.DrawTextEx(rl.GetFontDefault(), text, {15, 15}, 40, 5, rl.BLACK)
	rl.EndDrawing()
}

writeLogFile :: proc(path: cstring, now: time.Time, error: Error) -> bool {
	return rl.SaveFileText(
		fmt.ctprintf("%s%s", path, ERROR_LOG_FILENAME),
		cast([^]u8)fmt.ctprintfln(
			"%v\n%s - Error: %v\nAt:%v",
			now,
			APP_TITLE,
			error.error,
			error.loc,
		),
	)
}
