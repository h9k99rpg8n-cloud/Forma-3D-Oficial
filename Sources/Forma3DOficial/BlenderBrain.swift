import Combine
import Foundation
import simd

/// Cerebro Blender (bpy) dentro de la app. Paso v0.2 y nada más:
/// Blender genera su cubo, sacamos su geometría real (vértices/caras) y
/// nuestro viewport Metal la dibuja. Cámara y rejilla son nuestras.
final class BlenderBrain: ObservableObject {
    @Published var status = "Cerebro Blender: arrancando…"
    @Published var cubeVertices: [MeshVertex] = []
    private var started = false

    func start() {
        guard !started else { return }
        started = true
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = Self.boot()
            DispatchQueue.main.async {
                self?.status = result.status
                self?.cubeVertices = result.vertices
            }
        }
    }

    private static func boot() -> (status: String, vertices: [MeshVertex]) {
        guard let home = Bundle.main.resourceURL?.appendingPathComponent("python") else {
            return ("Cerebro Blender: sin carpeta python en el bundle", [])
        }
        let stdlib = home.appendingPathComponent("lib/python3.14")
        let dynload = stdlib.appendingPathComponent("lib-dynload")
        let sitePkgs = stdlib.appendingPathComponent("site-packages")
        guard FileManager.default.fileExists(atPath: stdlib.path) else {
            return ("Cerebro Blender: Python no stageado (\(stdlib.path))", [])
        }
        if let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first {
            setenv("XDG_CACHE_HOME", caches.path, 1)
        }
        let usd = sitePkgs.appendingPathComponent("bpy/usd_resources")
        if FileManager.default.fileExists(atPath: usd.path) {
            let plugins = [usd.appendingPathComponent("lib_usd").path,
                           usd.appendingPathComponent("plugin_usd").path].joined(separator: ":")
            setenv("PXR_PLUGINPATH_NAME", plugins, 0)
        }
        let searchPath = [stdlib.path, dynload.path, sitePkgs.path].joined(separator: ":")
        let executable = Bundle.main.executableURL?.path ?? ""
        let rc = home.path.withCString { h in
            searchPath.withCString { p in
                executable.withCString { e in forma_python_start(h, p, e) }
            }
        }
        guard rc == 0 else { return ("Cerebro Blender: Python no arrancó (rc \(rc))", []) }

        // Blender genera el cubo; nosotros solo importamos su geometría.
        let script = """
        import bpy
        print("VERSION|" + bpy.app.version_string)
        print("OBJECTS|" + ",".join(o.name for o in bpy.data.objects))
        cube = bpy.data.objects.get("Cube")
        if cube is None:
            bpy.ops.mesh.primitive_cube_add(size=2.0, location=(0, 0, 0))
            cube = bpy.context.active_object
        mesh = cube.data
        mesh.calc_loop_triangles()
        mw = cube.matrix_world
        for tri in mesh.loop_triangles:
            pts = []
            for vi in tri.vertices:
                v = mw @ mesh.vertices[vi].co
                pts.append("%.6f %.6f %.6f" % (v.x, v.y, v.z))
            n = tri.normal
            print("TRI|" + " ".join(pts) + "|%.6f %.6f %.6f" % (n.x, n.y, n.z))
        """
        var ok: Int32 = 0
        guard let raw = script.withCString({ forma_python_run($0, &ok) }) else {
            return ("Cerebro Blender: sin respuesta de bpy", [])
        }
        let output = String(cString: raw)
        free(raw)
        var version = "?"
        var objects = "?"
        var vertices: [MeshVertex] = []
        let color = SIMD4<Float>(0.72, 0.72, 0.74, 1)
        for line in output.split(separator: "\n") {
            if line.hasPrefix("VERSION|") {
                version = String(line.dropFirst("VERSION|".count))
            } else if line.hasPrefix("OBJECTS|") {
                objects = String(line.dropFirst("OBJECTS|".count))
            } else if line.hasPrefix("TRI|") {
                let parts = line.split(separator: "|")
                guard parts.count == 3 else { continue }
                let coords = parts[1].split(separator: " ").compactMap { Float($0) }
                let normal = parts[2].split(separator: " ").compactMap { Float($0) }
                guard coords.count == 9, normal.count == 3 else { continue }
                let n = SIMD3<Float>(normal[0], normal[1], normal[2])
                for i in 0..<3 {
                    vertices.append(MeshVertex(
                        position: SIMD3<Float>(coords[i * 3], coords[i * 3 + 1], coords[i * 3 + 2]),
                        normal: n, color: color))
                }
            }
        }
        if ok == 0 || vertices.isEmpty {
            let tail = output.suffix(300)
            return ("Cerebro Blender: bpy falló — \(tail)", [])
        }
        return ("Blender \(version) adentro · objetos: \(objects) · cubo de bpy (\(vertices.count / 3) caras)", vertices)
    }
}
