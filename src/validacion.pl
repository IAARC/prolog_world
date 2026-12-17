:- encoding(utf8).

% =============================================================================
% Validación del catálogo, el mazo y la mano
% =============================================================================

% errores_mazo(-Es)
% Es es la lista ordenada (sort/2, sin repetidos) de todos los errores.
% findall/3 recorre todas las soluciones de error/1 (cada cláusula es un tipo
% de error); sort/2 elimina los repetidos que aparecen cuando el mismo error
% se deriva varias veces (p. ej. tres hechos en_mazo(mami, _) dan tres veces
% repetida_en_mazo(mami)).
errores_mazo(Es) :-
    findall(E, error(E), Es0),
    sort(Es0, Es).

% mazo_valido
% Tiene éxito si no hay ningún error.
mazo_valido :-
    errores_mazo([]).

% error(-E)
% Cada \+ se usa solo con sus variables ya ligadas por un hecho anterior
% (negación segura): \+ nunca liga variables, así que con variables libres
% respondería "no existe ninguna carta" en vez de "esta carta no existe".

error(copias_invalidas(N, K)) :-
    en_mazo(N, K),
    \+ copias_validas(K).

error(repetida_en_mazo(N)) :-
    en_mazo(N, _),
    aggregate_all(count, en_mazo(N, _), C),
    C >= 2.

error(desconocida(N)) :-
    ( en_mazo(N, _) ; en_mano(N) ),
    \+ en_catalogo(N).

error(mano_no_mostro(N)) :-
    en_mano(N),
    conjuro(N).

error(duplicada(N)) :-
    en_catalogo(N),
    aggregate_all(count, definicion(N), C),
    C >= 2.

error(nivel_invalido(N, V)) :-
    mostro(N, V, _, _),
    \+ nivel_valido(V).

error(poder_invalido(N, V)) :-
    mostro(N, _, _, V),
    \+ poder_valido(V).

error(atributo_invalido(N, V)) :-
    mostro(N, _, V, _),
    \+ atributo_valido(V).

% --- Auxiliares -------------------------------------------------------------

en_catalogo(N) :- mostro(N, _, _, _).
en_catalogo(N) :- conjuro(N).

% definicion(?N): una solución por cada hecho del catálogo que define N.
definicion(N) :- mostro(N, _, _, _).
definicion(N) :- conjuro(N).

copias_validas(K) :-
    integer(K),
    between(1, 3, K).

nivel_valido(V) :-
    integer(V),
    between(1, 12, V).

poder_valido(V) :-
    integer(V),
    V >= 0,
    V mod 50 =:= 0.

atributo_valido(V) :-
    atom(V),
    memberchk(V, [agua, fuego, viento, tierra, luz, oscuridad, divino]).
