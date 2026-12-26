%% base.pl - Base de conhecimento: controlo glicémico / diabetes
%% Todos os dados são FICTÍCIOS.

:- set_prolog_flag(discontiguous_warnings, off).
:- set_prolog_flag(singleton_warnings, off).

:- op(900, xfy, '::').

:- dynamic utente/8.
:- dynamic medicao/7.
:- dynamic classificacao/5.
:- dynamic excecao/1.
:- dynamic nulo/1.
:- dynamic '-'/1.
:- discontiguous utente/8, medicao/7, classificacao/5.
:- discontiguous excecao/1, nulo/1, '-'/1.

%% -----------------------------------------------------------
%% CONVENÇÕES
%% utente(IdUt, Nome, DataNasc, Sexo, Contacto, Peso_kg, Altura_m, HistFam)
%%   Sexo: f | m | o 
%%   HistFam: nao | pai | mae | irmao | avo
%% medicao(IdMed, Data, IdUt, Idade, Tipo, Glicemia_mgdL, HbA1c_%)
%%   Tipo: jejum | pos_prandial
%% classificacao(IdCg, Classificacao, Tipo, GlicInf, GlicSup)
%%   Intervalo semiaberto: GlicInf =< Glicemia < GlicSup
%% Marcadores de nulos:
%%   '&<campo><id>' -> valor nulo INCERTO
%%   '@<campo><id>' -> valor nulo INTERDITO
%% -----------------------------------------------------------

%% ===========================================================
%% 1. UTENTES - conhecimento positivo (dados completos)
%% ===========================================================
utente(1,  ana,      date(1990,5,3),   f, 912000001, 62,  1.65, nao).
utente(2,  bruno,    date(1982,9,14),  m, 912000002, 84,  1.80, pai).
utente(3,  carla,    date(1965,2,10),  f, 912000003, 78,  1.62, mae).
utente(8,  helena,   date(1978,12,5),  f, 912000008, 71,  1.64, irmao).
utente(9,  isabel,   date(1988,8,20),  f, 912000009, 58,  1.60, nao).
utente(10, jorge,    date(1950,6,15),  m, 912000010, 97,  1.72, pai).

%% ===========================================================
%% 2. UTENTES - valores imperfeitos
%% ===========================================================

%% --- 2.1 INCERTO (&): existe um valor mas não se sabe qual ---

% Utente 4 (diogo): contacto incerto
utente(4, diogo, date(1975,11,23), m, '&c4', 90, 1.75, irmao).
excecao(utente(Id,N,D,S,_,P,A,H)) :-
    utente(Id,N,D,S,'&c4',P,A,H).

% Utente 7 (gabriela): peso incerto
utente(7, gabriela, date(2001,4,18), f, 912000007, '&p7', 1.68, nao).
excecao(utente(Id,N,D,S,C,_,A,H)) :-
    utente(Id,N,D,S,C,'&p7',A,H).

% Medição 24 (isabel): glicemia incerta
medicao(24, date(2026,11,15), 9, 38, jejum, '&g24', 5.2).
excecao(medicao(Id,D,U,I,T,_,H)) :-
    medicao(Id,D,U,I,T,'&g24',H).

%% --- 2.2 IMPRECISO: valor num intervalo / conjunto ---------
%% (sem facto positivo, apenas exceções)

% Utente 5 (eva): altura entre 1.60 e 1.65 m
excecao(utente(5, eva, date(1995,7,7), f, 912000005, 70, A, nao)) :-
    A >= 1.60, A =< 1.65.

% Medição 13 (utente 5): glicemia em jejum entre 95 e 105
% (atravessa a fronteira normal/pré-diabetes nos 100)
excecao(medicao(13, date(2026,10,20), 5, 31, jejum, G, 5.4)) :-
    G >= 95, G =< 105.

%% --- 2.3 INTERDITO (@): valor desconhecido e que não pode vir
%%        a ser conhecido (o utente recusa fornecê-lo) --------

% Utente 6 (fabio): histórico familiar interdito
utente(6, fabio, date(1958,1,30), m, 912000006, 102, 1.70, '@h6').
excecao(utente(Id,N,D,S,C,P,A,_)) :-
    utente(Id,N,D,S,C,P,A,'@h6').
nulo('@h6').

%% ===========================================================
%% 2.4 MAIS CONHECIMENTO IMPERFEITO
%% ===========================================================

%% ---------- UTENTES NOVOS (12 a 15) ----------

%% INCERTO (&) - Utente 12 (luis): data de nascimento desconhecida
utente(12, luis, '&d12', m, 912000012, 88, 1.77, nao).
excecao(utente(Id,N,_,S,C,P,A,H)) :-
    utente(Id,N,'&d12',S,C,P,A,H).

%% IMPRECISO (conjunto discreto) - Utente 13 (marta): contacto é
%% 912000013 ou 912000113 (sem facto positivo, só exceções)
excecao(utente(13, marta, date(1992,2,2), f, 912000013, 66, 1.63, nao)).
excecao(utente(13, marta, date(1992,2,2), f, 912000113, 66, 1.63, nao)).

%% INTERDITO (@) - Utente 14 (nuno): peso interdito (recusa ser pesado)
utente(14, nuno, date(1970,10,9), m, 912000014, '@p14', 1.78, pai).
excecao(utente(Id,N,D,S,C,_,A,H)) :-
    utente(Id,N,D,S,C,'@p14',A,H).
nulo('@p14').

%% IMPRECISO (conjunto discreto) - Utente 15 (olga): o histórico
%% familiar é pai ou mae (não se sabe qual)
excecao(utente(15, olga, date(1985,4,25), f, 912000015, 64, 1.66, pai)).
excecao(utente(15, olga, date(1985,4,25), f, 912000015, 64, 1.66, mae)).

%% ---------- MEDIÇÕES NOVAS (26 a 32) ----------

%% INCERTO (&) - Medição 26 (utente 12): glicemia desconhecida
medicao(26, date(2026,10,28), 12, 45, jejum, '&g26', 5.9).
excecao(medicao(Id,D,U,I,T,_,H)) :-
    medicao(Id,D,U,I,T,'&g26',H).

%% IMPRECISO (intervalo) - Medição 27 (utente 13): glicemia entre
%% 118 e 130 (atravessa o limiar de diabetes em jejum, 126)
excecao(medicao(27, date(2026,10,25), 13, 34, jejum, G, 6.2)) :-
    G >= 118, G =< 130.

%% IMPRECISO (conjunto discreto) - Medição 28 (utente 14):
%% glicemia pós-prandial é 195 ou 205 (atravessa o limiar dos 200)
excecao(medicao(28, date(2026,11,18), 14, 56, pos_prandial, 195, 6.6)).
excecao(medicao(28, date(2026,11,18), 14, 56, pos_prandial, 205, 6.6)).

%% INCERTO (&) - Medição 29 (utente 15): HbA1c desconhecida
medicao(29, date(2026,11,5), 15, 41, jejum, 120, '&hb29').
excecao(medicao(Id,D,U,I,T,G,_)) :-
    medicao(Id,D,U,I,T,G,'&hb29').

%% INTERDITO (@) - Medição 30 (utente 14): HbA1c nunca poderá ser
%% conhecida (amostra de laboratório destruída, não repetível)
medicao(30, date(2026,11,18), 14, 56, jejum, 141, '@hb30').
excecao(medicao(Id,D,U,I,T,G,_)) :-
    medicao(Id,D,U,I,T,G,'@hb30').
nulo('@hb30').

%% IMPRECISO (conjunto discreto) - Medição 31 (utente 12): glicemia
%% 133, mas o tipo é jejum ou pos_prandial (não foi registado).
%% Em jejum seria diabetes; pós-prandial seria normal.
excecao(medicao(31, date(2026,11,2), 12, 45, jejum,        133, 6.1)).
excecao(medicao(31, date(2026,11,2), 12, 45, pos_prandial, 133, 6.1)).

%% INCERTO (&) - Medição 32 (utente 15): data da medição desconhecida
medicao(32, '&dt32', 15, 41, jejum, 101, 5.8).
excecao(medicao(Id,_,U,I,T,G,H)) :-
    medicao(Id,'&dt32',U,I,T,G,H).

%% ===========================================================
%% 3. CONHECIMENTO NEGATIVO EXPLÍCITO
%% ===========================================================

% O Hugo não é utente do serviço
-utente(11, hugo, date(1980,3,3), m, 912000011, 80, 1.75, nao).

% Esta medição foi registada por engano e não existiu
-medicao(25, date(2026,11,20), 1, 36, jejum, 150, 5.3).

%% ===========================================================
%% 4. MEDIÇÕES - conhecimento positivo
%% ===========================================================
% medicao(IdMed, Data, IdUt, Idade, Tipo, Glicemia, HbA1c)

% Utente 1 (ana) - normal
medicao(1,  date(2026,3,10),  1, 35, jejum,        88,  5.2).
medicao(2,  date(2026,3,10),  1, 35, pos_prandial, 118, 5.2).
medicao(3,  date(2026,11,2),  1, 36, jejum,        92,  5.3).

% Utente 2 (bruno) - pré-diabetes
medicao(4,  date(2026,10,5),  2, 44, jejum,        108, 5.9).
medicao(5,  date(2026,10,5),  2, 44, pos_prandial, 165, 5.9).
medicao(6,  date(2026,11,10), 2, 44, jejum,        112, 6.0).

% Utente 3 (carla) - diabetes, evolução favorável
medicao(7,  date(2026,3,1),   3, 61, jejum,        148, 7.8).
medicao(8,  date(2026,6,1),   3, 61, jejum,        139, 7.4).
medicao(9,  date(2026,10,1),  3, 61, jejum,        131, 7.0).
medicao(10, date(2026,10,1),  3, 61, pos_prandial, 210, 7.0).

% Utente 4 (diogo)
medicao(11, date(2026,9,15),  4, 50, jejum,        97,  5.5).
medicao(12, date(2026,9,15),  4, 50, pos_prandial, 152, 5.5).

% Utente 5 (eva) - medição 13 é imprecisa (ver 2.2)
medicao(14, date(2026,10,20), 5, 31, pos_prandial, 125, 5.4).

% Utente 6 (fabio)
medicao(15, date(2026,10,2),  6, 68, jejum,        135, 6.8).

% Utente 7 (gabriela)
medicao(16, date(2026,9,9),   7, 25, jejum,        85,  5.0).

% Utente 8 (helena) - pré-diabetes
medicao(17, date(2026,10,12), 8, 47, jejum,        104, 5.8).
medicao(18, date(2026,10,12), 8, 47, pos_prandial, 148, 5.8).

% Utente 9 (isabel) - normal (medição 24 é incerta, ver 2.1)
medicao(19, date(2026,9,1),   9, 38, jejum,        79,  5.1).

% Utente 10 (jorge) - diabetes, a piorar (bom para alertas)
medicao(20, date(2026,7,1),  10, 76, jejum,        162, 8.4).
medicao(21, date(2026,9,1),  10, 76, jejum,        171, 8.6).
medicao(22, date(2026,11,1), 10, 76, jejum,        178, 8.9).
medicao(23, date(2026,11,1), 10, 76, pos_prandial, 245, 8.9).

%% ===========================================================
%% 5. CLASSIFICAÇÃO GLICÉMICA
%% ===========================================================
% classificacao(IdCg, Classificacao, Tipo, GlicInf, GlicSup)
% Intervalos semiabertos [Inf, Sup). Confirmar limiares no SNS 24.

% Jejum
classificacao(1, hipoglicemia, jejum,   0,   70).
classificacao(2, normal,       jejum,   70,  100).
classificacao(3, prediabetes,  jejum,   100, 126).
classificacao(4, diabetes,     jejum,   126, 600).

% Pós-prandial (2 h)
classificacao(5, hipoglicemia, pos_prandial, 0,   70).
classificacao(6, normal,       pos_prandial, 70,  140).
classificacao(7, prediabetes,  pos_prandial, 140, 200).
classificacao(8, diabetes,     pos_prandial, 200, 600).

% Glicemia aleatória (sem relação com refeições), com limiares imperfeitos

% IMPRECISO: o limite superior da hipoglicemia está entre 54 e 70
excecao(classificacao(9, hipoglicemia, aleatoria, 0, S)) :-
    S >= 54, S =< 70.

% INCERTO (&): existe um limite inferior para diabetes, mas não se sabe qual
classificacao(10, diabetes, aleatoria, '&i10', 600).
excecao(classificacao(Id,C,T,_,Sup)) :-
    classificacao(Id,C,T,'&i10',Sup).

%% ===========================================================
%% 6. META-PREDICADOS E INFERÊNCIA (versão inicial)
%% ===========================================================

nao(Q) :- Q, !, fail.
nao(_).

solucoes(T, Q, S) :- findall(T, Q, S).
comprimento(L, N) :- length(L, N).

demo(Q, verdadeiro)   :- Q.
demo(Q, falso)        :- -Q.
demo(Q, desconhecido) :- nao(Q), nao(-Q).

%% Pressuposto do mundo fechado (exclui sempre as exceções)
-utente(I,N,D,S,C,P,A,H) :-
    nao(utente(I,N,D,S,C,P,A,H)),
    nao(excecao(utente(I,N,D,S,C,P,A,H))).

-medicao(I,D,U,Id,T,G,H) :-
    nao(medicao(I,D,U,Id,T,G,H)),
    nao(excecao(medicao(I,D,U,Id,T,G,H))).

-classificacao(I,C,T,Inf,Sup) :-
    nao(classificacao(I,C,T,Inf,Sup)),
    nao(excecao(classificacao(I,C,T,Inf,Sup))).

%% ===========================================================
%% 7. CONTROLO GLICÉMICO (versão inicial)
%% ===========================================================

% Só classifica quando a glicemia é um valor conhecido
classifica(IdMed, Classe) :-
    medicao(IdMed, _, _, _, Tipo, Glic, _),
    number(Glic),
    classificacao(_, Classe, Tipo, Inf, Sup),
    number(Inf), number(Sup),
    Glic >= Inf, Glic < Sup.

%% ===========================================================
%% TESTES RÁPIDOS (copiar para o terminal)
%% ===========================================================
%% ?- demo(utente(1,ana,date(1990,5,3),f,912000001,62,1.65,nao), R).   % verdadeiro
%% ?- demo(utente(11,hugo,date(1980,3,3),m,912000011,80,1.75,nao), R). % falso
%% ?- demo(utente(4,diogo,date(1975,11,23),m,912000099,90,1.75,irmao), R). % desconhecido
%% ?- demo(utente(5,eva,date(1995,7,7),f,912000005,70,1.62,nao), R).   % desconhecido
%% ?- demo(utente(5,eva,date(1995,7,7),f,912000005,70,1.90,nao), R).   % falso
%% ?- demo(utente(99,zeca,date(1990,1,1),m,900000000,70,1.70,nao), R). % falso (mundo fechado)
%% ?- classifica(10, C).    % diabetes (pós-prandial 210)
%% ?- classifica(13, C).    % falha: glicemia imprecisa
%% --- novos nulos ---
%% ?- demo(utente(13,marta,date(1992,2,2),f,912000113,66,1.63,nao), R). % desconhecido
%% ?- demo(utente(13,marta,date(1992,2,2),f,912000999,66,1.63,nao), R). % falso
%% ?- demo(utente(15,olga,date(1985,4,25),f,912000015,64,1.66,irmao), R). % falso
%% ?- demo(utente(15,olga,date(1985,4,25),f,912000015,64,1.66,mae), R).   % desconhecido
%% ?- demo(medicao(27,date(2026,10,25),13,34,jejum,120,6.2), R).  % desconhecido
%% ?- demo(medicao(27,date(2026,10,25),13,34,jejum,140,6.2), R).  % falso
%% ?- demo(medicao(28,date(2026,11,18),14,56,pos_prandial,205,6.6), R). % desconhecido
%% ?- demo(medicao(31,date(2026,11,2),12,45,jejum,133,6.1), R).   % desconhecido
%% ?- classifica(31, C).    % falha: tipo da medição impreciso
%% ?- classifica(30, C).    % diabetes (a HbA1c nula não interfere)
%% ?- classifica(26, C).    % falha: glicemia incerta
%% ?- classifica(32, C).    % prediabetes (a data nula não interfere)