# Forma 3D Oficial

La Forma oficial y única de Yahir: **Blender porteado a iPhone**,
con interfaz propia para dedos. Código abierto, licencia GPL.

La idea, estilo Xogot: el cerebro original de Blender intacto, y una
cáscara nueva en SwiftUI + Metal pensada para pantalla chica y pulgares:
gestor de proyectos primero, un solo editor a pantalla completa, jerarquía
a la izquierda con explorador debajo, propiedades a la derecha.

## Estado honesto

**v0.2: el cerebro Blender adentro, pasito a pasito.** La app arranca
CPython 3.14 embebido e importa el `bpy` real de Blender compilado para
iOS arm64 desde
[`yu314-coder/python-ios-lib`](https://github.com/yu314-coder/python-ios-lib).
Blender genera su cubo y nosotros importamos su geometría real
(vértices/caras desde `bpy`) a nuestro viewport Metal. La cámara y la
rejilla 10x10 son nuestras. La etiqueta en pantalla muestra la versión
que reporta `bpy.app.version_string` y los objetos de la escena, como
evidencia de que el cerebro corre.

Ojo con la versión: la base probada de python-ios-lib trae hoy el `bpy`
de **Blender 5.3** (`app_packages/site-packages/bpy/5.3`), no 5.2 LTS.
La etiqueta dirá la versión real que arranque.

v0.1.1 fue solo la cáscara/escena (rejilla, cubo local, cámara), probada
en iPhone. El puente y los scripts de staging se apoyan en
[`yu314-coder/blender-local`](https://github.com/yu314-coder/blender-local)
(MIT), rehaciendo gestor e interfaz según las reglas de Yahir. El plan
completo está en [`docs/PLAN.md`](docs/PLAN.md).

## Cómo se compila

Proyecto iOS 17 generado con [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```sh
git clone https://github.com/yu314-coder/python-ios-lib
./scripts/vendor-python.sh /ruta/python-ios-lib
FORMA_PYTHON_IOS_LIB=/ruta/python-ios-lib xcodegen generate
open Forma3DOficial.xcodeproj
```

`Vendor/` (Python.xcframework, ~124 MB) y el `bpy` stageado (~428 MB)
no se commitean: se descargan/stagean al compilar. La IPA resultante
pesa cientos de MB.

Bundle ID: `com.yahir.forma3doficial`.

## Licencia y créditos

GPL-2.0-or-later, la misma licencia de Blender. Ver [`LICENSE`](LICENSE)
y [`NOTICE.md`](NOTICE.md).

Proyecto independiente, sin afiliación ni respaldo de la Blender
Foundation. Blender es marca registrada de la Blender Foundation.
