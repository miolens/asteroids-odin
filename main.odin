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
Object  :: game.Object
Player  :: player.Player
Vec2    :: vector.Vec2

CLR_CLR :: 0x00FF_1100

main :: proc() {
    context.logger = log.create_console_logger()

    game_s, err := game.init() 
    defer game.destroy(&game_s)

    if err != nil {
        log.error(err)
        os.exit(1)
    }

    PLR_SIZE :: 15

    plr := Player{
        vertices = {
            vector.to_absolute(f32(game_s.width), f32(game_s.height), {PLR_SIZE, 0}),
            vector.to_absolute(f32(game_s.width), f32(game_s.height), {-PLR_SIZE, 0}),
            vector.to_absolute(f32(game_s.width), f32(game_s.height), {0, PLR_SIZE * 2})
        },
        angle = 0
    }
    
    obj := Object{
        vertices = {
            {200, 600},
            {100, 500},
            {50, 350}
        },
        velocity = Vec2{}
    }

    e: SDL.Event

    main_l: for {
        slice.fill(game_s.pixels, CLR_CLR)
        player.update(&plr, &game_s)
        render.frame(&game_s)

        for SDL.PollEvent(&e) {
            #partial switch e.type {
            case .QUIT:
                break main_l
            }
        }
    }
}
