# Forma 3D Oficial

La Forma oficial y única de Yahir: **Blender 5.2 LTS porteado a iPhone**,
con interfaz propia para dedos. Código abierto, licencia GPL.

La idea, estilo Xogot: el cerebro original de Blender intacto, y una
cáscara nueva en SwiftUI + Metal pensada para pantalla chica y pulgares:
gestor de proyectos primero, un solo editor a pantalla completa, jerarquía
a la izquierda con explorador debajo, propiedades a la derecha.

## Estado honesto

**v0.1 (esta versión): la cáscara y la escena.** Escena básica a pantalla
completa, rejilla de 10x10 unidades, ejes X (rojo) e Y (verde), cubo gris
al centro y cámara con dedos: arrastrar para girar, pellizcar para
acercar/alejar. Nada más, a propósito: es lo más sencillito.

**Todavía NO trae el cerebro de Blender adentro.** El siguiente paso es
integrar el módulo `bpy` de Blender 5.2 compilado para iOS arm64 desde
[`yu314-coder/python-ios-lib`](https://github.com/yu314-coder/python-ios-lib)
(carpeta `blender_ios/`) y el puente interfaz ↔ cerebro a partir de
[`yu314-coder/blender-local`](https://github.com/yu314-coder/blender-local),
rehaciendo gestor e interfaz según las reglas de arriba. El plan completo
está en [`docs/PLAN.md`](docs/PLAN.md).

## Cómo se compila

Proyecto iOS 17 generado con [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```sh
xcodegen generate
open Forma3DOficial.xcodeproj
```

Bundle ID: `com.yahir.forma3doficial`. Sin dependencias externas.

## Licencia y créditos

GPL-2.0-or-later, la misma licencia de Blender. Ver [`LICENSE`](LICENSE)
y [`NOTICE.md`](NOTICE.md).

Proyecto independiente, sin afiliación ni respaldo de la Blender
Foundation. Blender es marca registrada de la Blender Foundation.
