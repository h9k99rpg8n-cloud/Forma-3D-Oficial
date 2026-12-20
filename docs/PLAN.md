# Port Blender a iPhone — Plan v0.1 (2026-12-19)

Decisiones de Yahir: Blender 5.2 LTS congelada; Godot 4.7 proyecto separado;
Coco chambea/porte todo, Yahir prueba y critica; repo libre/código abierto.

## Primera versión (lo más sencillito)
- Escena básica de Blender real (cubo por defecto) a pantalla completa.
- Rejilla de 10 unidades.
- Cámara: arrastrar para girar, pellizcar para acercar/alejar.
- Nada más: sin herramientas todavía. Meta: probar que el cerebro de
  Blender 5.2 arranca y corre fluido en el iPhone 11.

## Qué archivos agarramos (no se copia Blender archivo por archivo)
El cerebro entra como módulo `bpy` compilado para iOS arm64, que ya
contiene el código de Blender 5.2 (blenkernel, makesdna, makesrna,
depsgraph, bmesh, editors/operadores, python). Fuente probada:
- `yu314-coder/python-ios-lib` → carpeta `blender_ios/` (parches iOS:
  bpy_ios_source.patch, bpy_ios_metal_gpu.patch, bpy_ios_sculpt.patch,
  bpy_ios_cycles_m1_states.patch + scripts build_*/configure_blender.sh/
  install_bpy.sh) y el Python xcframework (~124 MB, se coloca en Vendor/).
- `yu314-coder/blender-local` (cáscara MIT) → subconjunto:
  - `Sources/BlenderLocalBridge/BpyBridge.swift`, `BpyRuntime.swift`,
    `Python/EmbeddedBpyRuntime.swift` (puente interfaz ↔ cerebro).
  - `Sources/BlenderLocalUI/Viewport/MetalViewportView.swift`,
    `ViewportRenderer.swift`, `ViewportCamera.swift`, `Shaders.metal`
    (vista 3D Metal + cámara).
  - `project.yml`, `scripts/vendor-python.sh`, `Config/` (build).
  El resto de sus 249 archivos (editores, nodos, video…) NO entra en v0.1.

## Qué archivos creamos nosotros
- `App.swift` — entrada de la app.
- `ProjectManagerView.swift` — gestor/cartita splash (primera pantalla).
- `SceneView.swift` — escena a pantalla completa, un solo editor.
- `Grid.swift` / rejilla de 10 unidades en el shader Metal.
- `CameraGestures.swift` — girar con un dedo, pellizcar zoom.
- `HierarchyPanel.swift` (izquierda, explorador debajo) y
  `PropertiesPanel.swift` (derecha) — cajones desplazables, v0.2+.
- README + LICENSE GPL + créditos (Blender Foundation, yu314-coder).

## Orden de chamba
1. Nombre del proyecto/repo (decide Yahir).
2. Repo abierto con base mínima + build en Mac de la nube → IPA.
3. Yahir instala en iPhone 11, prueba fluidez, critica.
4. v0.2: gestor de proyectos + Agregar malla + Editar/Extruir visible.
