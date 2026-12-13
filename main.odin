#+feature dynamic-literals
package main

import "core:mem"
import "core:log"
import "core:os"
import "core:slice"
import SDL "vendor:sdl3"

import "game"
import "render"
import "pixel"
import "object"

Game    :: game.Game
Object  :: object.Object

main :: proc() {
    context.logger = log.create_console_logger()

    game_s, err := game.init() 
    defer game.destroy(&game_s)

    if err != nil {
        log.error(err)
        os.exit(1)
    }


    e: SDL.Event

    clear_clr := pixel.pack_rgba(255, 255, 255, 255)

    my_obj := Object{
        angle = 0.0,
        vertices = {
            {100.0, 100.0},
            {200.0, 100.0},
            {200.0, 200.0},
            {100.0, 200.0}
        },
        faces = {
            {0, 1, 2, 3, 0}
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
        slice.fill(game_s.pixels, clear_clr)

        // #unroll for i in 0..<255 {
        //     for j in 0..<255 {
        //         pixel.write(&game_s, u32(i), u32(j), pixel.pack_rgba(u8(i * 255), u8(j * 255), 0, 255))
        //     }
        // }

        object.draw(&my_obj, &game_s)
        render.frame(&game_s)
    }
}
