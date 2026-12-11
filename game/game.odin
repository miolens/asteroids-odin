package game

import SDL "vendor:sdl3"

window_name     :: "Asteroids"
window_width    :: 1000 
window_height   :: 1000  
window_flags    :: SDL.WindowFlags{}

init_flags :: SDL.INIT_VIDEO

Game :: struct {
    window: ^SDL.Window,
    width, height: u32,
    gpudevice: ^SDL.GPUDevice,
    fb_texture: ^SDL.GPUTexture,
    xfer_buffer: ^SDL.GPUTransferBuffer,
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

    game.width = window_width
    game.height = window_height

    if !SDL.ClaimWindowForGPUDevice(game.gpudevice, game.window) {
        return SDL.GetError()
    }

    fb_info := SDL.GPUTextureCreateInfo{
        type = .D2,
        format = .R8G8B8A8_UNORM,
        usage = {.SAMPLER},
        width = window_width,
        height = window_height,
        layer_count_or_depth = 1,
        num_levels = 1
    }

    game.fb_texture = SDL.CreateGPUTexture(game.gpudevice, fb_info)

    if game.fb_texture == nil {
        return SDL.GetError()
    }

    game.xfer_buffer = SDL.CreateGPUTransferBuffer(game.gpudevice, SDL.GPUTransferBufferCreateInfo{
        usage = .UPLOAD,
        size = u32(window_width * window_height * size_of(u32))
    })

    if game.xfer_buffer == nil {
        return SDL.GetError()
    }

    
    game.pixels = make([]u32, window_width * window_height)

    if game.pixels == nil {
        return "make failed\n"
    }

    return game
}

destroy :: proc (game: ^Game) {
    pixels := game.pixels
    gpudevice := game.gpudevice
    window := game.window
    xfer_buffer := game.xfer_buffer
    fb_texture := game.fb_texture

    if pixels != nil do delete(game.pixels)
    if xfer_buffer != nil do SDL.ReleaseGPUTransferBuffer(gpudevice, xfer_buffer)
    if fb_texture != nil do SDL.ReleaseGPUTexture(gpudevice, fb_texture)
    if window != nil && gpudevice != nil do SDL.ReleaseWindowFromGPUDevice(gpudevice, window)
    if window != nil do SDL.DestroyWindow(window) 
    if gpudevice != nil do SDL.DestroyGPUDevice(gpudevice)

    SDL.Quit()
}
