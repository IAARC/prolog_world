:- encoding(utf8).

:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

% Componentes cargados
:- ensure_loaded('src/es').
:- ensure_loaded('src/nucleo').

% Próximas fases:
% :- ensure_loaded('src/busqueda').
% :- ensure_loaded('src/validacion').
% :- ensure_loaded('src/consultas').
