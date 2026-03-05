### Ejercicio 1: Patrones de coincidencia de líneas

**Pregunta:** ¿Por qué el ejemplo 2-3 no coincide con las líneas una a la vez usando el patrón `^.*\n`? Sugiere un patrón para bloques más grandes.

**Respuesta:**

* 
**El problema del anclaje (`^`):** El metacarácter `^` obliga a que el patrón coincida únicamente al **comienzo de una línea**. En el ejemplo 2-3, cuando el escáner procesa una instrucción como `#include "archivo"`, después de reconocer el nombre del archivo, el escáner se encuentra en la **mitad de la línea**. Como ya no está al principio, el patrón `^.*\n` fallará y no podrá reconocer el resto de esa línea.


* 
**Limitación de `.`:** El punto `.` coincide con cualquier carácter **excepto el salto de línea (`\n`)**. Por lo tanto, `.*` solo puede capturar contenido dentro de una misma línea, no múltiples líneas.


* **Sugerencia para bloques más grandes:** Para capturar "trozos" más grandes de texto sin importar si estás al inicio de la línea o no, podrías usar un patrón como `.*\n` (eliminando el ancla `^`) o, para múltiples líneas, algo como `([^\n]*\n)+`. Sin embargo, esto debe usarse con cuidado para no interferir con otras reglas como las de los archivos incluidos.

---

### Ejercicio 2: Concordancia insensible a mayúsculas/minúsculas

**Objetivo:** Hacer que el programa de concordancia ignore mayúsculas/minúsculas **sin usar** `%option case-insensitive`.

**Solución aplicada:**
- La regla de palabras acepta letras mayúsculas y minúsculas: `[A-Za-z]+(...)`
- La función `symhash()` aplica `tolower()` al calcular el hash.
- La función `lookup()` compara con `strcasecmp()` para tratar `Fox`, `FOX`, `foX` como el mismo símbolo.

De esta forma, el scanner puede leer palabras en cualquier mezcla de mayúsculas, pero la tabla de símbolos las unifica al buscar/insertar.

---

### Ejercicio 3: Tabla de símbolos de tamaño variable

**Pregunta:** ¿Qué técnica (Chaining vs. Rehashing) haría más difícil producir la referencia cruzada y por qué?

**Respuesta:**

* **La técnica más "complicada" (messier):** El **Encadenamiento (Chaining)**.
* 
**Razón:** En el programa de concordancia, los resultados deben imprimirse en orden alfabético. El código actual usa `qsort` sobre un arreglo contiguo (`symtab`).


* Con **Rehashing**, los datos siguen estando en un arreglo plano (aunque más grande), por lo que `qsort` sigue funcionando fácilmente saltando los espacios vacíos.
* Con **Chaining**, los símbolos están dispersos en múltiples listas enlazadas. Para ordenarlos, primero tendrías que recorrer todas las listas, copiar todos los punteros a un nuevo arreglo temporal y luego ordenar ese arreglo. Esto añade pasos extra de gestión de memoria y recolección de datos que no son necesarios con un arreglo redimensionable.




