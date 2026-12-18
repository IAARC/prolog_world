# Decisiones de Arquitectura

Este documento registra de forma resumida las decisiones de diseño más relevantes tomadas durante la implementación del Proyecto 2.

---

## Manejo de duplicados, orden lexicográfico y copias en `terna/3` y `mundo_chiquito/0`

- **Autor:** Andrés Ramírez
- **Módulos involucrados:** `src/nucleo.pl`

### Contexto

`terna(M, P, B)` debe calcular jugadas válidas y `mundo_chiquito/0` imprimirlas en orden lexicográfico sin repetidos. Se deben resolver tres detalles: posibles duplicados por hechos repetidos, la regla de que una terna `(M, P, M)` solo es válida si `M` también tiene copias en el mazo, y asegurar que el orden coincida con el texto `"M P B"`.

### Opciones consideradas

1. **Duplicados y orden:** Se descartó ordenar términos `t(M, P, B)` con `findall/3` o `setof/3` porque no siempre coincide con el orden de la cadena impresa.
2. **Copias:** Se descartó verificar solo `en_mazo(P, _)` sin revisar la cantidad de copias, ya que permitiría cartas con `0` copias o valores inválidos.

### Decisión

- En `mundo_chiquito/0`, se formatea cada terna a cadena `"M P B"` dentro de `findall/3`, se deduplica y ordena con `sort/2`, y se imprime línea por línea.
- En `terna/3` y `puentes/3`, se usa `en_mazo_activo/1` para exigir copias enteras `>= 1`, delegando a `compatibles/2` la validación de mostros y desigualdades.

### Consecuencias

- **Positivas:** `mundo_chiquito/0` no falla si no hay ternas, elimina duplicados y respeta el orden lexicográfico exacto del texto; `(M, P, M)` se comporta según las reglas del juego.
- **Negativas / Trade-offs:** `terna/3` por sí solo sigue siendo no-determinista si existen hechos repetidos en la base dinámica (previsto en las pruebas con `[nondet]`).

---

## Recolección de errores en `errores_mazo/1`, `findall/3` y negación segura (`\+`)

- **Autor:** John Garrido
- **Módulos involucrados:** `src/validacion.pl`

### Contexto

`errores_mazo(Es)` debe reportar las 8 categorías de errores sin detenerse en el primero, sin duplicados y ordenados con `sort/2`. El principal riesgo es la negación insegura (*floundering*) si se usa `\+` con variables libres, además de evitar excepciones `type_error` ante valores corruptos no enteros.

### Opciones consideradas

1. **Recolección:** Se descartaron 8 `findall/3` separados por ser repetitivos y difíciles de extender.
2. **Duplicados:** Se prefirió `aggregate_all(count, ..., C)` sobre contar listas manualmente con `findall/3` y `length/2`.
3. **Seguridad:** Se exige instanciar siempre variables con un generador positivo antes de `\+` y validar tipos (`integer/1`, `atom/1`) previamente.

### Decisión

Se implementó un único `findall(E, error(E), Es0)` seguido de `sort(Es0, Es)`, usando un predicado multi-cláusula `error/1` con 8 cláusulas seguras. Además, `definicion/1` agrupa `mostro/4` y `conjuro/1` para detectar si un mismo nombre se definió como ambos.

### Consecuencias

- **Positivas:** Código compacto y mantenible; `sort/2` elimina duplicados automáticamente; no hay *floundering* ni excepciones en tiempo de ejecución ante datos corruptos.
- **Negativas / Trade-offs:** `error/1` puede generar soluciones temporales repetidas antes del `sort/2`, pero con un impacto despreciable para el tamaño de los mazos.

---

## Diseño de la DCG de consultas en español, precedencia `no`/`y`/`o` y recursión por la izquierda

- **Autor:** John Garrido
- **Módulos involucrados:** `src/consultas.pl`, `mundo_chiquito.pl`

### Contexto

`leer_consulta(Texto, Consulta)` debe traducir consultas en español (insensibles a mayúsculas) sin librerías prohibidas ni expresiones regulares. Debe respetar la precedencia de `no` (900, `fy`), `y` (950, `xfy`) y `o` (960, `xfy`) evitando la recursión por la izquierda que causaría desbordamiento de pila en una DCG.

### Opciones consideradas

1. **Tokenización:** Se prefirió preprocesar `Texto` en `tokens/2` (minúsculas, separación por espacios/saltos y conversión numérica) en lugar de operar directamente sobre códigos de caracteres en la DCG.
2. **Gramática:** Se descartó un acumulador iterativo porque generaría asociatividad a la izquierda, incompatible con `xfy`.

### Decisión

Se usa una DCG estratificada recursiva por la derecha (`disyuncion` → `conjuncion` → `negacion` → `simple`) con `resto_disyuncion//2` y `resto_conjuncion//2`. Se restringen nombres y valores con `reservada/1` para evitar ambigüedades con palabras clave de la gramática.

### Consecuencias

- **Positivas:** Terminación garantizada sin recursión por la izquierda; el árbol sintáctico coincide exactamente con `op/3` (`xfy`/`fy`); fallos limpios ante consultas incompletas.
- **Negativas / Trade-offs:** Un mostro cuyo nombre exacto sea una palabra reservada (como `con` o `nivel`) no podría consultarse por nombre en `leer_consulta/2`.

---

## Arquitectura modular con `ensure_loaded/1`, serialización UTF-8 y política de cortes

- **Autor:** Andrés Ramírez
- **Módulos involucrados:** `mundo_chiquito.pl`, `src/es.pl`

### Contexto

Las pruebas cargan `mundo_chiquito.pl` esperando los predicados públicos, hechos dinámicos y operadores en el módulo `user`. Además, los mazos pueden contener átomos UTF-8 con tildes o comillas que deben conservarse al guardar y