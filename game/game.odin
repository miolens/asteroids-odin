package game

import SDL "vendor:sdl3"

window_name     :: "Asteroids"
window_width    :: 1000 
window_height   :: 1000  
window_flags    :: SDL.WindowFlags{}

init_flags :: SDL.INIT_VIDEO

Game :: struct {
    window: ^SDL.Window,
    gpudevice: ^SDL.GPUDevice,
    pixels: []u32
}

Result :: union {
    Game,
    cstring
}

init :: proc() -> Result {
    if !SDL.Init(init_flags) {
        return SDL.GetError()
    } 

    game: Game

    game.gpudevice = SDL.CreateGPUDevice({.SPIRV, .DXIL, .MSL}, false, nil)

    if game.gpudevice == nil {
        return SDL.GetError()
    }

    game.window = SDL.CreateWindow(window_name, window_width, window_height, window_flags)

    if game.window == nil {
        return SDL.GetError()
    }

    if !SDL.ClaimWindowForGPUDevice(game.gpudevice, game.window) {
        return SDL.GetError()
    }

    text_info := SDL.GPUTextureCreateInfo{
        type = .D2,
        format = .R8G8B8A8_UNORM,
        usage = {.SAMPLER},
        width = window_width,
        height = window_height,
        layer_count_or_depth = 1,
        num_levels = 1
    }
    
    game.pixels = make([]u32, window_width * window_height)

    if game.pixels == nil {
        return "make failed\n"
    }

    return game
}

destroy :: proc (game: ^Game) {
    delete(game.pixels)
}
