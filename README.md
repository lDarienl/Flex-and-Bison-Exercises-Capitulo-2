# Flex & Bison — Capítulo 2 (Using Flex) — Ejercicios 1–3

Repositorio con la solución a los ejercicios del **Capítulo 2 (Using Flex)** del libro *Flex & Bison*.

Incluye:
- Respuestas explicadas en Markdown (`docs/`)
- Implementaciones en Flex (`src/`) basadas en los ejemplos del capítulo (2-3 y 2-4)
- Archivos generados por compilación (Flex genera `.c`) y binarios compilados, porque el profesor pidió subirlos

---

## Estructura del proyecto

```

Flex-and-Bison-Exercises-Capitulo-2/
├── README.md
├── docs/
│   └── respuestas-cap2.md
├── src/
│   ├── fb2-3-chunked.l
│   └── fb2-4-concordance-ci.l
├── fb2-3-chunked.c               # generado por flex
├── fb2-4-concordance-ci.c        # generado por flex
├── fb2-3-chunked                 # binario compilado
├── concordance                   # binario compilado
└── archivos de prueba:
├── prueba1.txt
├── prueba_bug_mayus.txt
├── prueba_ruido.txt
├── main.c
├── header.h
├── main_mal_include.c
└── main_include_inexistente.c

````

---

## Requisitos

Entorno Linux/WSL Ubuntu con:
- `flex`
- compilador C (`cc` o `gcc`)
- librería de Flex: `-lfl`

Instalación típica en Ubuntu:

```bash
sudo apt-get update
sudo apt-get install -y flex gcc
````

---

## Compilación

> Nota: se generan archivos `.c` (salida de `flex`) y luego se compilan con `cc ... -lfl`.

Desde la raíz del repo:

### Ejercicio 1 (scanner basado en Example 2-3)

```bash
flex -o fb2-3-chunked.c src/fb2-3-chunked.l
cc -o fb2-3-chunked fb2-3-chunked.c -lfl
```

### Ejercicio 2 (concordance basado en Example 2-4)

```bash
flex -o fb2-4-concordance-ci.c src/fb2-4-concordance-ci.l
cc -o concordance fb2-4-concordance-ci.c -lfl
```

---

## Ejecución y pruebas

### 1) Ejercicio 2 — `concordance` (case-insensitive sin `%option case-insensitive`)

Este programa genera una “referencia cruzada” de palabras: imprime cada palabra junto con los archivos y líneas donde aparece.

Se alimenta con **uno o más archivos** como argumentos (o stdin si no se pasan archivos).

#### Prueba básica

```bash
./concordance prueba1.txt
```

#### Prueba que confirma case-insensitive (sin romper palabras por mayúsculas)

```bash
./concordance prueba_bug_mayus.txt
```

En esta prueba hay mezclas como `FOX FoX fOx`. El resultado correcto debe unificarlas como la misma palabra
(la tabla de símbolos usa `tolower()` en el hash y `strcasecmp()` al comparar).

#### Prueba con ruido (signos, guiones, números)

```bash
./concordance prueba_ruido.txt
```

Sirve para ver cómo el scanner define “palabra”:

* El patrón actual reconoce secuencias de letras (`[A-Za-z]+`) y casos simples como `isn't` / `Bar's`
* No incluye números dentro de la palabra (por eso `version2` se registra como `version`)

---

### 2) Ejercicio 1 — `fb2-3-chunked` (scanner con includes + line numbers)

Este programa está inspirado en el Example 2-3 del capítulo: intenta detectar líneas de `#include "archivo"`
y “meter” el contenido del archivo incluido en la salida, manteniendo un stack de buffers.

#### Ejecutar sobre un archivo fuente

```bash
./fb2-3-chunked main.c
```

#### Archivos de prueba incluidos

* `main.c` incluye `header.h`
* `main_include_inexistente.c` incluye `noexiste.h` (debería forzar un error)
* `main_mal_include.c` tiene una línea de include “sucia” (`#include "header.h" extra`) para forzar formato inválido

#### Qué debería pasar (criterio de validación)

* Para `main.c`: debería imprimir también el contenido de `header.h` cuando encuentre el include.
* Para `main_include_inexistente.c`: debería mostrar el error `noexiste.h: No such file or directory` (por `perror`).
* Para `main_mal_include.c`: debería reportar “bad include line” y terminar (según el ejemplo del capítulo).

> Si al correr las pruebas el programa solo imprime el `#include` como texto normal y continúa,
> significa que la regla que detecta `#include` no se está activando y hay que corregir el patrón.

---

## Qué se hizo y por qué

### Ejercicio 1 (patrones por bloques grandes)

En el capítulo se explica que es mejor hacer matching en trozos grandes que carácter por carácter.
El ejercicio discute por qué `^.*\n` no funciona bien en el contexto del Example 2-3:

* `^` solo matchea al inicio de línea; si el scanner está en medio de línea, falla.
* `.` no matchea `\n`, así que hay que manejar el salto de línea explícitamente.

La implementación intenta leer “chunks” de texto (por ejemplo, `[^\n]+`) y manejar `\n` por separado
para mantener `yylineno` correctamente.

### Ejercicio 2 (case-insensitive sin opción global)

En lugar de usar `%option case-insensitive`, se implementa insensibilidad a mayúsculas/minúsculas en la tabla de símbolos:

* El hash usa `tolower()` para que `A` y `a` caigan en el mismo bucket.
* La búsqueda usa `strcasecmp()` para comparar sin importar mayúsculas.

Además, la regla léxica se ajusta a `[A-Za-z]+` para no partir palabras cuando empiezan en mayúscula
(ejemplo: `The` no debe convertirse en `he`).

### Ejercicio 3 (tabla de símbolos variable)

La respuesta explica por qué **chaining** hace más difícil imprimir una referencia cruzada ordenada
(porque los símbolos quedan en listas enlazadas dispersas, y hay que recolectarlos antes de ordenar),
mientras que con **rehashing** sigues teniendo una estructura tipo arreglo que se ordena más directo.

---

## Archivo de respuestas

Las respuestas escritas están en:

* `docs/respuestas-cap2.md`

---

## Nota importante (estado actual del include)

Si `fb2-3-chunked` no está incluyendo archivos todavía, el repositorio sigue siendo válido para el ejercicio 1
sobre patrones y chunking, pero no refleja completamente el comportamiento del Example 2-3.

Para verificar:

```bash
./fb2-3-chunked main_include_inexistente.c
```

Si NO aparece `noexiste.h: No such file or directory`, entonces la regla de `#include` no se disparó.

````

