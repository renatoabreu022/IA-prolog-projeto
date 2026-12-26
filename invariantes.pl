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

evolucao(Termo) :-
    assertz(Termo),
    (validar_insercao(Termo) ->  true;
    retract(Termo), !, fail).


% Invariantes de Inserção para Utentes 
% utente(IdUt, Nome, DataNasc, Sexo, Contacto, Peso_kg, Altura_m, HistFam)

% Invariante que não aceita a inserçaõ de um utente já registado:
% clause/2 lê as exceções sem as executar (evita erros) e nonvar(X) garante que o Id está definido, ignorando as exceções dos nulos incertos.
+utente(Id,_,_,_,_,_,_,_) :: (solucoes(Id, utente(Id,_,_,_,_,_,_,_), S1), comprimento(S1,1),
solucoes(X, (clause(excecao(utente(X,_,_,_,_,_,_,_)), _),nonvar(X),X == Id ), S2), comprimento(S2,0)).

% Invariante que não aceita a inserção de um utente se existir conhecimento negativo explicito para esse Id
+utente(Id,_,_,_,_,_,_,_) :: nao(clause(-utente(Id,_,_,_,_,_,_,_), true)).

% Invariante que não aceita a inserção de sexo que não seja 'f': feminimo, 'm': masculino, 'o': outro.
% o member(Elemento, Lista) serve para verificar se o Elemento está na Lista.
% atom(S) garante que S é um átomo (texto, não número) antes de 
% o sub_atom verificar se começa por '&' (incerto) ou '@' (interdito); sem isto, um número daria erro.
+utente(_,_,_,S,_,_,_,_) :: (member(S, ['f','m','o'])); 
(atom(S), (sub_atom(S, 0, 1, _, '&') ; sub_atom(S, 0, 1, _, '@'))).

% Invariante que não aceita a inserção de utentes com valores incoerentes para data de nascimento.
% acessa a data de hoje com get_time e não permite datas impossíveis nem futuras.

    % Predicado auxiliar 
    data_valida(date(Y,M,D)) :-
        integer(Y), integer(M), integer(D), Y >= 1900,
        date_time_stamp(date(Y,M,D,0,0,0,0,-,-), S),
        stamp_date_time(S, date(Y,M,D,_,_,_,_,_,_), 'UTC'),
        get_time(Hoje), S =< Hoje.

+utente(_,_,D,_,_,_,_,_) :: (data_valida(D); (atom(D), (sub_atom(D,0,1,_,'&') ; sub_atom(D,0,1,_,'@')))).

% Invariante que não aceita a inserção de utentes com valores incoerentes de peso.

    % Predicado auxiliar
    peso_registado(M) :-
    clause(excecao(utente(_,_,_,_,_,_,_,_)), Corpo),
    Corpo = utente(_,_,_,_,_,X,_,_),
    X == M.
    
+utente(_,_,_,_,_,P,_,_) :: (number(P), P > 0, P < 800; peso_registado(P)).

% Invariante que não aceita a inserção de utentes com valores incoerentes de altura.
    % Predicado auxiliar
    altura_registada(M) :-
    clause(excecao(utente(_,_,_,_,_,_,_,_)), Corpo),
    Corpo = utente(_,_,_,_,_,_,X,_),
    X == M.

+utente(_,_,_,_,_,_,A,_) :: (number(A), A > 0, A < 3; altura_registada(A)).

% Invariante que não aceita a inserção de utentes com contacto telefónico fora do padrão de 9 dígitos em Portugal
    % Predicado auxiliar
    contacto_registado(M) :- clause(excecao(utente(_,_,_,_,_,_,_,_)), Corpo),
    Corpo = utente(_,_,_,_,X,_,_,_),
    X == M.

+utente(_,_,_,_,C,_,_,_) :: (integer(C), C =< 999999999, C >= 100000000; contacto_registado(C)).

% Invariante que não aceita a inserção um novo fact positivo para substuir um utente que tenha um campo marcado como interdito.
    % Predicados auxiliares
    % verifica se algum dos campos (exceto Id) e um valor nulo/interdito
    campo_interdito(N, D, S, C, P, A, H):-
        member(X, [N, D, S, C, P, A, H]),
        nulo(X), !.

    % verifica se ja existe algum registo anterior para o mesmo Id com campo interdito
    utente_anterior_interdito(Id) :-
        solucoes(utente(Id, N, D, S, C, P, A, H),
        utente(Id, N, D, S, C, P, A, H), L),
        comprimento(L,N),
        N > 1,
        member(utente(Id, N, D, S, C, P, A, H), L),
        campo_interdito(N, D, S, C, P, A, H), !.

+utente(Id, _, _, _, _, _, _, _) :: nao(utente_anterior_interdito(Id)).   

% Invariantes de Inserção para Classificação Glicémica 
% classificacao(IdCg, Classificacao, Tipo, GlicInf, GlicSup)

% Invariante que não aceita a inserção de classificações com o mesmo Id
+classificacao(IdCg,_,_,_,_) :: ((solucoes(IdCg, classificacao(IdCg,_,_,_,_), S1), comprimento(S1,1),
    solucoes(X, (clause(excecao(classificacao(X,_,_,_,_)), _),nonvar(X),X == IdCg), S2), comprimento(S2,0)).)

% Invariante que não aceita a inserção de valores GlicInf superior a GlicSup
    % Predicados auxiliares
    inf_registado(M) :-
        clause(excecao(classificacao(_,_,_,_,_)), Corpo),
        Corpo = classificacao(_,_,_,X,_),
        X == M.
    
    sup_registado(M) :-
        clause(excecao(classificacao(_,_,_,_,_)), Corpo),
        Corpo = classificacao(_,_,_,_,X),
        X == M.
    
+classificacao(_,_,_,I,S) :: ((number(I);inf_registado(I)),
    (number(S);sup_registado(S)),
    ((number(I),number(S)) -> S > I ; true)).

% Invariante que não aceita o cruzamento de intervalos
+classificacao(_,_,Tipo,Inf,Sup) :: (solucoes(ID2,(classificacao(ID2,_,Tipo,Inf2,Sup2),number(Inf),number(Sup2),number(Inf2),number(Sup), Inf < Sup2, Inf2 < Sup),S),comprimento(S,0)).

% Invariantes de Inserção para Medições
%mediçao(IdMed, Data, IdUt, Idade, Tipo, Glicemia, HbA1c)

% Predicados auxiliares

comeca_com(V, Prefixo) :-
    atom(V),
    atom_chars(V, [Prefixo|_]).

conflito_interdito([V0|_], [V|_]) :-
    valor_interdito(V0),
    V \== V0, !.
conflito_interdito([_|T0], [_|T]) :-
    conflito_interdito(T0, T).

%sem IDs repetidos --> não permitir duas medições com o mesmo 'IdMed'
% Predicado auxiliar
medicao_imprecisa(IdMed):-
    clause(excecao(medicao(M, _,_,_,_,_,_)),_), nonvar(M), M == IdMed.
    
+medicao(IdMed, _, _, _, _, _, _) ::(solucoes(IdMed, medicao(IdMed, _, _, _, _, _, _), L), comprimento(L, 1), nao(medicao_imprecisa(IdMed))).
% comprimento 1 pq evoluçao/1 ja inseriu a medicao antes de validar

%utente tem de existir --> nao permite registar uma medicao para um IdUt que não exista na tabela
%Predicado auxiliar
utente_impreciso(IdUt):-
    clause(excecao(utente(U, _, _, _, _, _, _, _ )), _), nonvar(U), U == IdUt.  
utente_existe(IdUt):-
    utente(IdUt, _, _, _, _, _, _, _),!.
utente_existe(IdUt):-
    utente_impreciso(IdUt),!.
 
+medicao(_, _, IdUt, _, _, _, _) ::
    utente_existe(IdUt).

% Sem contradição com conhecimento negativo: não permitir inserir uma medição se existir um `-medicao` explícito a dizer que ela não ocorreu.
+medicao(IdMed, D, IdUt, I, T, G, H) :: nao(clause(-medicao(IdMed, D, IdUt, I, T, G, H), true)).

% Tipo de medição válido (quando conhecido)
%Predicado auxiliar
valor_incerto(V)   :- comeca_com(V, '&').
valor_interdito(V) :- nonvar(V), ( nulo(V) ; comeca_com(V, '@') ).
valor_nulo(V)      :- valor_incerto(V) ; valor_interdito(V).

+medicao(_, _, _, _, Tipo, _, _) :: ( valor_nulo(Tipo) ; ( atom(Tipo), (Tipo == jejum ; Tipo == pos_prandial ; Tipo == aleatoria))).

    
%Valores clínicos coerentes (quando conhecidos)
+medicao(_, _, _, Idade, _, _, _) :: (valor_nulo(Idade) ; ( number(Idade), Idade >= 0, Idade =< 126 )).
+medicao(_, _, _, _, _, Glicemia, _) :: (valor_nulo(Glicemia) ; ( number(Glicemia), Glicemia > 0, Glicemia < 1000 )).
+medicao(_, _, _, _, _, _, HbA1c) :: (valor_nulo(HbA1c) ; ( number(HbA1c), HbA1c > 0, HbA1c < 25 )).

% data coerente (valida, nao futura e nao anterior ao nascimento)
%Predicado auxiliar
data_nao_posterior(date(A1, M1, D1), date(A2, M2, D2)) :-
    A1 * 10000 + M1 * 100 + D1 =< A2 * 10000 + M2 * 100 + D2.

data_nasc_utente(IdUt, DataNasc) :-
    utente(IdUt, _, DataNasc, _, _, _, _, _), !.
data_nasc_utente(IdUt, DataNasc) :-
    clause(excecao(utente(U, _, DataNasc, _, _, _, _, _)), _), nonvar(U), U == IdUt, !.

+medicao(_, Data, IdUt, _, _, _, _) :: ( valor_nulo(Data) ; ( data_valida(Data), ( data_nasc_utente(IdUt, DataNasc), data_valida(DataNasc) -> data_nao_posterior(DataNasc, Data) ; true))).

% conhecimento negativo e excecoes 
% Nao negar algo que ja e verdadeiro ou possivel (excecao)
+(-utente(IdUt, A, B, C, D, E, F, G)) :: (nao(utente(IdUt, A, B, C, D, E, F, G)), nao(excecao(utente(IdUt, A, B, C, D, E, F, G)))).
+(-medicao(IdMed, D, IdUt, I, T, G, H)) :: (nao(medicao(IdMed, D, IdUt, I, T, G, H)), nao(excecao(medicao(IdMed, D, IdUt, I, T, G, H)))).
+(-classificacao(IdCg, Cl, T, Inf, Sup)) :: (nao(classificacao(IdCg, Cl, T, Inf, Sup)), nao(excecao(classificacao(IdCg, Cl, T, Inf, Sup)))).
    
%Nao contradizer valores interditos ('@' / nulo/1) com factos positivos

+utente(IdUt, A, B, C, D, E, F, G) :: (solucoes(IdUt, ( utente(IdUt, A0, B0, C0, D0, E0, F0, G0), conflito_interdito([A0,B0,C0,D0,E0,F0,G0], [A,B,C,D,E,F,G]) ), L), comprimento(L, 0)).
+medicao(IdMed, D, IdUt, I, T, G, H) :: (solucoes(IdMed, ( medicao(IdMed, D0, IdUt0, I0, T0, G0, H0), conflito_interdito([D0,IdUt0,I0,T0,G0,H0], [D,IdUt,I,T,G,H]) ), L), comprimento(L, 0)).
+classificacao(IdCg, Cl, T, Inf, Sup) :: (solucoes(IdCg, ( classificacao(IdCg, Cl0, T0, Inf0, Sup0), conflito_interdito([Cl0,T0,Inf0,Sup0], [Cl,T,Inf,Sup]) ), L), comprimento(L, 0)).

% Nao contradizer valores interditos atraves de excecao/1

+excecao(utente(IdUt, A, B, C, D, E, F, G)) :: (solucoes(IdUt, ( utente(IdUt, A0, B0, C0, D0, E0, F0, G0), conflito_interdito([A0,B0,C0,D0,E0,F0,G0], [A,B,C,D,E,F,G]) ), L), comprimento(L, 0)).
+excecao(medicao(IdMed, D, IdUt, I, T, G, H)) :: (solucoes(IdMed, ( medicao(IdMed, D0, IdUt0, I0, T0, G0, H0), conflito_interdito([D0,IdUt0,I0,T0,G0,H0], [D,IdUt,I,T,G,H]) ), L), comprimento(L, 0)).
+excecao(classificacao(IdCg, Cl, T, Inf, Sup)) :: (solucoes(IdCg, ( classificacao(IdCg, Cl0, T0, Inf0, Sup0), conflito_interdito([Cl0,T0,Inf0,Sup0], [Cl,T,Inf,Sup]) ), L), comprimento(L, 0)).


% Invariantes de Remoção para Utentes

% Só remove o utente se não houver medições a ele associadas (não deixar medições "orfãs")
-utente(ID,_,_,_,_,_,_,_) :: (solucoes(IDM,medicao(IDM,_,ID,_,_,_,_),S1),comprimento(S1,0);solucoes(IDM,excecao(medicao(IDM,_,ID,_,_,_,_)),S1),comprimento(S1,0)).

% Só remove um utente caso nenhum dos seus campos seja interdito
-utente(ID,N,D,S,C,P,A,H) :: (nao(nulo(ID)),nao(nulo(N)),nao(nulo(D)),nao(nulo(S)),nao(nulo(C)),nao(nulo(P)),nao(nulo(A)),nao(nulo(H))).

% Só remove utentes que de facto existem
-utente(ID,_,_,_,_,_,_,_) :: (utente(ID,_,_,_,_,_,_,_);excecao(utente(ID,_,_,_,_,_,_,_))).

% Invariantes de Remoção para Medições

% Só remove a medição caso ela exista
-medicao(IDM,_,_,_,_,_,_) :: (medicao(IDM,_,_,_,_,_,_);excecao(medicao(IDM,_,_,_,_,_,_))).

% Só remove uma medição caso nenhum dos seus atributos seja interdito
-medicao(IDM,D,ID,I,T,GLI,HEMO) :: (nao(nulo(IDM)),nao(nulo(D)),nao(nulo(ID)),nao(nulo(I)),nao(nulo(T)),nao(nulo(GLI)),nao(nulo(HEMO))).


% Não deixar medições sem classificação possível
% Reutiliza a lógica base de classificacao/5 e só bloqueia se não sobrar
% outra regra do mesmo tipo a cobrir aquela glicemia.
-classificacao(IdCg, _, Tipo, Inf, Sup) ::

        medicao(_, _, _, _, Tipo, Glic, _),
        number(Glic),
        Glic >= Inf, Glic < Sup,
        \+ (
            classificacao(Id2, _, Tipo, Inf2, Sup2),
            Id2 \== IdCg,
            number(Inf2), number(Sup2),
            Glic >= Inf2, Glic < Sup2
        )
    )).

% 3.2 Manter a tabela completa (evita deixar um buraco contíguo simples)
% Se existirem outras regras numéricas do mesmo Tipo, exige que o intervalo
% removido encoste noutro intervalo existente (evitando apagar uma faixa do meio).
-cificacao(IdCg, _, Tipo, Inf, Sup) ::
    ( \+ (number(Inf), number(Sup)) ->
 removido encoste noutro intervalo existente (evitando apagar uma faixa do meio).    ;
        solucoes(I, (classificacao(Id, _, Tipo, I, _), Id \== IdCg, number(I)), Infs),
        solucoes(S, (classificacao(Id, _, Tipo, _, S), Id \== IdCg, number(S)), Sups),
        ( (Infs == [], Sups == []) -> true
        ; member(Inf, Sups)
        ; member(Sup, Infs)
        )
    ).

%% ===========================================================
%% 4. 
% Auxiliares reutilizáveis para nulos incertos ('&') e interditos ('@')
lista_tem_incerto(Campos) :-
    member(X, Campos),
  lor_incerto(X).

lista_tem_interdito(Campos) :-
    member(X, Campos),
    valor_interdito(X).

% Substituição segura de um registo incerto pelo facto completo:
% 1) confirma que há marcador '&' e não há '@' / nulo/1;
% 2) guarda o estado anterior para repor se evolucao/1 falhar;
% 3) remove o registo e as respetivas excecao/1 antes de evoluir    ( evolucao(NovoFacto) ->
        true
    ;
        assertz(FactoAnt),
        maplist(assertz, ExcsAnt),
        fail
    ).

substituir_utente_incerto(IdUt, NovoFacto) :-
    NovoFacto = utente(IdUt, _, _, _, _, _, _, _),
    utente(IdUt, N, D, S, C, P, A, H),
    Campos = [IdUt, N, D, S, C, P, A, H],
    lista_tem_incerto(Campos),
    \+ lista_tem_interdito(Campos),
    solucoes(
        excecao(utente(IdUt, N2, D2, S2, C2, P2, A2, H2)),
        clause(excecao(utente(IdUt, N2, D2, S2, C2, P2, A2, H2)), _),
        Excs
    ),
    substituir_incerto(utente(IdUt, _, _, _, _, _, _, _), Excs, NovoFacto).

substituir_medicao_incerto(IdMed, NovoFacto) :-
    NovoFacto = medicao(IdMed, _, _, _, _, _, _),
    medicao(IdMed, D, U, I, T, G, H),
    Campos = [IdMed, D, U, I, T, G, H],
    lista_tem_incerto(Campos),
    \+ lista_tem_interdito(Campos),
    solucoes(
        excecao(medicao(IdMed, D2, U2, I2, T2, G2, H2)),
        clause(excecao(medicao(IdMed, D2, U2, I2, T2, G2, H2)), _),
        Excs
    ),
    substituir_incerto(medicao(IdMed, _, _, _, _, _, _), Excs, NovoFacto).