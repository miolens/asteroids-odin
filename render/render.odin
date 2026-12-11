package render

import "core:mem"
import "core:slice"
import SDL "vendor:sdl3"

import "../game"

Game :: game.Game

frame :: proc(game_s: ^Game) {

    // GPU Mapping
    mapped := SDL.MapGPUTransferBuffer(game_s.gpudevice, game_s.xfer_buffer, true)

    if mapped == nil do return
    
    mem.copy(mapped, raw_data(game_s.pixels), len(game_s.pixels) * size_of(u32))

    SDL.UnmapGPUTransferBuffer(game_s.gpudevice, game_s.xfer_buffer)

    cmd := SDL.AcquireGPUCommandBuffer(game_s.gpudevice)

    if cmd == nil do return 


    window      := game_s.window
    width       := game_s.width
    height      := game_s.height
    gpudevice   := game_s.gpudevice
    fb_texture  := game_s.fb_texture
    xfer_buffer := game_s.xfer_buffer
    
    // Swapchain TExtire
    swapc_text: ^SDL.GPUTexture
    sw_w, sw_h: u32

    if SDL.WaitAndAcquireGPUSwapchainTexture(cmd, window, &swapc_text, &sw_w, &sw_h) && swapc_text != nil {
        copy_pass := SDL.BeginGPUCopyPass(cmd)

        SDL.UploadToGPUTexture(
                copy_pass,
                SDL.GPUTextureTransferInfo{transfer_buffer = xfer_buffer},
                SDL.GPUTextureRegion{texture = fb_texture, w = width, h = height, d = 1},
                true
            )

        SDL.EndGPUCopyPass(copy_pass)

        // Blit GPU Texture

        SDL.BlitGPUTexture(cmd, SDL.GPUBlitInfo{
            source = SDL.GPUBlitRegion{
                texture = fb_texture,
                w = width,
                h = height
            },
            destination = SDL.GPUBlitRegion{
                texture = swapc_text,
                w = sw_h,
                h = sw_h
            },
            load_op = .DONT_CARE,
            filter = .NEAREST
        })
    }

    if !SDL.SubmitGPUCommandBuffer(cmd) {
        // TODO
    }
}
