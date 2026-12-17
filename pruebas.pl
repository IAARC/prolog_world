:- encoding(utf8).
:- consult(mundo_chiquito).
:- use_module(library(plunit)).

% Ejecutar con: swipl -g run_tests -t halt pruebas.pl

% --- Auxiliares --------------------------------------------------------------

% usar_hechos(+Hechos): reemplaza la base de conocimiento por Hechos.
usar_hechos(Hechos) :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    maplist(assertz, Hechos).

% Mazo de tres mostros del enunciado, los tres en la mano y en el mazo.
mazo_enunciado :-
    usar_hechos([ mostro(uno, 5, luz, 2100),
                  mostro(dos, 7, luz, 2400),
                  mostro(tres, 7, viento, 2500),
                  en_mazo(uno, 1), en_mazo(dos, 1), en_mazo(tres, 1),
                  en_mano(uno), en_mano(dos), en_mano(tres) ]).

cargar_propio :- cargar_mazo('mazos/leyendas_llaneras.pl').

% Todos los hechos de la base, en orden estándar.
base_actual(Base) :-
    findall(H,
        ( H = mostro(_, _, _, _) ; H = conjuro(_)
        ; H = en_mazo(_, _)      ; H = en_mano(_) ),
        Plantillas),
    findall(H, (member(H, Plantillas), call(H)), Hs),
    msort(Hs, Base).

lineas(Goal, Lineas) :-
    with_output_to(string(S), Goal),
    split_string(S, "\n", "", Ls0),
    exclude(==(""), Ls0, Lineas).

% --- Núcleo ------------------------------------------------------------------

:- begin_tests(nucleo_propio).

test(compatibles_una_caracteristica, [setup(mazo_enunciado), nondet]) :-
    compatibles(uno, dos).          % solo comparten atributo

test(no_compatibles_dos_caracteristicas,
     [setup(usar_hechos([mostro(a, 7, luz, 2000), mostro(b, 7, luz, 2500)])),
      fail]) :-
    compatibles(a, b).              % comparten nivel y atributo

test(no_compatible_consigo_mismo, [setup(mazo_enunciado), fail]) :-
    compatibles(uno, uno).

test(mundo_chiquito_enunciado, [setup(mazo_enunciado)]) :-
    lineas(mundo_chiquito, Ls),
    Ls == ["dos tres dos", "dos uno dos", "tres dos tres",
           "tres dos uno", "uno dos tres", "uno dos uno"].

test(copia_solo_si_esta_en_mazo,
     [setup(usar_hechos([ mostro(m, 5, luz, 2100), mostro(p, 7, luz, 2400),
                          en_mazo(p, 2), en_mano(m) ]))]) :-
    \+ terna(m, p, m),              % m no está en el mazo: no hay copia
    assertz(user:en_mazo(m, 1)),   % el cuerpo corre en el módulo de la unidad
    once(terna(m, p, m)).

test(conjuro_nunca_en_terna,
     [setup(usar_hechos([ mostro(m, 5, luz, 2100), conjuro(c),
                          en_mazo(c, 3), en_mano(m) ])),
      fail]) :-
    terna(_, _, _).

test(sin_repetidos_con_hechos_duplicados,
     [setup(usar_hechos([ mostro(m, 5, luz, 2100), mostro(p, 7, luz, 2400),
                          en_mazo(p, 1), en_mazo(p, 2), en_mazo(m, 1),
                          en_mano(m), en_mano(m) ]))]) :-
    lineas(mundo_chiquito, Ls),
    Ls == ["m p m"].

test(puentes_ordenados_y_vacio, [setup(mazo_enunciado)]) :-
    puentes(uno, uno, Ps),
    Ps == [dos],
    puentes(dos, dos, Ps2),
    Ps2 == [tres, uno],
    puentes(uno, tres, Ps3),
    Ps3 == [dos],
    puentes(uno, no_existe, Ps4),   % sin puente: lista vacía
    Ps4 == [].

test(mazo_propio_valido_y_seis_ternas, [setup(cargar_propio)]) :-
    mazo_valido,
    findall(M-P-B, terna(M, P, B), L0),
    sort(L0, L),
    length(L, N),
    N >= 6.

:- end_tests(nucleo_propio).

% --- Búsqueda ----------------------------------------------------------------

:- begin_tests(busqueda_propia, [setup(cargar_propio)]).

test(cadena_trivial) :-
    cadena_minima(silbon, silbon, C),
    C == [silbon].

test(cadena_es_minima) :-
    cadena_minima(enano_del_avila, maria_lionza, C),
    C = [enano_del_avila | _],
    last(C, maria_lionza),
    length(C, N),
    % no existe una cadena más corta: maria_lionza no es vecina directa
    \+ compatibles(enano_del_avila, maria_lionza),
    N >= 3.

test(sin_camino_falla,
     [setup(usar_hechos([mostro(a, 1, luz, 100), mostro(b, 2, agua, 200)])),
      fail]) :-
    cadena_minima(a, b, _).

test(termina_con_ciclos, [setup(mazo_enunciado)]) :-
    cadena_minima(uno, tres, C),
    C == [uno, dos, tres].

:- end_tests(busqueda_propia).

% --- Validación --------------------------------------------------------------

:- begin_tests(validacion_propia).

test(mazo_vacio_es_valido, [setup(usar_hechos([]))]) :-
    errores_mazo([]),
    mazo_valido.

test(un_error_de_cada_tipo,
     [setup(usar_hechos([ mostro(a, 0, luz, 100),
                          mostro(b, 5, tiempo, 120),
                          mostro(c, 5, agua, -50),
                          mostro(d, 5, agua, 500), conjuro(d),
                          conjuro(e),
                          en_mazo(a, 4), en_mazo(z, 1),
                          en_mazo(d, 1), en_mazo(d, 2),
                          en_mano(e) ]))]) :-
    errores_mazo(E),
    % sort/2 ordena primero por aridad: los errores de un argumento van antes
    E == [ desconocida(z),
           duplicada(d),
           mano_no_mostro(e),
           repetida_en_mazo(d),
           atributo_invalido(b, tiempo),
           copias_invalidas(a, 4),
           nivel_invalido(a, 0),
           poder_invalido(b, 120),
           poder_invalido(c, -50) ].

test(repetida_aparece_una_vez,
     [setup(usar_hechos([ mostro(a, 5, luz, 100),
                          en_mazo(a, 1), en_mazo(a, 1), en_mazo(a, 1) ]))]) :-
    errores_mazo(E),
    E == [repetida_en_mazo(a)].

test(mazo_invalido_publico, [setup(cargar_mazo('mazos/invalido_validacion.pl'))]) :-
    errores_mazo(E),
    length(E, 9),
    \+ mazo_valido.

:- end_tests(validacion_propia).

% --- Archivo de mazo ---------------------------------------------------------

:- begin_tests(archivo_propio).

test(ida_y_vuelta_exacta, [setup(cargar_propio)]) :-
    base_actual(B1),
    tmp_file(mazo, F),
    guardar_mazo(F),
    usar_hechos([]),
    cargar_mazo(F),
    base_actual(B2),
    B1 == B2.

test(ida_y_vuelta_con_invalidos_y_comillas,
     [setup(usar_hechos([ mostro('Semilla de aflicción', 13, tiempo, 75),
                          conjuro('it''s'),
                          en_mazo('Semilla de aflicción', 4),
                          en_mazo('it''s', 0),
                          en_mano('it''s') ]))]) :-
    base_actual(B1),
    tmp_file(mazo, F),
    guardar_mazo(F),
    cargar_mazo(F),
    base_actual(B2),
    B1 == B2.

test(cargar_borra_lo_anterior, [setup(mazo_enunciado)]) :-
    cargar_propio,
    \+ mostro(uno, _, _, _),
    \+ en_mano(uno).

:- end_tests(archivo_propio).

% --- Consultas ---------------------------------------------------------------

:- begin_tests(consultas_propias, [setup(cargar_propio)]).

test(precedencia_operadores) :-
    X = (no a y b o c),
    X == ((no(a) y b) o c).

test(y_asocia_a_la_derecha) :-
    X = (a y b y c),
    X == (a y (b y c)).

test(cartas_no_mas_fuerte_que_y) :-
    cartas(no atributo = oscuridad y nivel = 7, L),
    L == [llorona, sayona].

test(cartas_o_y) :-
    cartas(nivel = 2 o nivel = 7 y atributo = luz, L),
    L == [enano_del_avila, llorona].

test(cartas_comparacion_sin_sentido) :-
    cartas(atributo > luz, L),
    L == [].

test(cartas_diferente_y_orden) :-
    cartas(atributo \= oscuridad y poder >= 2400, L),
    L == [jinete_sin_cabeza, maria_lionza, tirano_aguirre].

test(leer_puentes_y_cadena) :-
    leer_consulta("puentes de silbon a sayona", Q1),
    Q1 == puentes(silbon, sayona),
    leer_consulta("cadena de enano_del_avila a maria_lionza", Q2),
    Q2 == cadena(enano_del_avila, maria_lionza).

test(leer_precedencia_completa) :-
    leer_consulta("cartas con no nivel 7 y atributo luz o poder menor que 1000", Q),
    Q == cartas(((no nivel = 7) y atributo = luz) o poder < 1000).

test(leer_doble_negacion) :-
    leer_consulta("cartas con no no nivel 7", Q),
    Q == cartas(no no nivel = 7).

test(leer_mayusculas_tildes_espacios) :-
    leer_consulta("  CUÁNTAS   Cartas con ATRIBUTO luz  o atributo agua ", Q),
    Q == cuantas(atributo = luz o atributo = agua).

test(leer_resultado_sirve_para_cartas) :-
    leer_consulta("cartas con nivel mayor que 6 y no atributo oscuridad", cartas(C)),
    cartas(C, L),
    L == [llorona, maria_lionza, sayona, tirano_aguirre].

test(leer_incompleta, fail) :-
    leer_consulta("cartas con nivel mayor que", _).

test(leer_operador_colgante, fail) :-
    leer_consulta("cartas con nivel 7 y", _).

:- end_tests(consultas_propias).
