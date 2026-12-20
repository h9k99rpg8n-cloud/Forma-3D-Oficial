# Forma 3D Oficial

La Forma oficial y única de Yahir: **nuestro propio motor 3D para
iPhone**, aprendiendo de Blender pieza por pieza. Código abierto,
licencia GPL.

El método (dictado por Yahir el 2026-12-20): para cada pieza vamos a
Blender, vemos cómo lo hace, y lo escribimos con código propio en
Forma 3D. Basado en Blender, pero nuestro. Así nace el motor, pasito
a pasito: gestor de proyectos primero, un solo editor a pantalla
completa, jerarquía a la izquierda con explorador debajo, propiedades
a la derecha, interfaz para dedos.

## Estado honesto

**v0.2: primera pieza del motor — la malla y el cubo.** Nuestra
estructura de malla guarda vértices, aristas y caras como datos
separados (como trabaja Blender, escrito a nuestra manera en
`Mesh.swift`). El generador de cubo sigue los datos del cubo por
defecto de Blender (manual de Blender, "Mesh Primitives"): tamaño 2
(de -1 a +1 en cada eje), origen al centro, 8 vértices, 12 aristas,
6 caras quad. El viewport Metal dibuja desde esa malla; la etiqueta
en pantalla muestra los conteos reales de los datos como evidencia.
Rejilla 10x10 y cámara de dedos (arrastrar gira, pellizcar zoom).

Historia: la v0.1/v0.1.1 fue la cáscara/escena probada en iPhone. El
2026-12-19 se intentó portear Blender (cerebro `bpy` adentro); tras
batallar con la compilación, Yahir cambió el rumbo el 2026-12-20:
motor nuestro aprendiendo de Blender, ya no port. Sin cerebro
gigante: la IPA vuelve a pesar kilobytes.

## Cómo se compila

Proyecto iOS 17 generado con [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```sh
xcodegen generate
open Forma3DOficial.xcodeproj
```

Bundle ID: `com.yahir.forma3doficial`.

## Licencia y créditos

GPL-2.0-or-later. Ver [`LICENSE`](LICENSE) y [`NOTICE.md`](NOTICE.md).

Proyecto independiente, sin afiliación ni respaldo de la Blender
Foundation. Blender es marca registrada de la Blender Foundation.
