package main
import "core:fmt"
import "core:strings"
import "base:runtime"
import rl "vendor:raylib"

Cell :: struct {
    color: rl.Color,
    rec: rl.Rectangle,
}

Mode :: enum {
    Guessing,
    Success,
    Failure,
}

State :: struct {
    wordle: string,
    user_guess: strings.Builder,
    user_guesses: [dynamic]string,
    current_row: int,
    nguesses: int,
    cells : [dynamic]Cell,
    mode: Mode,
}

GameState: State

is_alpha_key :: proc(key: rl.KeyboardKey) -> bool {
    return (key >= rl.KeyboardKey.A && key <= rl.KeyboardKey.Z)
}

is_enter :: proc(key: rl.KeyboardKey) -> bool {
    return (key == rl.KeyboardKey.ENTER)
}

draw_character :: proc(c: u8, cell: Cell) {
    buf := [2]u8{c, 0}
    x := cast(i32)(cell.rec.x + cell.rec.width/2 - FONT_SIZE/2)
    y := cast(i32)(cell.rec.y + cell.rec.height/2 - FONT_SIZE/2)
    rl.DrawText(cast(cstring)&buf[0], x, y, FONT_SIZE, FONT_COLOR)
}

draw_guess :: proc(guess: string, cells: []Cell) {
    for i in 0..<len(guess) {
        draw_character(guess[i], cells[i])
    }
}

is_valid_word :: proc(guess: string) -> bool {
    ok := guess in VALID_WORDS_SET
    if !ok { return false }
    ok = guess in WORD_BANK_SET
    if !ok { return false }
    return true
}

check_guess :: proc() {
    idx := len(GameState.user_guesses) - 1;
    guess := strings.to_lower(GameState.user_guesses[idx])
    start := GameState.current_row*HORIZONTAL_GRIDS;
    end := start+HORIZONTAL_GRIDS
    cells := GameState.cells[start:end]
    if !is_valid_word(guess) {
        for &cell in cells {
            cell.color = rl.RED
        }
        return
    }
    if guess == GameState.wordle {
        for &cell in cells {
            cell.color = rl.GREEN
        }
        GameState.mode = Mode.Success
        return
    }
    for i in 0..<len(guess) {
        if guess[i] == GameState.wordle[i] {
            cells[i].color = rl.GREEN
        } else if strings.contains_rune(GameState.wordle, cast(rune)guess[i]) {
            cells[i].color = rl.ORANGE
        }
    }
    GameState.nguesses += 1
    if GameState.nguesses >= 6 {
        GameState.mode = Mode.Failure
    }
}

main :: proc() {
    GameState.current_row = 0
    GameState.nguesses = 0
    GameState.mode = Mode.Guessing
    GameState.wordle = "urmom"
    rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, "Wordle")
    defer rl.CloseWindow()
    rl.SetTargetFPS(FPS)
    for y :i32 = 0; y < WINDOW_HEIGHT; y += GRID_HEIGHT {
        for x :i32 = 0; x < WINDOW_WIDTH; x += GRID_WIDTH {
            cell_w := min(GRID_WIDTH, WINDOW_WIDTH - x)
            cell_h := min(GRID_HEIGHT, WINDOW_HEIGHT - y)
            rec := rl.Rectangle{
                cast(f32)x,
                cast(f32)y,
                cast(f32)cell_w,
                cast(f32)cell_h,
            }
            color := BACKGROUND_COLOR
            cell := Cell{color, rec}
            append(&GameState.cells, cell)
        }
    }

    for !rl.WindowShouldClose() {
        rl.BeginDrawing()
        rl.ClearBackground(BACKGROUND_COLOR)
        key := rl.GetKeyPressed();

        if GameState.mode == Mode.Guessing {

            if is_alpha_key(key) && 
                strings.builder_len(GameState.user_guess) < 5 {
                    strings.write_byte(&GameState.user_guess, cast(u8)key)
                } else if is_enter(key) {
                    append(&GameState.user_guesses, 
                        strings.clone(strings.to_string(GameState.user_guess))
                    )
                    strings.builder_reset(&GameState.user_guess)
                    check_guess();
                    GameState.current_row += 1
                }

        } else if GameState.mode == Mode.Success {
            //TODO: implement success screen
        } else if GameState.mode == Mode.Failure {
            //TODO: implement failure screen
        }

        for cell in GameState.cells {
            rl.DrawRectangleRec(cell.rec, cell.color)
            rl.DrawRectangleLinesEx(cell.rec, LINE_THICKNESS, LINE_COLOR)
        }

        for c, i in strings.to_string(GameState.user_guess) {
            idx := GameState.current_row*HORIZONTAL_GRIDS+i
            draw_character(cast(u8)c, GameState.cells[idx])
        }

        for ug, i in GameState.user_guesses {
            start := i*HORIZONTAL_GRIDS
            end := start+HORIZONTAL_GRIDS
            draw_guess(ug, GameState.cells[start:end])
        }

        rl.EndDrawing()
    }
}
