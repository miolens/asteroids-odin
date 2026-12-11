package main

import "core:mem"
import "core:log"
import "core:os"
import "core:slice"
import SDL "vendor:sdl3"

import "game"
import "render"
import "pixel"

Game :: game.Game

main :: proc() {
    context.logger = log.create_console_logger()

    game_s: Game
    defer game.destroy(&game_s)

    switch result in game.init() {
        case Game:
            game_s = result
        case cstring:
            log.info(result)
            os.exit(1)
    }

    l_tick := SDL.GetTicksNS()

    e: SDL.Event

    dx: u32 
    dy: u32 

    main_l: for {
        for SDL.PollEvent(&e) {
            #partial switch e.type {
            case .QUIT:
                break main_l
            }
        }

        slice.fill(game_s.pixels, pixel.pack_rgba(0, 0, 0, 0))

        for i in 0..<100 {
            for j in 0..<100 {
                pixel.write(&game_s, u32(i) + dx, u32(j) + dy, pixel.pack_rgba(u8(i * 255/100), u8(j * 255/100), 0, 255))
            }
        }

        pixel.line(&game_s, 100, 100, 200, 200, pixel.pack_rgba(255, 255, 255, 255))

        render.frame(&game_s)
        dx += 1
        dy += 1
    }
}
