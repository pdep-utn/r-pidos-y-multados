**Rápidos y Multados**

# **El dominio**

La Agencia de Seguridad Vial nos pidió un sistema que registre las infracciones que comete cada conductor y evalúe a las autoescuelas donde aprendieron a manejar. Todos los predicados deben ser **inversibles**.

# **Punto 1 — Base de conocimientos** *(2 puntos)*

Modelar la siguiente información en una base de conocimientos:

* Los conductores registrados son Toretto, Meteoro, Pierre, Patán, Cruella y Alfred.

* Meteoro y Cruella tienen licencia profesional. Toretto no (se la sacaron hace rato).

* Toretto aprendió a manejar en la autoescuela La Furiosa; Meteoro y Pierre, en El Volante; y Alfred, en La Prudente. Cruella y Patán nunca pisaron una autoescuela.

* Toretto fue registrado a 180 km/h en una avenida y cruzó un semáforo en rojo.

* Meteoro fue registrado a 190 km/h en una autopista y usó el celular mientras manejaba.

* Pierre fue registrado a 70 km/h en una avenida y estacionó mal, en doble fila.

* Cruella dio 0.8 en un control de alcoholemia y llevaba sin cinturón a Pongo, Perdita y Lucky.

* Alfred nunca cometió una infracción.

* Nadie fue multado por circular por la banquina.

* Patán es el copiloto de Pierre, así que comete todas las infracciones que comete Pierre.

Escribir la base de conocimientos. Indicar y justificar con conceptos teóricos el modelado.

# **Punto 2 — Infracciones graves** *(2 puntos)*

No todas las infracciones pesan lo mismo. Una infracción es **grave** según su tipo:

* **Exceso de velocidad:** es grave si la velocidad registrada supera por más de 40 km/h la máxima de la vía. La máxima es 60 km/h en una avenida y 130 en una autopista.

* **Semáforo en rojo:** siempre es grave.

* **Alcoholemia:** es grave si la graduación es mayor a 1.

* **Estacionar mal:** es grave si es sobre una rampa.

* **Usar el celular:** nunca es grave.

* **Pasajeros sin cinturón:** es grave si son más de dos.

Definir el predicado **cometioAlgoGrave/1**, que se satisface para un conductor que cometió al menos una infracción grave.

**Por ejemplo:** Toretto cometió algo grave: su exceso en la avenida. Pierre no: su exceso en la misma avenida no llega a ser grave. Cruella sí, pero no por la alcoholemia. Debe poder preguntarse quiénes cometieron algo grave sin nombrar a ninguno en particular.

# **Punto 3 — Autoescuelas que forman temerarios** *(2 puntos)*

Una autoescuela **forma temerarios** si alguno de sus egresados cometió alguna infracción y absolutamente todas las infracciones que cometieron sus egresados son graves.

Definir el predicado **formaTemerarios/1**.

**Por ejemplo:** La Furiosa forma temerarios. El Volante no, porque el uso del celular de Meteoro no es grave, y lo de Pierre tampoco. La Prudente tampoco: ninguno de sus egresados cometió una infracción. Debe poder preguntarse qué autoescuelas forman temerarios sin nombrar a ninguna en particular.

# **Punto 4 — Habilitación de las autoescuelas** *(2 puntos)*

Una autoescuela **conserva la habilitación** si ninguno de sus egresados con licencia profesional cometió una infracción grave.

Definir el predicado **conservaLaHabilitacion/1**.

**Por ejemplo:** El Volante no conserva la habilitación, por culpa de Meteoro. La Furiosa sí la conserva: Toretto cometió infracciones graves, pero no es profesional. Debe poder preguntarse qué autoescuelas conservan la habilitación sin nombrar a ninguna en particular.

# **Punto 5 — Total a pagar** *(2 puntos)*

Para los distintos tipos de infracciones se cobran multas diferentes y queremos saber cuánto se le cobrará en total a un conductor mediante un predicado **totalMultas/2**.

Las infracciones que **no son graves** se multan todas **$10.000**. Para las **graves** hay un piso de **$30.000** y podrían tener un extra que depende del tipo de infracción:

* **Exceso de velocidad:** suma **$1.000** por cada km/h por encima de la máxima permitida para la vía.

* **Alcoholemia:** suma **$5.000**.

Para un conductor que no cometió ninguna infracción, el total debería ser **0**.

*Evitar ideas duplicadas.*

*Puntaje del examen: 10 puntos en total (escala de aprobación a definir).*
