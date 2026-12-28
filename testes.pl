:- consult('invariantes.pl').
:- use_module(library(plunit)).

%% -----------------------------------------------------------
%% Utilitários de teste e isolamento de estado
%% -----------------------------------------------------------

reset_kb :-
    retractall(utente(_,_,_,_,_,_,_,_)),
    retractall(medicao(_,_,_,_,_,_,_)),
    retractall(classificacao(_,_,_,_,_)),
    retractall(excecao(_)),
    retractall(nulo(_)),
    retractall(-utente(_,_,_,_,_,_,_,_)),
    retractall(-medicao(_,_,_,_,_,_,_)),
    retractall(-classificacao(_,_,_,_,_)),
    consult('base.pl').

%% -----------------------------------------------------------
%% 1. Inferência (demo/2) e classificação glicémica
%% -----------------------------------------------------------

:- begin_tests(inferencia_e_classificacao, [setup(reset_kb)]).

test(demo_conhecimento_positivo_e_negativo) :-
    demo(utente(1, ana, date(1990,5,3), f, 912000001, 62, 1.65, nao), verdadeiro),
    demo(utente(11, hugo, date(1980,3,3), m, 912000011, 80, 1.75, nao), falso),
    demo(medicao(25, date(2026,11,20), 1, 36, jejum, 150, 5.3), falso),
    demo(utente(99, zeca, date(1990,1,1), m, 900000000, 70, 1.70, nao), falso).

test(demo_valores_imperfeitos_e_fronteiras) :-
    demo(utente(4, diogo, date(1975,11,23), m, 912000099, 90, 1.75, irmao), desconhecido),
    demo(utente(5, eva, date(1995,7,7), f, 912000005, 70, 1.62, nao), desconhecido),
    demo(utente(5, eva, date(1995,7,7), f, 912000005, 70, 1.90, nao), falso),
    demo(utente(13, marta, date(1992,2,2), f, 912000113, 66, 1.63, nao), desconhecido),
    demo(utente(13, marta, date(1992,2,2), f, 912000999, 66, 1.63, nao), falso),
    demo(utente(15, olga, date(1985,4,25), f, 912000015, 64, 1.66, mae), desconhecido),
    demo(utente(15, olga, date(1985,4,25), f, 912000015, 64, 1.66, irmao), falso),
    demo(medicao(27, date(2026,10,25), 13, 34, jejum, 120, 6.2), desconhecido),
    demo(medicao(27, date(2026,10,25), 13, 34, jejum, 140, 6.2), falso),
    demo(medicao(28, date(2026,11,18), 14, 56, pos_prandial, 205, 6.6), desconhecido),
    demo(medicao(31, date(2026,11,2), 12, 45, jejum, 133, 6.1), desconhecido).

test(classifica_casos_validos_e_bloqueados) :-
    classifica(1, normal),
    classifica(4, prediabetes),
    classifica(10, diabetes),
    classifica(30, diabetes),     % HbA1c '@hb30' não bloqueia
    classifica(32, prediabetes),  % data '&dt32' não bloqueia
    classifica(13, desconhecido), % glicemia imprecisa [95,105]
    classifica(26, desconhecido), % glicemia incerta '&g26'
    classifica(27, desconhecido), % glicemia imprecisa [118,130]
    classifica(28, desconhecido), % glicemia imprecisa {195,205}
    classifica(31, desconhecido). % tipo impreciso

:- end_tests(inferencia_e_classificacao).

%% -----------------------------------------------------------
%% 2. Invariantes de inserção: utente/8
%% -----------------------------------------------------------

:- begin_tests(invariantes_utente, [setup(reset_kb)]).

test(utente_id_duplicado_e_excecoes) :-
    \+ evolucao(utente(1, ana2, date(1990,5,3), f, 912000001, 62, 1.65, nao)),
    \+ evolucao(utente(5, eva2, date(1995,7,7), f, 912000005, 70, 1.62, nao)),
    \+ evolucao(utente(13, marta2, date(1992,2,2), f, 912000013, 66, 1.63, nao)),
    \+ evolucao(utente(15, olga2, date(1985,4,25), f, 912000015, 64, 1.66, nao)).

test(utente_conhecimento_negativo_bloqueia) :-
    \+ evolucao(utente(11, hugo, date(1980,3,3), m, 912000011, 80, 1.75, nao)).

test(utente_campos_clinicos_e_data) :-
    \+ evolucao(utente(50, x, date(1990,1,1), z, 912000050, 70, 1.70, nao)),      % sexo inválido
    \+ evolucao(utente(50, x, date(2099,1,1), m, 912000050, 70, 1.70, nao)),      % data futura
    \+ evolucao(utente(50, x, date(1800,1,1), m, 912000050, 70, 1.70, nao)),      % ano < 1900
    \+ evolucao(utente(50, x, date(1990,1,1), m, 12345, 70, 1.70, nao)),          % contacto inválido
    \+ evolucao(utente(50, x, date(1990,1,1), m, 912000050, 0, 1.70, nao)),        % peso inválido
    \+ evolucao(utente(50, x, date(1990,1,1), m, 912000050, 900, 1.70, nao)),      % peso inválido
    \+ evolucao(utente(50, x, date(1990,1,1), m, 912000050, 70, 0, nao)),         % altura inválida
    \+ evolucao(utente(50, x, date(1990,1,1), m, 912000050, 70, 3.5, nao)),       % altura inválida
    evolucao(utente(50, x, date(1990,1,1), m, 912000050, 70, 1.70, nao)).

test(utente_interdito_nao_pode_ser_contradito) :-
    \+ evolucao(utente(6, fabio, date(1958,1,30), m, 912000006, 102, 1.70, pai)),
    \+ evolucao(utente(14, nuno, date(1970,10,9), m, 912000014, 80, 1.78, pai)).

:- end_tests(invariantes_utente).

%% -----------------------------------------------------------
%% 3. Invariantes de inserção: medicao/7
%% -----------------------------------------------------------

:- begin_tests(invariantes_medicao, [setup(reset_kb)]).

test(medicao_id_duplicado_e_impreciso) :-
    \+ evolucao(medicao(1, date(2026,3,10), 1, 35, jejum, 88, 5.2)),
    \+ evolucao(medicao(13, date(2026,10,20), 5, 31, jejum, 100, 5.4)),
    \+ evolucao(medicao(27, date(2026,10,25), 13, 34, jejum, 120, 6.2)),
    \+ evolucao(medicao(31, date(2026,11,2), 12, 45, jejum, 133, 6.1)).

test(medicao_utente_inexistente_e_negativa) :-
    \+ evolucao(medicao(200, date(2026,11,1), 99, 40, jejum, 95, 5.4)),
    \+ evolucao(medicao(25, date(2026,11,20), 1, 36, jejum, 150, 5.3)).

test(medicao_tipo_limites_e_data) :-
    \+ evolucao(medicao(201, date(2026,11,1), 1, 36, invalido, 95, 5.4)),
    \+ evolucao(medicao(202, date(2026,11,1), 1, -1, jejum, 95, 5.4)),
    \+ evolucao(medicao(203, date(2026,11,1), 1, 36, jejum, -10, 5.4)),
    \+ evolucao(medicao(204, date(2026,11,1), 1, 36, jejum, 95, 30.0)),
    \+ evolucao(medicao(205, date(1980,1,1), 1, 36, jejum, 95, 5.4)),     % anterior ao nascimento
    evolucao(medicao(206, date(2026,12,1), 1, 36, aleatoria, 110, 5.5)).

test(medicao_interdito_nao_pode_ser_contradito) :-
    \+ evolucao(medicao(30, date(2026,11,18), 14, 56, jejum, 141, 6.5)).

:- end_tests(invariantes_medicao).

%% -----------------------------------------------------------
%% 4. Invariantes de inserção: classificacao/5, -Termo e excecao/1
%% -----------------------------------------------------------

:- begin_tests(invariantes_classificacao_e_meta, [setup(reset_kb)]).

test(classificacao_id_limites_e_sobreposicao) :-
    \+ evolucao(classificacao(1, outra, jejum, 0, 70)),
    \+ evolucao(classificacao(9, outra, aleatoria, 0, 60)),
    \+ evolucao(classificacao(50, invalida, jejum, 120, 100)),
    \+ evolucao(classificacao(51, sobreposta, jejum, 90, 110)),
    evolucao(classificacao(52, faixa_alta, jejum, 600, 900)).

test(negacao_explicita_nao_contradiz_verdade_ou_excecao) :-
    \+ evolucao(-utente(1, ana, date(1990,5,3), f, 912000001, 62, 1.65, nao)),
    \+ evolucao(-medicao(1, date(2026,3,10), 1, 35, jejum, 88, 5.2)),
    \+ evolucao(-classificacao(1, hipoglicemia, jejum, 0, 70)).

test(excecao_nao_contradiz_interdito) :-
    \+ evolucao(excecao(medicao(30, date(2026,11,18), 14, 56, jejum, 141, 6.5))).

:- end_tests(invariantes_classificacao_e_meta).

%% -----------------------------------------------------------
%% 5. Invariantes de remoção
%% -----------------------------------------------------------

:- begin_tests(invariantes_remocao, [setup(reset_kb)]).

test(remocao_utente_restricoes) :-
    \+ validar_remocao(utente(99, x, date(1990,1,1), m, 912000099, 70, 1.70, nao)),
    \+ validar_remocao(utente(1, ana, date(1990,5,3), f, 912000001, 62, 1.65, nao)), % tem medições
    \+ validar_remocao(utente(6, fabio, date(1958,1,30), m, 912000006, 102, 1.70, '@h6')),
    \+ validar_remocao(nulo('@h6')).

test(remocao_medicao_restricoes) :-
    \+ validar_remocao(medicao(999, date(2026,1,1), 1, 36, jejum, 90, 5.0)),
    \+ validar_remocao(medicao(30, date(2026,11,18), 14, 56, jejum, 141, '@hb30')).

test(remocao_classificacao_buraco_e_sem_classificacao) :-
    % Remover 'normal' em jejum [70,100[ deixa buraco entre 70 e 100 e medições sem classe
    \+ validar_remocao(classificacao(2, normal, jejum, 70, 100)).

:- end_tests(invariantes_remocao).

%% -----------------------------------------------------------
%% 6. Evolução e rollback de conhecimento incerto
%% -----------------------------------------------------------

:- begin_tests(evolucao_incerto, [setup(reset_kb)]).

test(substituir_utente_incerto_sucesso_e_rollback) :-
    substituir_utente_incerto(4, utente(4, diogo, date(1975,11,23), m, 912000099, 90, 1.75, irmao)),
    utente(4, diogo, date(1975,11,23), m, 912000099, 90, 1.75, irmao),
    \+ substituir_utente_incerto(7, utente(7, gabriela, date(2001,4,18), f, 912000007, -5, 1.68, nao)),
    utente(7, gabriela, date(2001,4,18), f, 912000007, '&p7', 1.68, nao),
    \+ substituir_utente_incerto(14, utente(14, nuno, date(1970,10,9), m, 912000014, 80, 1.78, pai)).

test(substituir_medicao_incerto_sucesso_e_rollback) :-
    substituir_medicao_incerto(24, medicao(24, date(2026,11,15), 9, 38, jejum, 84, 5.2)),
    medicao(24, date(2026,11,15), 9, 38, jejum, 84, 5.2),
    \+ substituir_medicao_incerto(26, medicao(26, date(2026,10,28), 12, 45, jejum, -1, 5.9)),
    medicao(26, date(2026,10,28), 12, 45, jejum, '&g26', 5.9),
    \+ substituir_medicao_incerto(30, medicao(30, date(2026,11,18), 14, 56, jejum, 141, 6.5)).

:- end_tests(evolucao_incerto).

%% -----------------------------------------------------------
%% 7. Involução (remoção completa da base)
%% -----------------------------------------------------------

:- begin_tests(involucao_remocao, [setup(reset_kb)]).

test(involucao_remocao_valida) :-
    involucao(medicao(1, date(2026,3,10), 1, 35, jejum, 88, 5.2)),
    \+ medicao(1, date(2026,3,10), 1, 35, jejum, 88, 5.2).

test(involucao_bloqueada_mantem_facto) :-
    \+ involucao(utente(1, ana, date(1990,5,3), f, 912000001, 62, 1.65, nao)),
    utente(1, ana, date(1990,5,3), f, 912000001, 62, 1.65, nao),
    \+ involucao(medicao(30, date(2026,11,18), 14, 56, jejum, 141, '@hb30')),
    medicao(30, date(2026,11,18), 14, 56, jejum, 141, '@hb30').

:- end_tests(involucao_remocao).