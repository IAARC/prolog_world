:- encoding(utf8).

% =============================================================================
% Consultas: condiciones como términos (cartas/2) y en español (leer_consulta/2)
% Los operadores no/y/o se declaran en mundo_chiquito.pl antes de cargar este
% archivo.
% =============================================================================

% -----------------------------------------------------------------------------
% (a) Condiciones como términos
% -----------------------------------------------------------------------------

% cartas(+Cond, -L)
% L es la lista ordenada (sin repetidos) de los mostros del catálogo que
% cumplen Cond.
cartas(Cond, L) :-
    findall(N,
        ( nombre_mostro(N),
          cumple(N, Cond)
        ),
        L0),
    sort(L0, L).

% cumple(+N, +Cond)
% Intérprete de condiciones. N siempre llega ligado, por eso la negación
% (\+) es segura: solo pregunta si ESTE mostro cumple la condición.
cumple(N, A y B) :-
    cumple(N, A),
    cumple(N, B).
cumple(N, A o B) :-
    (   cumple(N, A)
    ;   cumple(N, B)
    ).
cumple(N, no A) :-
    \+ cumple(N, A).
cumple(N, Cond) :-
    Cond =.. [Op, Car, Valor],
    comparador(Op),
    valor_de(Car, N, V),
    comparar(Op, V, Valor).

comparador(=).
comparador(\=).
comparador(<).
comparador(>).
comparador(=<).
comparador(>=).

% valor_de(+Car, +N, -V): V es el valor de la característica Car del mostro N.
valor_de(nivel, N, V)    :- mostro(N, V, _, _).
valor_de(atributo, N, V) :- mostro(N, _, V, _).
valor_de(poder, N, V)    :- mostro(N, _, _, V).

% comparar(+Op, +V, +Valor)
% = y \= comparan términos (sirven para números y átomos). Los órdenes
% (<, >, =<, >=) solo tienen sentido entre números: con átomos, como en
% atributo > luz, la comparación simplemente no se cumple (no lanza error).
comparar(=, V, Valor)  :- V == Valor.
comparar(\=, V, Valor) :- V \== Valor.
comparar(Op, V, Valor) :-
    orden(Op),
    number(V),
    number(Valor),
    call(Op, V, Valor).

orden(<).
orden(>).
orden(=<).
orden(>=).

% -----------------------------------------------------------------------------
% (b) Consultas en español
% -----------------------------------------------------------------------------

% leer_consulta(+Texto, -Consulta)
% Pasa Texto a minúsculas, lo separa en palabras (ignorando espacios extra)
% y reconoce la lista de tokens con la DCG consulta//1.
leer_consulta(Texto, Consulta) :-
    tokens(Texto, Tokens),
    once(phrase(consulta(Consulta), Tokens)).

% tokens(+Texto, -Tokens): lista de números y átomos en minúscula.
tokens(Texto, Tokens) :-
    string_lower(Texto, Minus),
    split_string(Minus, " \t\n\r", " \t\n\r", Partes0),
    exclude(==(""), Partes0, Partes),
    maplist(token, Partes, Tokens).

token(Parte, Token) :-
    (   number_string(N, Parte)
    ->  Token = N
    ;   atom_string(Token, Parte)
    ).

% --- Gramática -----------------------------------------------------------------

consulta(ternas(M))        --> [ternas, con], nombre(M).
consulta(puentes(M, B))    --> [puentes, de], nombre(M), [a], nombre(B).
consulta(cadena(X, Y))     --> [cadena, de], nombre(X), [a], nombre(Y).
consulta(cartas(Cond))     --> [cartas, con], condicion(Cond).
consulta(cuantas(Cond))    --> cuantas, [cartas, con], condicion(Cond).

cuantas --> [cuantas].
cuantas --> ['cuántas'].

% Precedencia: o (960) < y (950) < no (900), de menos a más fuerte. Cada nivel
% de la gramática reconoce una secuencia del nivel siguiente. Para evitar la
% recursión por la izquierda (disyuncion --> disyuncion, [o], ...) que haría
% ciclar a la DCG, se reconoce primero el operando y luego el "resto"; la
% recursión queda a la derecha, que es justo la asociatividad xfy.
condicion(C) --> disyuncion(C).

disyuncion(C) --> conjuncion(A), resto_disyuncion(A, C).

resto_disyuncion(A, A o B) --> [o], disyuncion(B).
resto_disyuncion(A, A)     --> [].

conjuncion(C) --> negacion(A), resto_conjuncion(A, C).

resto_conjuncion(A, A y B) --> [y], conjuncion(B).
resto_conjuncion(A, A)     --> [].

negacion(no C) --> [no], negacion(C).
negacion(C)    --> simple(C).

simple(Car > V) --> caracteristica(Car), [mayor, que], valor(V).
simple(Car < V) --> caracteristica(Car), [menor, que], valor(V).
simple(Car = V) --> caracteristica(Car), valor(V).

caracteristica(C) --> [C], { memberchk(C, [nivel, atributo, poder]) }.

valor(V) --> [V], { number(V) }.
valor(V) --> [V], { atom(V), \+ reservada(V) }.

nombre(N) --> [N], { atom(N), \+ reservada(N) }.

% Palabras de la gramática que no pueden ser un valor ni un nombre.
reservada(P) :-
    memberchk(P, [y, o, no, mayor, menor, que, con, de, a,
                  nivel, atributo, poder]).
