import Combine
import Foundation
import simd

/// Cámara orbital sencilla: gira alrededor del origen (como Blender).
/// Coordenadas estilo Blender: X derecha, Y fondo, Z arriba.
final class Camera: ObservableObject {
    @Published var azimuth: Float = -0.785   // giro horizontal (radianes)
    @Published var elevation: Float = 0.615  // altura de la vista (radianes)
    @Published var distance: Float = 14      // distancia al origen

    private let minDistance: Float = 3
    private let maxDistance: Float = 60
    private let maxElevation: Float = 1.45

    func orbit(deltaX: Float, deltaY: Float) {
        azimuth -= deltaX * 0.008
        elevation += deltaY * 0.008
        elevation = min(max(elevation, -maxElevation), maxElevation)
    }

    func zoom(scale: Float) {
        guard scale > 0 else { return }
        distance = min(max(distance / scale, minDistance), maxDistance)
    }

    /// Posición de la cámara en el mundo.
    var position: SIMD3<Float> {
        let x = distance * cos(elevation) * sin(azimuth)
        let y = -distance * cos(elevation) * cos(azimuth)
        let z = distance * sin(elevation)
        return SIMD3<Float>(x, y, z)
    }

    /// Matriz vista (mirando al origen, Z arriba).
    var viewMatrix: float4x4 {
        let eye = position
        let target = SIMD3<Float>(0, 0, 0)
        let up = SIMD3<Float>(0, 0, 1)
        let forward = simd_normalize(target - eye)
        let right = simd_normalize(simd_cross(forward, up))
        let trueUp = simd_cross(right, forward)
        return float4x4(columns: (
            SIMD4<Float>(right.x, trueUp.x, -forward.x, 0),
            SIMD4<Float>(right.y, trueUp.y, -forward.y, 0),
            SIMD4<Float>(right.z, trueUp.z, -forward.z, 0),
            SIMD4<Float>(-simd_dot(right, eye), -simd_dot(trueUp, eye), simd_dot(forward, eye), 1)
        ))
    }
}

/// Matriz de perspectiva estándar (Metal, profundidad 0...1).
func perspectiveMatrix(fovY: Float, aspect: Float, near: Float, far: Float) -> float4x4 {
    let yScale = 1 / tan(fovY * 0.5)
    let xScale = yScale / aspect
    let zRange = far - near
    let zScale = far / zRange
    return float4x4(columns: (
        SIMD4<Float>(xScale, 0, 0, 0),
        SIMD4<Float>(0, yScale, 0, 0),
        SIMD4<Float>(0, 0, -zScale, -1),
        SIMD4<Float>(0, 0, -near * zScale, 0)
    ))
}
