import SwiftUI

/// Escena a pantalla completa: un solo editor, como dictó Yahir.
/// Arrastrar = girar la cámara. Pellizcar = acercar/alejar.
struct SceneView: View {
    @StateObject private var camera = Camera()
    @StateObject private var brain = BlenderBrain()
    @State private var lastDrag: CGSize = .zero
    @State private var lastMagnification: CGFloat = 1

    var body: some View {
        MetalViewport(camera: camera, brain: brain)
            .ignoresSafeArea()
            .gesture(
                SimultaneousGesture(dragGesture, magnifyGesture)
            )
            .overlay(alignment: .topLeading) {
                Text("Forma 3D Oficial · v0.2\n" + brain.status)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.black.opacity(0.35), in: Capsule())
                    .padding(12)
            }
            .onAppear { brain.start() }
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let dx = Float(value.translation.width - lastDrag.width)
                let dy = Float(value.translation.height - lastDrag.height)
                lastDrag = value.translation
                camera.orbit(deltaX: dx, deltaY: dy)
            }
            .onEnded { _ in lastDrag = .zero }
    }

    private var magnifyGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let scale = Float(value.magnification / lastMagnification)
                lastMagnification = value.magnification
                camera.zoom(scale: scale)
            }
            .onEnded { _ in lastMagnification = 1 }
    }
}
