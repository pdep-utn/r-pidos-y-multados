% =====================================================================
% Recuperatorio: Rápidos y Multados - Paradigma Lógico
% =====================================================================

% ---------------------------------------------------------------------
% Punto 1 - Base de conocimientos
% ---------------------------------------------------------------------

% conductor/1
conductor(toretto).
conductor(meteoro).
conductor(pierre).
conductor(patan).
conductor(cruella).
conductor(alfred).

% licenciaProfesional/1
licenciaProfesional(meteoro).
licenciaProfesional(cruella).

% aprendioEn/2
aprendioEn(toretto, laFuriosa).
aprendioEn(meteoro, elVolante).
aprendioEn(pierre,  elVolante).
aprendioEn(alfred,  laPrudente).

% cometio/2
cometio(toretto, excesoDeVelocidad(180, avenida)).
cometio(toretto, semaforoEnRojo).
cometio(meteoro, excesoDeVelocidad(190, autopista)).
cometio(meteoro, usarElCelular).
cometio(pierre,  excesoDeVelocidad(70, avenida)).
cometio(pierre,  estacionarMal(dobleFila)).
cometio(cruella, alcoholemia(0.8)).
cometio(cruella, sinCinturon([pongo, perdita, lucky])).
cometio(patan, Infraccion):-
    cometio(pierre, Infraccion).


% ---------------------------------------------------------------------
% Punto 2 - Infracciones graves
% ---------------------------------------------------------------------

% cometioAlgoGrave/1
cometioAlgoGrave(Conductor):-
    cometio(Conductor, Infraccion),
    esGrave(Infraccion).

% velocidadMaxima/2: relaciona una vía con su velocidad máxima.
velocidadMaxima(avenida, 60).
velocidadMaxima(autopista, 130).

% esGrave/1: clasifica la infracción según su tipo.
esGrave(excesoDeVelocidad(VelocidadRegistrada, Via)):-
    velocidadMaxima(Via, VelocidadMaxima),
    VelocidadRegistrada - VelocidadMaxima > 40.

esGrave(semaforoEnRojo).

esGrave(alcoholemia(Graduacion)):-
    Graduacion > 1.

esGrave(estacionarMal(rampa)).

esGrave(sinCinturon(PasajerosSinCinturon)):-
    length(PasajerosSinCinturon, CantidadDePasajeros),
    CantidadDePasajeros > 2.


% ---------------------------------------------------------------------
% Punto 3 - Autoescuelas que forman temerarios (forall)
% ---------------------------------------------------------------------

% formaTemerarios/1
formaTemerarios(Autoescuela):-
    aprendioEn(Conductor, Autoescuela),
    cometio(Conductor, _),
    forall((aprendioEn(Egresado, Autoescuela), cometio(Egresado, Infraccion)),
           esGrave(Infraccion)).


% ---------------------------------------------------------------------
% Punto 4 - Habilitación de las autoescuelas (not)
% ---------------------------------------------------------------------

% conservaLaHabilitacion/1
conservaLaHabilitacion(Autoescuela):-
    aprendioEn(_, Autoescuela),
    not((aprendioEn(Egresado, Autoescuela),
         licenciaProfesional(Egresado),
         cometioAlgoGrave(Egresado))).


% ---------------------------------------------------------------------
% Punto 5 - Total a pagar (agregación)
% ---------------------------------------------------------------------

totalMultas(Conductor, Total) :-
    conductor(Conductor),
    findall(Importe,
            (cometio(Conductor, Infraccion), importeMulta(Infraccion, Importe)),
            Importes),
    sum_list(Importes, Total).

importeMulta(Infraccion, Importe) :-
    esGrave(Infraccion),
    extraMulta(Infraccion, Extra),
    Importe is 30000 + Extra.

importeMulta(Infraccion, 10000) :-
    not(esGrave(Infraccion)).

extraMulta(excesoDeVelocidad(VelocidadRegistrada, Via), Extra) :-
    velocidadMaxima(Via, VelocidadMaxima),
    Extra is (VelocidadRegistrada - VelocidadMaxima) * 1000.

extraMulta(alcoholemia(_), 5000).
extraMulta(semaforoEnRojo, 0).
extraMulta(estacionarMal(_), 0).
extraMulta(sinCinturon(_), 0).


% =====================================================================
% Tests
% =====================================================================

:- begin_tests(rapidosYMultados).

% ---------------------------------------------------------------------
% Punto 1 - Base de conocimientos y universo cerrado
% ---------------------------------------------------------------------

test(los_seis_conductores_estan_registrados,
     set(Conductor == [alfred, cruella, meteoro, patan, pierre, toretto])) :-
    conductor(Conductor).

test(meteoro_y_cruella_tienen_licencia_profesional,
     set(Conductor == [cruella, meteoro])) :-
    licenciaProfesional(Conductor).

test(toretto_no_tiene_licencia_profesional_aunque_nadie_lo_haya_afirmado) :-
    not(licenciaProfesional(toretto)).

test(los_egresados_de_el_volante_son_meteoro_y_pierre,
     set(Conductor == [meteoro, pierre])) :-
    aprendioEn(Conductor, elVolante).

test(cruella_y_patan_nunca_pisaron_una_autoescuela) :-
    not(aprendioEn(cruella, _)),
    not(aprendioEn(patan, _)).

test(patan_no_hereda_la_autoescuela_de_pierre) :-
    aprendioEn(pierre, elVolante),
    not(aprendioEn(patan, elVolante)).

test(alfred_nunca_cometio_una_infraccion) :-
    not(cometio(alfred, _)).

test(nadie_circulo_por_la_banquina) :-
    not(cometio(_, circularPorLaBanquina)).

test(patan_comete_todas_las_infracciones_de_pierre) :-
    forall(cometio(pierre, Infraccion), cometio(patan, Infraccion)).

test(patan_no_comete_ninguna_infraccion_de_mas) :-
    forall(cometio(patan, Infraccion), cometio(pierre, Infraccion)).

test(cada_infraccion_registrada_es_de_un_conductor_conocido) :-
    forall(cometio(Conductor, _), conductor(Conductor)).

test(cada_egresado_es_un_conductor_conocido) :-
    forall(aprendioEn(Conductor, _), conductor(Conductor)).


% ---------------------------------------------------------------------
% Punto 2 - cometioAlgoGrave/1 y su auxiliar esGrave/1
% ---------------------------------------------------------------------

test(toretto_cometio_algo_grave, [nondet]) :-
    cometioAlgoGrave(toretto).

test(meteoro_cometio_algo_grave_aunque_el_celular_no_lo_sea, [nondet]) :-
    cometioAlgoGrave(meteoro).

test(cruella_cometio_algo_grave_por_los_pasajeros_sin_cinturon, [nondet]) :-
    not(esGrave(alcoholemia(0.8))),
    cometioAlgoGrave(cruella).

test(pierre_no_cometio_nada_grave) :-
    not(cometioAlgoGrave(pierre)).

test(patan_tampoco_porque_comete_lo_mismo_que_pierre) :-
    not(cometioAlgoGrave(patan)).

test(alfred_no_cometio_nada_grave_porque_no_cometio_nada) :-
    not(cometioAlgoGrave(alfred)).

test(cometio_algo_grave_es_inversible,
     set(Conductor == [cruella, meteoro, toretto])) :-
    cometioAlgoGrave(Conductor).

test(el_exceso_de_toretto_en_la_avenida_es_grave, [nondet]) :-
    esGrave(excesoDeVelocidad(180, avenida)).

test(el_exceso_de_pierre_en_la_avenida_no_es_grave) :-
    not(esGrave(excesoDeVelocidad(70, avenida))).

test(pasarse_exactamente_por_40_no_es_grave) :-
    not(esGrave(excesoDeVelocidad(100, avenida))).

test(la_misma_velocidad_puede_ser_grave_o_no_segun_la_via, [nondet]) :-
    esGrave(excesoDeVelocidad(150, avenida)),
    not(esGrave(excesoDeVelocidad(150, autopista))).

test(cruzar_un_semaforo_en_rojo_siempre_es_grave, [nondet]) :-
    esGrave(semaforoEnRojo).

test(una_alcoholemia_mayor_a_1_es_grave, [nondet]) :-
    esGrave(alcoholemia(1.2)).

test(estacionar_en_una_rampa_es_grave, [nondet]) :-
    esGrave(estacionarMal(rampa)).

test(estacionar_en_doble_fila_no_es_grave) :-
    not(esGrave(estacionarMal(dobleFila))).

test(usar_el_celular_nunca_es_grave) :-
    not(esGrave(usarElCelular)).

test(llevar_tres_pasajeros_sin_cinturon_es_grave, [nondet]) :-
    esGrave(sinCinturon([pongo, perdita, lucky])).

test(llevar_dos_pasajeros_sin_cinturon_no_es_grave) :-
    not(esGrave(sinCinturon([pongo, perdita]))).


% ---------------------------------------------------------------------
% Punto 3 - formaTemerarios/1
% ---------------------------------------------------------------------

test(la_furiosa_forma_temerarios, [nondet]) :-
    formaTemerarios(laFuriosa).

test(el_volante_no_forma_temerarios_porque_sus_egresados_cometieron_leves) :-
    not(formaTemerarios(elVolante)).

test(la_prudente_no_forma_temerarios_porque_sus_egresados_no_cometieron_nada) :-
    % Sin exigir al menos una infracción, el forall sería verdadero por
    % vacuidad.
    not(formaTemerarios(laPrudente)).

test(una_autoescuela_desconocida_no_forma_temerarios) :-
    not(formaTemerarios(laInexistente)).

test(la_unica_que_forma_temerarios_es_la_furiosa,
     set(Autoescuela == [laFuriosa])) :-
    formaTemerarios(Autoescuela).


% ---------------------------------------------------------------------
% Punto 4 - conservaLaHabilitacion/1
% ---------------------------------------------------------------------

test(el_volante_no_conserva_la_habilitacion_por_meteoro) :-
    licenciaProfesional(meteoro),
    not(conservaLaHabilitacion(elVolante)).

test(la_furiosa_la_conserva_porque_toretto_no_es_profesional, [nondet]) :-
    cometioAlgoGrave(toretto),
    conservaLaHabilitacion(laFuriosa).

test(la_prudente_la_conserva) :-
    conservaLaHabilitacion(laPrudente).

test(una_autoescuela_desconocida_no_tiene_habilitacion) :-
    not(conservaLaHabilitacion(laInexistente)).

test(conserva_la_habilitacion_es_inversible,
     set(Autoescuela == [laFuriosa, laPrudente])) :-
    conservaLaHabilitacion(Autoescuela).

% ---------------------------------------------------------------------
% Punto 5 - totalMultas/2
% ---------------------------------------------------------------------

test(toretto_paga_dos_multas_graves) :-
    totalMultas(toretto, 180000).

test(meteoro_paga_una_grave_y_una_leve) :-
    totalMultas(meteoro, 100000).

test(cruella_paga_una_grave_y_una_leve) :-
    totalMultas(cruella, 40000).

test(pierre_paga_dos_multas_leves) :-
    totalMultas(pierre, 20000).

test(patan_paga_por_las_infracciones_heredadas) :-
    totalMultas(patan, 20000).

test(alfred_no_debe_pagar) :-
    totalMultas(alfred, 0).

test(un_conductor_desconocido_no_tiene_total, [fail]) :-
    totalMultas(desconocido, _).

test(no_acepta_un_total_incorrecto, [fail]) :-
    totalMultas(toretto, 40000).

test(se_pueden_obtener_todos_los_totales,
     set(Conductor-Total == [alfred-0, cruella-40000, meteoro-100000,
                            patan-20000, pierre-20000, toretto-180000])) :-
    totalMultas(Conductor, Total).

test(se_puede_buscar_por_importe,
     set(Conductor == [patan, pierre])) :-
    totalMultas(Conductor, 20000).

test(solo_alfred_tiene_total_cero, set(Conductor == [alfred])) :-
    totalMultas(Conductor, 0).

test(el_extra_de_velocidad_cuenta_todo_el_exceso,
     all(Importe == [71000])) :-
    importeMulta(excesoDeVelocidad(101, avenida), Importe).

test(el_exceso_de_40_no_recibe_piso_ni_extra,
     all(Importe == [10000])) :-
    importeMulta(excesoDeVelocidad(100, avenida), Importe).

test(la_alcoholemia_grave_suma_el_extra_al_piso,
     all(Importe == [35000])) :-
    importeMulta(alcoholemia(1.2), Importe).

test(la_alcoholemia_de_1_no_recibe_extra,
     all(Importe == [10000])) :-
    importeMulta(alcoholemia(1), Importe).

test(el_semaforo_en_rojo_solo_paga_el_piso,
     all(Importe == [30000])) :-
    importeMulta(semaforoEnRojo, Importe).

test(estacionar_en_rampa_solo_paga_el_piso,
     all(Importe == [30000])) :-
    importeMulta(estacionarMal(rampa), Importe).

test(tres_pasajeros_sin_cinturon_solo_pagan_el_piso,
     all(Importe == [30000])) :-
    importeMulta(sinCinturon([pongo, perdita, lucky]), Importe).

test(dos_pasajeros_sin_cinturon_pagan_multa_leve,
     all(Importe == [10000])) :-
    importeMulta(sinCinturon([pongo, perdita]), Importe).

test(una_persona_sin_cinturon_no_es_grave, [fail]) :-
    esGrave(sinCinturon([cruella])).

test(dos_sin_cinturon_incluyendo_al_conductor_no_es_grave, [fail]) :-
    esGrave(sinCinturon([pongo, cruella])).

test(una_lista_vacia_no_es_grave, [fail]) :-
    esGrave(sinCinturon([])).

test(una_persona_sin_cinturon_paga_multa_leve,
     all(Importe == [10000])) :-
    importeMulta(sinCinturon([cruella]), Importe).

test(dos_sin_cinturon_incluyendo_al_conductor_pagan_multa_leve,
     all(Importe == [10000])) :-
    importeMulta(sinCinturon([pongo, cruella]), Importe).

test(tres_sin_cinturon_incluyendo_al_conductor_no_duplican_la_multa,
     all(Importe == [30000])) :-
    importeMulta(sinCinturon([cruella, pongo, perdita]), Importe).

:- end_tests(rapidosYMultados).
