:- encoding(utf8).

% =============================================================================
% Búsqueda en anchura: cadena_minima/3
% =============================================================================

% cadena_minima(?X, ?Y, -Cadena)
% Cadena es una lista de mostros del catálogo que empieza en X, termina en Y,
% en la que cada par consecutivo es compatible y que tiene la menor longitud
% posible. cadena_minima(X, X, [X]). Falla si no hay camino.
%
% Frontera: cola FIFO de caminos guardados al revés ([Actual | ...| X]), así
% extender un camino es O(1). Un mostro se marca como visitado cuando entra a
% la cola, no cuando sale: ningún nodo se encola dos veces, la cola tiene a lo
% sumo tantos caminos como mostros hay en el catálogo y la búsqueda termina
% siempre (aunque el grafo tenga ciclos o Y sea inalcanzable).
cadena_minima(X, Y, Cadena) :-
    nombre_mostro(X),
    nombre_mostro(Y),
    once(anchura([[X]], [X], Y, CaminoInv)),
    reverse(CaminoInv, Cadena).

% nombre_mostro(?N)
% N es el nombre de un mostro del catálogo (cada nombre una sola vez, aunque
% el catálogo lo defina dos veces).
% Si N ya viene dado basta con comprobarlo una vez (sin dejar choicepoints).
nombre_mostro(N) :-
    (   nonvar(N)
    ->  once(mostro(N, _, _, _))
    ;   setof(M, Niv^Atr^Pod^mostro(M, Niv, Atr, Pod), Ns),
        member(N, Ns)
    ).

% anchura(+Frontera, +Visitados, +Objetivo, -CaminoInv)
% Con la frontera vacía no hay cláusula que aplique: la búsqueda falla.
anchura([Camino | Cola], Visitados, Objetivo, Solucion) :-
    Camino = [Actual | _],
    (   Actual == Objetivo
    ->  Solucion = Camino
    ;   vecinos_nuevos(Actual, Visitados, Nuevos),
        extender(Nuevos, Camino, Extendidos),
        append(Cola, Extendidos, Cola1),
        append(Visitados, Nuevos, Visitados1),
        anchura(Cola1, Visitados1, Objetivo, Solucion)
    ).

% vecinos_nuevos(+Actual, +Visitados, -Nuevos)
% Mostros compatibles con Actual que todavía no se han visitado, ordenados y
% sin repetidos (para que el resultado sea determinista).
vecinos_nuevos(Actual, Visitados, Nuevos) :-
    findall(V,
        ( compatibles(Actual, V),
          \+ memberchk(V, Visitados)
        ),
        Vs),
    sort(Vs, Nuevos).

extender([], _, []).
extender([V | Vs], Camino, [[V | Camino] | Resto]) :-
    extender(Vs, Camino, Resto).
