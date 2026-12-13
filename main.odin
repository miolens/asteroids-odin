#+feature dynamic-literals
package main

import "core:mem"
import "core:log"
import "core:os"
import "core:slice"
import "core:math/rand"
import SDL "vendor:sdl3"

import "game"
import "render"
import "pixel"
import "object"
import "vector"


Game    :: game.Game
Object  :: object.Object
Vec2    :: vector.Vec2

main :: proc() {
    context.logger = log.create_console_logger()

    game_s, err := game.init() 
    defer game.destroy(&game_s)

    if err != nil {
        log.error(err)
        os.exit(1)
    }


    e: SDL.Event

    CLEAR_CLR := pixel.pack_rgba(255, 255, 255, 255)

    points: [3]Vec2 = {
        {
            500,
            777
        },
        {
            67,
            345
        },
        {
            1000,
            289
        }
    }

    main_l: for {
        for SDL.PollEvent(&e) {
            #partial switch e.type {
            case .QUIT:
                break main_l
            }
        }

        // Clear background
        slice.fill(game_s.pixels, CLEAR_CLR)

        pixel.line(&game_s, points.x, points.y, pixel.pack_rgba(0, 0, 0, 255))
        pixel.line(&game_s, points.y, points.z, pixel.pack_rgba(0, 0, 0, 255))
        pixel.line(&game_s, points.z, points.x, pixel.pack_rgba(0, 0, 0, 255))

        d: [4]f32 = {0.1, 0.2, 0.4, 1}
        m: [4]f32 = {0.5, 2, 4, 8}

        for &x in points {
            x.x += rand.choice(d[:]) * rand.choice(m[:])
            x.y += rand.choice(d[:]) * rand.choice(m[:])

        }

        pixel.rasterize(&game_s, points.x, points.y, points.z, pixel.pack_rgba(0, 0, 0, 255))

        render.frame(&game_s)
    }
}
