# NEBULA — Sector 09

Homebrew de NES de plataformas y ciencia ficción.

## Prototipo inicial

Esta primera base usa 6502 Assembly y cc65 para generar una ROM NROM-128 (mapper 0).
Incluye inicialización de la PPU, paleta, fondo, un sprite de explorador, lectura del
controlador, movimiento horizontal, salto, gravedad y colisión con el suelo.

## Compilar

Se necesita cc65 (ca65 y ld65) y GNU Make:

```sh
make
```

La ROM se genera en `build/nebula-sector-09.nes`.

## Controles

- Izquierda / Derecha: mover al explorador.
- A: saltar.

## Estado

Prototipo de movimiento inicial. La compilación automatizada se ejecuta mediante
GitHub Actions; la ROM debe probarse en un emulador NES antes de considerarse validada.
