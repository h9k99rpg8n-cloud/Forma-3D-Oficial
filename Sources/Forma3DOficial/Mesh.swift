import simd

/// Motor Forma — malla propia, aprendiendo de cómo trabaja Blender.
///
/// En Blender una malla guarda por separado vértices (puntos), aristas
/// (líneas entre dos vértices) y caras (superficies cerradas por aristas).
/// Aquí hacemos lo mismo con código nuestro: tres listas de datos, sin
/// copiar código de Blender. Cada pieza nueva se estudia en Blender y
/// se escribe aquí a nuestra manera, pasito a pasito.
struct FormaMesh {
    /// Un vértice: un punto en el espacio (X derecha, Y fondo, Z arriba,
    /// como Blender).
    struct Vertex {
        var position: SIMD3<Float>
    }

    /// Una arista: une dos vértices por su número en la lista.
    struct Edge {
        var a: Int
        var b: Int
    }

    /// Una cara: lista de vértices en orden alrededor de la superficie.
    /// El cubo usa caras de 4 vértices (quads), como Blender.
    struct Face {
        var vertices: [Int]
    }

    var vertices: [Vertex] = []
    var edges: [Edge] = []
    var faces: [Face] = []

    /// Normal de una cara, calculada de sus propios vértices.
    func normal(of face: Face) -> SIMD3<Float> {
        guard face.vertices.count >= 3 else { return SIMD3<Float>(0, 0, 1) }
        let p0 = vertices[face.vertices[0]].position
        let p1 = vertices[face.vertices[1]].position
        let p2 = vertices[face.vertices[2]].position
        let n = simd_cross(p1 - p0, p2 - p0)
        let len = simd_length(n)
        return len > 0 ? n / len : SIMD3<Float>(0, 0, 1)
    }

    /// Triángulos para dibujar en Metal: cada cara se parte en abanico
    /// desde su primer vértice (una cara de 4 = 2 triángulos).
    func triangulated(color: SIMD4<Float>) -> [MeshVertex] {
        var out: [MeshVertex] = []
        for face in faces where face.vertices.count >= 3 {
            let n = normal(of: face)
            for i in 1..<(face.vertices.count - 1) {
                for index in [face.vertices[0], face.vertices[i], face.vertices[i + 1]] {
                    out.append(MeshVertex(position: vertices[index].position,
                                          normal: n, color: color))
                }
            }
        }
        return out
    }
}

/// Generadores de primitivas del motor Forma.
enum FormaPrimitives {
    /// Cubo como el que genera Blender por defecto (manual de Blender,
    /// "Mesh Primitives"): tamaño 2, o sea de -1 a +1 en cada eje,
    /// origen al centro, 8 vértices, 12 aristas y 6 caras quad.
    /// Los datos son hechos del cubo; el código que los arma es nuestro.
    static func cube(size: Float = 2) -> FormaMesh {
        let s = size / 2
        // 8 esquinas: abajo (z=-s) y arriba (z=+s).
        let corners: [SIMD3<Float>] = [
            SIMD3<Float>(-s, -s, -s), SIMD3<Float>(s, -s, -s),
            SIMD3<Float>(s, s, -s),   SIMD3<Float>(-s, s, -s),
            SIMD3<Float>(-s, -s, s),  SIMD3<Float>(s, -s, s),
            SIMD3<Float>(s, s, s),    SIMD3<Float>(-s, s, s)
        ]
        var mesh = FormaMesh()
        mesh.vertices = corners.map { FormaMesh.Vertex(position: $0) }
        // 12 aristas: 4 abajo, 4 arriba, 4 verticales.
        let edgePairs = [(0, 1), (1, 2), (2, 3), (3, 0),
                         (4, 5), (5, 6), (6, 7), (7, 4),
                         (0, 4), (1, 5), (2, 6), (3, 7)]
        mesh.edges = edgePairs.map { FormaMesh.Edge(a: $0.0, b: $0.1) }
        // 6 caras quad, vértices en orden antihorario visto desde fuera.
        let faceIndices = [
            [4, 5, 6, 7],  // arriba  (+Z)
            [3, 2, 1, 0],  // abajo   (-Z)
            [1, 2, 6, 5],  // derecha (+X)
            [3, 0, 4, 7],  // izquierda (-X)
            [2, 3, 7, 6],  // fondo   (+Y)
            [0, 1, 5, 4]   // frente  (-Y)
        ]
        mesh.faces = faceIndices.map { FormaMesh.Face(vertices: $0) }
        return mesh
    }
}
