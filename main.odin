package main

import "core:mem"
import "core:log"
import "core:os"
import SDL "vendor:sdl3"

import "game"
import "render"

Game :: game.Game

main :: proc() {
    context.logger = log.create_console_logger()

    game_s: Game

    switch result in game.init() {
        case Game:
            game_s = result
        case cstring:
            log.info(result)
            os.exit(1)
    }

    defer {
        game.destroy(&game_s)
        SDL.DestroyWindow(game_s.window)
        SDL.Quit()
    }

    e: SDL.Event

    main_l: for {
        for SDL.PollEvent(&e) {
            #partial switch e.type {
            case .QUIT:
                break main_l
            }
        }
        render.frame(&game_s)
    }
}
