import MetalKit
import SwiftUI
import simd

/// Vista 3D en Metal: rejilla de 10x10 unidades, ejes X (rojo) e Y (verde)
/// y la malla del motor Forma al centro (v0.2: el cubo propio).
struct MetalViewport: UIViewRepresentable {
    @ObservedObject var camera: Camera
    let mesh: FormaMesh

    func makeCoordinator() -> Renderer {
        Renderer(camera: camera, mesh: mesh)
    }

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView()
        view.device = context.coordinator.device
        view.delegate = context.coordinator
        view.colorPixelFormat = .bgra8Unorm
        view.depthStencilPixelFormat = .depth32Float
        view.clearColor = MTLClearColor(red: 0.16, green: 0.16, blue: 0.17, alpha: 1)
        view.isPaused = false
        view.enableSetNeedsDisplay = false
        view.preferredFramesPerSecond = 60
        return view
    }

    func updateUIView(_ view: MTKView, context: Context) {
        context.coordinator.camera = camera
    }
}

final class Renderer: NSObject, MTKViewDelegate {
    var camera: Camera
    let device: MTLDevice?

    private let commandQueue: MTLCommandQueue?
    private let linePipeline: MTLRenderPipelineState?
    private let meshPipeline: MTLRenderPipelineState?
    private let depthState: MTLDepthStencilState?
    private let gridBuffer: MTLBuffer?
    private let gridVertexCount: Int
    private var cubeBuffer: MTLBuffer?
    private var cubeVertexCount: Int

    init(camera: Camera, mesh: FormaMesh) {
        self.camera = camera
        let device = MTLCreateSystemDefaultDevice()
        self.device = device
        self.commandQueue = device?.makeCommandQueue()

        let library = device?.makeDefaultLibrary()

        let lineDescriptor = MTLVertexDescriptor()
        lineDescriptor.attributes[0].format = .float3
        lineDescriptor.attributes[0].offset = 0
        lineDescriptor.attributes[0].bufferIndex = 0
        lineDescriptor.attributes[1].format = .float4
        lineDescriptor.attributes[1].offset = MemoryLayout<SIMD3<Float>>.stride
        lineDescriptor.attributes[1].bufferIndex = 0
        lineDescriptor.layouts[0].stride = MemoryLayout<LineVertex>.stride

        let lineState = MTLRenderPipelineDescriptor()
        lineState.vertexFunction = library?.makeFunction(name: "lineVertex")
        lineState.fragmentFunction = library?.makeFunction(name: "lineFragment")
        lineState.vertexDescriptor = lineDescriptor
        lineState.colorAttachments[0].pixelFormat = .bgra8Unorm
        lineState.depthAttachmentPixelFormat = .depth32Float
        self.linePipeline = Renderer.makePipeline(device: device, descriptor: lineState)

        let meshDescriptor = MTLVertexDescriptor()
        meshDescriptor.attributes[0].format = .float3
        meshDescriptor.attributes[0].offset = 0
        meshDescriptor.attributes[0].bufferIndex = 0
        meshDescriptor.attributes[1].format = .float3
        meshDescriptor.attributes[1].offset = MemoryLayout<SIMD3<Float>>.stride
        meshDescriptor.attributes[1].bufferIndex = 0
        meshDescriptor.attributes[2].format = .float4
        meshDescriptor.attributes[2].offset = MemoryLayout<SIMD3<Float>>.stride * 2
        meshDescriptor.attributes[2].bufferIndex = 0
        meshDescriptor.layouts[0].stride = MemoryLayout<MeshVertex>.stride

        let meshState = MTLRenderPipelineDescriptor()
        meshState.vertexFunction = library?.makeFunction(name: "meshVertex")
        meshState.fragmentFunction = library?.makeFunction(name: "meshFragment")
        meshState.vertexDescriptor = meshDescriptor
        meshState.colorAttachments[0].pixelFormat = .bgra8Unorm
        meshState.depthAttachmentPixelFormat = .depth32Float
        self.meshPipeline = Renderer.makePipeline(device: device, descriptor: meshState)

        let depthDescriptor = MTLDepthStencilDescriptor()
        depthDescriptor.depthCompareFunction = .less
        depthDescriptor.isDepthWriteEnabled = true
        self.depthState = device?.makeDepthStencilState(descriptor: depthDescriptor)

        let grid = Renderer.makeGridVertices()
        self.gridVertexCount = grid.count
        self.gridBuffer = device?.makeBuffer(
            bytes: grid,
            length: MemoryLayout<LineVertex>.stride * grid.count,
            options: .storageModeShared
        )

        let cube = mesh.triangulated(color: SIMD4<Float>(0.72, 0.72, 0.74, 1))
        self.cubeVertexCount = cube.count
        self.cubeBuffer = device?.makeBuffer(
            bytes: cube,
            length: MemoryLayout<MeshVertex>.stride * cube.count,
            options: .storageModeShared
        )

        super.init()
    }

    private static func makePipeline(device: MTLDevice?,
                                     descriptor: MTLRenderPipelineDescriptor) -> MTLRenderPipelineState? {
        guard let device else { return nil }
        do {
            return try device.makeRenderPipelineState(descriptor: descriptor)
        } catch {
            return nil
        }
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let passDescriptor = view.currentRenderPassDescriptor,
              let commandBuffer = commandQueue?.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: passDescriptor)
        else { return }

        let size = view.drawableSize
        let aspect = size.height > 0 ? Float(size.width / size.height) : 1
        let projection = perspectiveMatrix(fovY: 0.9, aspect: aspect, near: 0.1, far: 200)
        var uniforms = Uniforms(mvp: projection * camera.viewMatrix)

        encoder.setDepthStencilState(depthState)

        if let linePipeline, let gridBuffer {
            encoder.setRenderPipelineState(linePipeline)
            encoder.setVertexBuffer(gridBuffer, offset: 0, index: 0)
            encoder.setVertexBytes(&uniforms, length: MemoryLayout<Uniforms>.stride, index: 1)
            encoder.drawPrimitives(type: .line, vertexStart: 0, vertexCount: gridVertexCount)
        }

        if let meshPipeline, let cubeBuffer {
            encoder.setRenderPipelineState(meshPipeline)
            encoder.setVertexBuffer(cubeBuffer, offset: 0, index: 0)
            encoder.setVertexBytes(&uniforms, length: MemoryLayout<Uniforms>.stride, index: 1)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: cubeVertexCount)
        }

        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }

    // MARK: - Geometría

    /// Rejilla de 10x10 unidades (de -5 a 5) en el plano XY, ejes al centro.
    private static func makeGridVertices() -> [LineVertex] {
        var vertices: [LineVertex] = []
        let gridColor = SIMD4<Float>(0.35, 0.35, 0.37, 1)
        let axisXColor = SIMD4<Float>(0.85, 0.25, 0.25, 1)
        let axisYColor = SIMD4<Float>(0.35, 0.75, 0.35, 1)

        for i in -5...5 {
            let f = Float(i)
            // Línea paralela al eje Y (x constante); la central es el eje Y.
            let colorY = i == 0 ? axisYColor : gridColor
            vertices.append(LineVertex(position: SIMD3<Float>(f, -5, 0), color: colorY))
            vertices.append(LineVertex(position: SIMD3<Float>(f, 5, 0), color: colorY))
            // Línea paralela al eje X (y constante); la central es el eje X.
            let colorX = i == 0 ? axisXColor : gridColor
            vertices.append(LineVertex(position: SIMD3<Float>(-5, f, 0), color: colorX))
            vertices.append(LineVertex(position: SIMD3<Float>(5, f, 0), color: colorX))
        }
        return vertices
    }

}

private struct LineVertex {
    var position: SIMD3<Float>
    var color: SIMD4<Float>
}

struct MeshVertex {
    var position: SIMD3<Float>
    var normal: SIMD3<Float>
    var color: SIMD4<Float>
}

private struct Uniforms {
    var mvp: float4x4
}
