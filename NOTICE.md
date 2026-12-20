# Créditos y avisos

Forma 3D Oficial es un proyecto independiente de Yahir Apodaca Najera.
No está afiliado ni respaldado por la Blender Foundation.
Blender es una marca registrada de la Blender Foundation.

## Trabajo de otros que este proyecto usa o usará

- **Blender** (Blender Foundation y colaboradores) — el cerebro 3D que
  este port lleva al iPhone, bajo GPL-2.0-or-later.
  https://www.blender.org
- **yu314-coder/python-ios-lib** — compilación de Blender (`bpy`) y
  Python para iOS arm64, con los parches de iOS en `blender_ios/`.
  https://github.com/yu314-coder/python-ios-lib
- **yu314-coder/blender-local** — referencia del puente interfaz ↔ `bpy`
  y del viewport Metal en iPhone (su cáscara es MIT; el `bpy` que
  empaqueta es GPL-2.0-or-later).
  https://github.com/yu314-coder/blender-local

Desde la v0.2 la app empaqueta el `bpy` real de Blender (GPL-2.0-or-later)
compilado para iOS por python-ios-lib, y scripts de staging/puente
adaptados de blender-local (MIT, Copyright (c) 2026 Yu Yao-Hsing).
La base actual trae Blender 5.3, no 5.2 LTS.
