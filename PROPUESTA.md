# Rápidos y Multados — notas del recuperatorio

Recuperatorio de diciembre 2026 de Paradigma Lógico: se modela la infracción cometida por cada conductor.

- Enunciado: `2026 - Recuperatorio — Rápidos y Multados.md`
- Solución y tests: `swipl -g run_tests -t halt solucion.pl`

El parcial es escrito a mano, así que la base de conocimientos está recortada a los casos necesarios: 6 conductores, 2 licencias, 4 egresos de autoescuela y 8 infracciones más la regla de Patán.

## Esqueleto

| Punto | Qué pide | Qué evalúa |
| --- | --- | --- |
| 1 | Base de conocimientos | Modelado, universo cerrado, functores, hecho vs. regla |
| 2 | `cometioAlgoGrave/1` sobre un conductor | Un solo predicado pedido, que delega en un auxiliar polimórfico (`esGrave/1`) |
| 3 | `formaTemerarios/1`: algún egresado cometió algo y todas las infracciones de sus egresados son graves | `forall` con antecedente compuesto, generador, verdad vacía |
| 4 | `conservaLaHabilitacion/1`: ningún egresado profesional cometió algo grave | `not` con una conjunción adentro, inversibilidad |
| 5 | `totalMultas/2`: sumar las multas de un conductor ($10.000 por leve y $30.000 más extras por grave) | Agregación con `findall` y `sum_list`, generador, total cero e inversibilidad |

El punto 5 usa `findall` y `sum_list`. No requiere recursividad explícita: el punto de manos y contramanos se sacó.

El importe de cada multa se calcula con `importeMulta/2`, que reutiliza `esGrave/1`. La gravedad depende únicamente de la infracción: llevar pasajeros sin cinturón es grave si son más de dos. Solo las graves suman extras: $1.000 por cada km/h sobre la máxima (reutilizando `velocidadMaxima/2`) o $5.000 por alcoholemia. Las demás graves pagan solo el piso. El generador `conductor/1` permite enumerar los totales e incluir a Alfred con total cero, sin asignar totales a conductores desconocidos.

El enunciado del punto 2 no nombra a `esGrave/1`: descubrir el auxiliar es parte de lo que se evalúa. El punto 3 lo reutiliza en el consecuente del `forall` y el punto 4 reutiliza `cometioAlgoGrave/1` dentro del `not`.

## Para qué está cada caso de la base

| Conductor | Autoescuela | Infracciones | Caso que cubre |
| --- | --- | --- | --- |
| Toretto | La Furiosa | exceso grave, semáforo en rojo | Todas graves: La Furiosa forma temerarios. No es profesional: La Furiosa conserva la habilitación igual |
| Meteoro | El Volante | exceso grave, celular | Graves y leves mezcladas: El Volante no forma temerarios. Profesional con algo grave: El Volante pierde la habilitación |
| Pierre | El Volante | exceso leve, doble fila | Segundo egresado de El Volante: el antecedente del `forall` recorre a más de un egresado. No cometió nada grave |
| Patán | ninguna | las de Pierre | Hecho vs. regla. Hereda las infracciones, no la autoescuela |
| Cruella | ninguna | alcoholemia leve, 3 sin cinturón | Comete algo grave por un tipo y no por el otro. Única lista justificada. Profesional con algo grave que no afecta a ninguna autoescuela |
| Alfred | La Prudente | ninguna | Verdad vacía del `forall`: La Prudente no forma temerarios. Universo cerrado |

## Respuestas esperadas

- Cometieron algo grave: Toretto, Meteoro y Cruella.
- Forman temerarios: La Furiosa.
- Conservan la habilitación: La Furiosa y La Prudente.
- Totales a pagar: Toretto $180.000; Meteoro $100.000; Cruella $40.000; Pierre y Patán $20.000 cada uno; Alfred $0.

## Errores que los ejemplos del enunciado no detectan

- En el punto 4, leer "ningún egresado es profesional" (olvidarse de la infracción grave): da las mismas respuestas, porque no hay ningún egresado profesional sin infracciones graves. Hay que leer el código.
- En el punto 4, una autoescuela sin egresados profesionales conserva la habilitación por vacuidad (La Furiosa, La Prudente). Es lo que pide la regla tal como está escrita.

## Pendientes sin decidir

1. La lista de personas sin cinturón se conserva: permite contar cuántas personas iban sin cinturón.
2. Alcoholemia con decimales o enteros.
3. Personajes de referencia o nombres genéricos.
4. Puntaje: suma 10 (2 puntos por cada uno de los 5 puntos); falta definir la escala de aprobación.
