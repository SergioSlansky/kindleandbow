import AppKit
import Metal
import CoreGraphics

enum PaperSurface {
    static let image: NSImage? = {
        do {
            guard let url = Bundle.main.url(forResource:"PaperTexture",withExtension:"metal") else {return nil}
            return try render(source:String(contentsOf:url,encoding:.utf8))
        } catch {
            NSLog("Paper shader unavailable: %@", String(describing:error))
            return nil
        }
    }()
    static func render(source:String, size:Int = 2048) throws -> NSImage {
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else {
            throw NSError(domain:"PaperSurface",code:1)
        }
        let library = try device.makeLibrary(source:source,options:nil)
        guard let fn = library.makeFunction(name:"stationery") else {throw NSError(domain:"PaperSurface",code:2)}
        let pipeline = try device.makeComputePipelineState(function:fn)
        let desc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat:.rgba8Unorm,width:size,height:size,mipmapped:false)
        desc.usage = [.shaderWrite]
        desc.storageMode = .shared
        guard let tex = device.makeTexture(descriptor:desc), let buffer = queue.makeCommandBuffer(), let encoder = buffer.makeComputeCommandEncoder() else {throw NSError(domain:"PaperSurface",code:3)}
        encoder.setComputePipelineState(pipeline)
        encoder.setTexture(tex,index:0)
        encoder.dispatchThreads(MTLSize(width:size,height:size,depth:1),threadsPerThreadgroup:MTLSize(width:16,height:16,depth:1))
        encoder.endEncoding()
        buffer.commit()
        buffer.waitUntilCompleted()
        if let error = buffer.error {throw error}
        var bytes = Data(count:size*size*4)
        bytes.withUnsafeMutableBytes{tex.getBytes($0.baseAddress!,bytesPerRow:size*4,from:MTLRegionMake2D(0,0,size,size),mipmapLevel:0)}
        guard let provider = CGDataProvider(data:bytes as CFData),
              let cg = CGImage(width:size,height:size,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:size*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGBitmapInfo(rawValue:CGImageAlphaInfo.noneSkipLast.rawValue),provider:provider,decode:nil,shouldInterpolate:true,intent:.defaultIntent)
        else {throw NSError(domain:"PaperSurface",code:4)}
        return NSImage(cgImage:cg,size:NSSize(width:CGFloat(size)/2,height:CGFloat(size)/2))
    }
}
