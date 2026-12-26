package game

import rl "vendor:raylib"
import "core:log"
import "core:fmt"
import "core:c"

run: bool
texture: rl.Texture
texture2: rl.Texture
texture2_rot: f32
gamestate: GlobalGameState



init :: proc() {

	gamestate = GlobalGameState{
		window_size = {1200, 600},
		target_fps = 120,
	}

	run = true
	rl.SetConfigFlags({.WINDOW_RESIZABLE, .VSYNC_HINT})
	rl.InitWindow(gamestate.window_size.x, gamestate.window_size.y, "FruitCatch")

	gamestate.atlas = make(map[string]Atlas);

	gamestate.atlas["W0"] = InitAtlas("assets/ts_fruitcatch.png")
	AddAnimation(&gamestate.atlas["W0"], Animation{{0, 32}, {16, 16}, 1, 1, false}, "fruit0_fall");
	AddAnimation(&gamestate.atlas["W0"], Animation{{16, 32}, {16, 16}, 7, 0.5/7, false}, "fruit0_splash");

	AddAnimation(&gamestate.atlas["W0"], Animation{{0, 0}, {32, 32}, 4, 0.4, true}, "player_run");
	AddAnimation(&gamestate.atlas["W0"], Animation{{0, 0}, {32, 32}, 1, 1, false}, "player_idle0");

}

update :: proc() {
	gamestate.dt = rl.GetFrameTime()


	#partial switch gamestate.state {
	case .MainMenu:
		MainMenuUpdate(&gamestate)
	case .Running:
		GameUpdate(&gamestate)
	}

	rl.BeginDrawing()
	rl.ClearBackground({0, 120, 153, 255})

	#partial switch gamestate.state {
	case .MainMenu:
		MainMenuDraw(&gamestate)
	case .Running:
		GameDraw(&gamestate)
	case .GameOver:
		GameOverMenuDraw(&gamestate)
	}

	rl.EndDrawing()


	// Anything allocated using temp allocator is invalid after this.
	free_all(context.temp_allocator)
}

// In a web build, this is called when browser changes size. Remove the
// `rl.SetWindowSize` call if you don't want a resizable game.
parent_window_size_changed :: proc(w, h: int) {
	// rl.SetWindowSize(c.int(w), c.int(h))
}

shutdown :: proc() {
	for i in gamestate.atlas {
		DestroyAtlas(&gamestate.atlas[i]);
	}
	rl.CloseWindow()
}

should_run :: proc() -> bool {
	when ODIN_OS != .JS {
		// Never run this proc in browser. It contains a 16 ms sleep on web!
		if rl.WindowShouldClose() {
			run = false
		}
	}

	return run
}
