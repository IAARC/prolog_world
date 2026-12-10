:- encoding(utf8).

% compatibles(?A, ?B)
% Verdadero si los mostros A y B del catálogo son distintos y comparten
% exactamente una característica entre nivel, atributo y poder.
compatibles(A, B) :-
    mostro(A, NivA, AtrA, PodA),
    mostro(B, NivB, AtrB, PodB),
    A \= B,
    comparte_una_caracteristica(NivA, AtrA, PodA, NivB, AtrB, PodB).

comparte_una_caracteristica(Niv, AtrA, PodA, Niv, AtrB, PodB) :-
    AtrA \= AtrB,
    PodA \= PodB.
comparte_una_caracteristica(NivA, Atr, PodA, NivB, Atr, PodB) :-
    NivA \= NivB,
    PodA \= PodB.
comparte_una_caracteristica(NivA, AtrA, Pod, NivB, AtrB, Pod) :-
    NivA \= NivB,
    AtrA \= AtrB.

% en_mazo_activo(?Nombre)
% Verdadero si Nombre tiene al menos una copia en el mazo.
en_mazo_activo(Nombre) :-
    en_mazo(Nombre, Copias),
    integer(Copias),
    Copias >= 1.

% terna(?M, ?P, ?B)
% Verdadero si (M, P, B) es una jugada válida de Mundo Chiquito:
% M es un mostro en la mano, P es un mostro en el mazo compatible con M,
% y B es un mostro en el mazo compatible con P.
terna(M, P, B) :-
    en_mano(M),
    compatibles(M, P),
    en_mazo_activo(P),
    compatibles(P, B),
    en_mazo_activo(B).

mundo_chiquito :-
    findall(Linea,
        ( terna(M, P, B),
          format(string(Linea), '~w ~w ~w', [M, P, B])
        ),
        Lineas0),
    sort(Lineas0, Lineas),
    forall(member(Linea, Lineas), writeln(Linea)).

puentes(M, B, Ps) :-
    findall(P,
        ( en_mazo_activo(P),
          compatibles(M, P),
          compatibles(P, B)
        ),
        Ps0),
    sort(Ps0, Ps).
