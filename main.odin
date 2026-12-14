#+feature dynamic-literals
package main

import "core:mem"
import "core:log"
import "core:os"
import "core:slice"
import "core:math/rand"
import SDL "vendor:sdl3"

import "game"
import "player"
import "render"
import "pixel"
import "vector"

Game    :: game.Game
Player  :: player.Player
Vec2    :: vector.Vec2

main :: proc() {
    context.logger = log.create_console_logger()

    game_s, err := game.init() 
    defer game.destroy(&game_s)

    if err != nil {
        log.error(err)
        os.exit(1)
    }

    plr := Player{
        vertices = {
            vector.to_absolute(&game_s, {25, 0}),
            vector.to_absolute(&game_s, {-25, 0}),
            vector.to_absolute(&game_s, {0, 50})
        },
        angle = 0
    }

    e: SDL.Event

    main_l: for {
        slice.fill(game_s.pixels, pixel.BLACK)
        player.draw(&plr, &game_s)
        player.read(&plr)
        render.frame(&game_s)

        for SDL.PollEvent(&e) {
            #partial switch e.type {
            case .QUIT:
                break main_l
            }
        }
    }
}
