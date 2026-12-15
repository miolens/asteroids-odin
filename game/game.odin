package game

import SDL "vendor:sdl3"
import "../vector"

Vec2 :: vector.Vec2

WINDOW_NAME     :: "Asteroids"
WINDOW_WIDTH    :: 1000 
WINDOW_HEIGHT   :: 1000  
WINDOW_FLAGS    :: SDL.WindowFlags{}

INIT_FLAGS :: SDL.INIT_VIDEO

Game :: struct {
    window: ^SDL.Window,
    width, height: f32,
    gpu: ^SDL.GPUDevice,
    fb_texture: ^SDL.GPUTexture,
    xfer_buffer: ^SDL.GPUTransferBuffer,
    pixels: []u32,
    objects: [dynamic]Object
}


init :: proc() -> (Game, cstring) {
    if !SDL.Init(INIT_FLAGS) {
        return Game{}, SDL.GetError()
    } 

    game: Game

    game.gpu = SDL.CreateGPUDevice({.SPIRV, .DXIL, .MSL}, false, nil)

    if game.gpu == nil {
        return Game{}, SDL.GetError()
    }

    game.window = SDL.CreateWindow(WINDOW_NAME, WINDOW_WIDTH, WINDOW_HEIGHT, WINDOW_FLAGS)

    if game.window == nil {
        return Game{}, SDL.GetError()
    }

    game.width = WINDOW_WIDTH
    game.height = WINDOW_HEIGHT

    if !SDL.ClaimWindowForGPUDevice(game.gpu, game.window) {
        return Game{}, SDL.GetError()
    }

    fb_info := SDL.GPUTextureCreateInfo{
        type = .D2,
        format = .R8G8B8A8_UNORM,
        usage = {.SAMPLER},
        width = WINDOW_WIDTH,
        height = WINDOW_HEIGHT,
        layer_count_or_depth = 1,
        num_levels = 1
    }

    game.fb_texture = SDL.CreateGPUTexture(game.gpu, fb_info)

    if game.fb_texture == nil {
        return Game{}, SDL.GetError()
    }

    game.xfer_buffer = SDL.CreateGPUTransferBuffer(game.gpu, SDL.GPUTransferBufferCreateInfo{
        usage = .UPLOAD,
        size = u32(WINDOW_WIDTH * WINDOW_HEIGHT * size_of(u32))
    })

    if game.xfer_buffer == nil {
        return Game{}, SDL.GetError()
    }
    
    game.pixels = make([]u32, WINDOW_WIDTH * WINDOW_HEIGHT)

    if game.pixels == nil {
        return Game{}, "make failed\n"
    }

    return game, nil
}

draw :: proc(game: ^Game) {
    for &object in game.objects {

    }
}

destroy :: proc (game: ^Game) {
    pixels := game.pixels
    gpu := game.gpu
    window := game.window
    xfer_buffer := game.xfer_buffer
    fb_texture := game.fb_texture

    if pixels != nil do delete(pixels)
    if xfer_buffer != nil do SDL.ReleaseGPUTransferBuffer(gpu, xfer_buffer)
    if fb_texture != nil do SDL.ReleaseGPUTexture(gpu, fb_texture)
    if window != nil && gpu != nil do SDL.ReleaseWindowFromGPUDevice(gpu, window)
    if window != nil do SDL.DestroyWindow(window) 
    if gpu != nil do SDL.DestroyGPUDevice(gpu)

    SDL.Quit()
}
