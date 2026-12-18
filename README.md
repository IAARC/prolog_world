# Mundo Chiquito — Proyecto 2 (CI-3661)

Herramienta en **SWI-Prolog 9** para analizar jugadas de *Mundo Chiquito*, buscar cadenas mínimas de compatibilidad, validar mazos y evaluar consultas tanto como términos Prolog como en español mediante una DCG propia.

## Integrantes

- **Andrés Ramírez**
- **John Garrido**

## Estructura del proyecto

```text
.
├── mundo_chiquito.pl          # Punto de entrada: encoding, dynamic, op/3 y carga de módulos
├── src/
│   ├── es.pl                  # cargar_mazo/1 y guardar_mazo/1 (UTF-8, writeq/2)
│   ├── nucleo.pl              # compatibles/2, terna/3, mundo_chiquito/0 y puentes/3
│   ├── busqueda.pl            # cadena_minima/3 (búsqueda en anchura con control de visitados)
│   ├── validacion.pl          # errores_mazo/1 y mazo_valido/0 (8 tipos de error)
│   └── consultas.pl           # cartas/2 y leer_consulta/2 (DCG propia en español)
├── mazos/
│   ├── mitakihara.pl          # Mazo de ejemplo provisto por el curso
│   ├── invalido_validacion.pl # Mazo con errores para probar validación
│   └── leyendas_llaneras.pl   # Mazo original propio (válido, ≥ 6 ternas)
├── pruebas_proyecto2.pl       # Suite de pruebas públicas del curso (plunit)
├── pruebas.pl                 # Suite de pruebas propias (34 pruebas plunit)
├── DECISIONES.md              # Registro de decisiones de arquitectura (ADRs)
├── IA.md                      # Declaración de uso de herramientas de IA
└── README.md                  # Este archivo
```

## Requisitos

- **SWI-Prolog 9**

## Ejecución de pruebas

Desde la raíz del repositorio:

```bash
# 1. Verificar carga limpia sin advertencias
swipl -q -s mundo_chiquito.pl -g halt

# 2. Ejecutar pruebas públicas del curso
swipl -g run_tests -t halt pruebas_proyecto2.pl

# 3. Ejecutar suite de pruebas propias (34 pruebas)
swipl -g run_tests -t halt pruebas.pl
```

## Uso interactivo en SWI-Prolog

```bash
swipl -s mundo_chiquito.pl
```

## Mazo propio: `mazos/leyendas_llaneras.pl`

Mazo original inspirado en espantos y leyendas del folklore venezolano. Pasa `mazo_valido/0`, produce más de 6 ternas válidas de *Mundo Chiquito* e incluye cadenas mínimas de longitud ≥ 3.
