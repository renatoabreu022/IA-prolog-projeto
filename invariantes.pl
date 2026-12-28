:- consult('base.pl').

:- op(900, xfy, '::').
:- dynamic (::)/2.
:- multifile (::)/2.
:- discontiguous (::)/2.

testar([]).
testar([R|LR]) :-
    call(R),
    testar(LR).

termo_invariante((Cabeca :- _), Cabeca) :- !.
termo_invariante(Termo, Termo).

validar_insercao(Termo) :-
    termo_invariante(Termo, Chave),
    solucoes(Inv, (+Chave :: Inv), Lista),
    testar(Lista).

validar_remocao(Termo) :-
    termo_invariante(Termo, Chave),
    solucoes(Inv, (-Chave :: Inv), Lista),
    testar(Lista).

evolucao(Termo) :-
    assertz(Termo),
    (validar_insercao(Termo)
    ->  true
    ;retract_termo(Termo), !, fail).

involucao(Termo) :-
    validar_remocao(Termo),
    retract_termo(Termo).

retract_termo((Cabeca :- Corpo)) :- !,
    retract((Cabeca :- Corpo)).
retract_termo(Termo) :-
    retract(Termo).


% Invariantes de Inserção para Utentes 
% utente(IdUt, Nome, DataNasc, Sexo, Contacto, Peso_kg, Altura_m, HistFam)

% Invariante que não aceita a inserção de um utente já registado:
% clause/2 lê as exceções sem as executar (evita erros) e nonvar(X) garante que o Id está definido, ignorando as exceções dos nulos incertos.
+utente(Id,_,_,_,_,_,_,_) :: (solucoes(Id, utente(Id,_,_,_,_,_,_,_), S1), comprimento(S1,1),
solucoes(X, (clause(excecao(utente(X,_,_,_,_,_,_,_)), _),nonvar(X),X == Id ), S2), comprimento(S2,0)).

% Invariante que não aceita a inserção de um utente se existir conhecimento negativo explicito para esse Id
+utente(Id,_,_,_,_,_,_,_) :: nao(clause(-utente(Id,_,_,_,_,_,_,_), true)).

% Invariante que não aceita a inserção de sexo que não seja 'f': feminino, 'm': masculino, 'o': outro.
% o member(Elemento, Lista) serve para verificar se o Elemento está na Lista.
% atom(S) garante que S é um átomo (texto, não número) antes de 
% o sub_atom verificar se começa por '&' (incerto) ou '@' (interdito); sem isto, um número daria erro.
+utente(_,_,_,S,_,_,_,_) :: (member(S, ['f','m','o'])
    ;(atom(S), (sub_atom(S, 0, 1, _, '&') ; sub_atom(S, 0, 1, _, '@')))).

% Invariante que não aceita a inserção de utentes com valores incoerentes para data de nascimento.
% acessa a data de hoje com get_time e não permite datas impossíveis nem futuras.

+utente(_,_,D,_,_,_,_,_) :: (data_valida(D); (atom(D), (sub_atom(D,0,1,_,'&') ; sub_atom(D,0,1,_,'@')))).

% Invariante que não aceita a inserção de utentes com valores incoerentes de peso.
    
+utente(_,_,_,_,_,P,_,_) :: (number(P), P > 0, P < 800; peso_registado(P)).

% Invariante que não aceita a inserção de utentes com valores incoerentes de altura.

+utente(_,_,_,_,_,_,A,_) :: (number(A), A > 0, A < 3; altura_registada(A)).

% Invariante que não aceita a inserção de utentes com contacto telefónico fora do padrão de 9 dígitos em Portugal

+utente(_,_,_,_,C,_,_,_) :: (integer(C), C =< 999999999, C >= 100000000; contacto_registado(C)).

% Invariante que não aceita a inserção um novo fact positivo para substuir um utente que tenha um campo marcado como interdito.

+utente(Id, _, _, _, _, _, _, _) :: nao(utente_anterior_interdito(Id)).   

% Invariantes de Inserção para Classificação Glicémica 
% classificacao(IdCg, Classificacao, Tipo, GlicInf, GlicSup)

% Invariante que não aceita a inserção de classificações com o mesmo Id
+classificacao(IdCg,_,_,_,_) :: (solucoes(IdCg, classificacao(IdCg,_,_,_,_), S1), comprimento(S1,1),
    solucoes(X, (clause(excecao(classificacao(X,_,_,_,_)), _),nonvar(X),X == IdCg), S2), comprimento(S2,0)).

% Invariante que não aceita a inserção de valores GlicInf superior a GlicSup
        
+classificacao(_,_,_,I,S) :: ((number(I);inf_registado(I)),
    (number(S);sup_registado(S)),
    ((number(I),number(S)) -> S > I ; true)).

% Invariante que não aceita o cruzamento de intervalos
+classificacao(ID,_,Tipo,Inf,Sup) :: (solucoes(ID2,(classificacao(ID2,_,Tipo,Inf2,Sup2),number(Inf),number(Sup2),number(Inf2),number(Sup), Inf < Sup2, Inf2 < Sup, ID2 \== ID),S),comprimento(S,0)).

% Invariantes de Inserção para Medições
%mediçao(IdMed, Data, IdUt, Idade, Tipo, Glicemia, HbA1c)

%sem IDs repetidos --> não permitir duas medições com o mesmo 'IdMed'
    
+medicao(IdMed, _, _, _, _, _, _) ::(solucoes(IdMed, medicao(IdMed, _, _, _, _, _, _), L), 
comprimento(L, 1), nao(medicao_imprecisa(IdMed))).
% comprimento 1 pq evoluçao/1 ja inseriu a medicao antes de validar

%utente tem de existir --> nao permite registar uma medicao para um IdUt que não exista na tabela

+medicao(_, _, IdUt, _, _, _, _) :: utente_existe(IdUt).

% Sem contradição com conhecimento negativo: não permitir inserir uma medição se existir um `-medicao` explícito a dizer que ela não ocorreu.
+medicao(IdMed, D, IdUt, I, T, G, H) :: nao(clause(-medicao(IdMed, D, IdUt, I, T, G, H), true)).

% Tipo de medição válido (quando conhecido)

+medicao(_, _, _, _, Tipo, _, _) :: ( valor_nulo(Tipo) ; ( atom(Tipo), 
(Tipo == jejum ; Tipo == pos_prandial ; Tipo == aleatoria))).

    
%Valores clínicos coerentes (quando conhecidos)
+medicao(_, _, _, Idade, _, _, _) :: (valor_nulo(Idade) ; ( number(Idade), Idade >= 0, Idade =< 126 )).
+medicao(_, _, _, _, _, Glicemia, _) :: (valor_nulo(Glicemia) ; ( number(Glicemia), Glicemia > 0, Glicemia < 1000 )).
+medicao(_, _, _, _, _, _, HbA1c) :: (valor_nulo(HbA1c) ; ( number(HbA1c), HbA1c > 0, HbA1c < 25 )).

% data coerente (valida, nao futura e nao anterior ao nascimento)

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
-utente(ID,_,_,_,_,_,_,_) :: (solucoes(IDM,medicao(IDM,_,ID,_,_,_,_),S1),comprimento(S1,0),solucoes(IDM,excecao(medicao(IDM,_,ID,_,_,_,_)),S2),comprimento(S2,0)).

% Só remove um utente caso nenhum dos seus campos seja interdito
-utente(ID,N,D,S,C,P,A,H) :: (nao(nulo(ID)),nao(nulo(N)),nao(nulo(D)),nao(nulo(S)),nao(nulo(C)),nao(nulo(P)),nao(nulo(A)),nao(nulo(H))).

% Só remove utentes que de facto existem
-utente(ID,_,_,_,_,_,_,_) :: (utente(ID,_,_,_,_,_,_,_);excecao(utente(ID,_,_,_,_,_,_,_))).

% Invariantes de Remoção para Medições

% Só remove a medição caso ela exista
-medicao(IDM,_,_,_,_,_,_) :: (medicao(IDM,_,_,_,_,_,_);excecao(medicao(IDM,_,_,_,_,_,_))).

% Só remove uma medição caso nenhum dos seus atributos seja interdito
-medicao(IDM,D,ID,I,T,GLI,HEMO) :: (nao(nulo(IDM)),nao(nulo(D)),nao(nulo(ID)),nao(nulo(I)),nao(nulo(T)),nao(nulo(GLI)),nao(nulo(HEMO))).

% Invariantes de Remoção para Classificação Glicémica

% Não deixar medições sem classificação possível
-classificacao(IdCg, _, Tipo, Inf, Sup) ::
    nao((
        number(Inf), number(Sup),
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

% Manter a tabela completa (evita deixar um buraco no meio)
% Se existirem outras regras numéricas do mesmo Tipo, só permite remover
% se a faixa não estiver "ensanduichada" entre duas regras existentes.
-classificacao(IdCg, _, Tipo, Inf, Sup) ::
    ( \+ (number(Inf), number(Sup)) ->
        true
    ;
        solucoes(I, (classificacao(Id, _, Tipo, I, _), Id \== IdCg, number(I)), Infs),
        solucoes(S, (classificacao(Id, _, Tipo, _, S), Id \== IdCg, number(S)), Sups),
        ( (Infs == [], Sups == []) ->
            true
        ;
            nao((member(Inf, Sups), member(Sup, Infs)))
        )
    ).

% Invariantes de Remoção para Conhecimento Imperfeito

% Não apagar a proteção do nulo interdito (nulo/1)
-nulo(_) :: fail.

