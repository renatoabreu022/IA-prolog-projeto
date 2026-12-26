:- consult('base.pl').

:- op(900, xfy, '::').
:- dynamic (::)/2.
:- multifile (::)/2.
:- discontiguous (::)/2.

testar([]).
testar([R|LR]) :-
    call(R),
    testar(LR).

validar_insercao(Termo) :-
    solucoes(Inv, (+Termo :: Inv), Lista),
    testar(Lista).

validar_remocao(Termo) :-
    solucoes(Inv, (-Termo :: Inv), Lista),
    testar(Lista).