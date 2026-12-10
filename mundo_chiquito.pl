:- encoding(utf8).
:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

% cargar_mazo(+Archivo)
% Borra el catálogo, el mazo y la mano actuales y carga todos los hechos
% presentes en Archivo en codificación UTF-8
cargar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, read, Stream, [encoding(utf8)]),
        (
            limpiar_base,
            cargar_terminos(Stream)
        ),
        close(Stream)
    ).

limpiar_base :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)).

cargar_terminos(Stream) :-
    read(Stream, Termino),
    procesar_termino(Termino, Stream).

procesar_termino(end_of_file, _) :-
    !.
procesar_termino(Termino, Stream) :-
    Termino \== end_of_file,
    assertz(Termino),
    cargar_terminos(Stream).

% guardar_mazo(+Archivo)
% Escribe el catálogo, el mazo y la mano actuales en Archivo como hechos Prolog,
% uno por línea terminado en punto, usando writeq/2 para preservar comillas y
% caracteres UTF-8 en el ciclo ida y vuelta (Decisión 1.3 - Opción A).
guardar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, write, Stream, [encoding(utf8)]),
        escribir_base(Stream),
        close(Stream)
    ).

escribir_base(Stream) :-
    forall(mostro(N, Niv, Atr, Pod), escribir_hecho(Stream, mostro(N, Niv, Atr, Pod))),
    forall(conjuro(N),               escribir_hecho(Stream, conjuro(N))),
    forall(en_mazo(N, K),            escribir_hecho(Stream, en_mazo(N, K))),
    forall(en_mano(N),               escribir_hecho(Stream, en_mano(N))).

escribir_hecho(Stream, Hecho) :-
    writeq(Stream, Hecho),
    write(Stream, '.\n').
