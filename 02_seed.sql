-- =====================================================================
-- 02_seed.sql
-- Sistema Ambulatorial: dados fictícios (todos inventados).
--
-- Rode DEPOIS do 01_schema.sql, em um banco vazio.
--
-- As datas são RELATIVAS A HOJE: a agenda cobre a próxima semana
-- (segunda a sexta) e o histórico dos pacientes fica no passado recente.
-- Assim o seed continua válido não importa quando for executado.
--
-- Senha de demonstração de todos os usuários humanos: Demo@2026
-- (guardada como hash bcrypt; o usuário 'sistema' não tem senha e não faz login).
-- =====================================================================

USE hospital_ambulatorial;

-- Datas de referência usadas no resto do arquivo
SET @hoje = CURDATE();
-- Próxima segunda-feira (se hoje é segunda, é a segunda da semana seguinte)
SET @seg = DATE_ADD(@hoje, INTERVAL (7 - WEEKDAY(@hoje)) DAY);


-- =====================================================================
-- 1. DADOS DE REFERÊNCIA
-- =====================================================================

INSERT INTO perfis (nome) VALUES
('ATENDENTE'),
('SUPERVISOR'),
('MEDICO'),
('SISTEMA');

INSERT INTO especialidades (nome, permite_sexo, idade_minima, idade_maxima) VALUES
('Clínico Geral', 'AMBOS', 0, NULL),
('Pediatria',     'AMBOS', 0, 12),
('Ginecologia',   'F',     12, NULL),
('Urologia',      'M',     18, NULL),
('Cardiologia',   'AMBOS', 18, NULL),
('Ortopedia',     'AMBOS', 0, NULL);

INSERT INTO tipos_exame (nome, descricao, permite_sexo) VALUES
('Hemograma',             'Exame de sangue para avaliação geral',                     'AMBOS'),
('Raio-X',                'Exame de imagem para avaliação óssea',                     'AMBOS'),
('Ultrassonografia',      'Exame de imagem por ultrassom',                            'AMBOS'),
('Eletrocardiograma',     'Avaliação da atividade elétrica do coração',               'AMBOS'),
('Tomografia',            'Exame de imagem detalhado por camadas',                    'AMBOS'),
('Ressonância Magnética', 'Exame de imagem de alta precisão',                         'AMBOS'),
('Ecocardiograma',        'Exame de ultrassom do coração',                            'AMBOS'),
('PSA',                   'Exame de rastreamento (Antígeno Prostático Específico)',   'M');

INSERT INTO medicos (nome, crm, id_especialidade) VALUES
('Carlos Lima',    'CRM1001', 1),
('Marina Alves',   'CRM1002', 2),
('Fernanda Rocha', 'CRM1003', 3),
('Ricardo Souza',  'CRM1004', 4),
('Patrícia Gomes', 'CRM1005', 5),
('André Martins',  'CRM1006', 6),
-- Médicos 7 e 8 (novos): permitem testar "mesma especialidade, médico diferente".
-- Paulo Teixeira é o 2º Clínico Geral; Renata Dias é a 2ª Cardiologista.
('Paulo Teixeira', 'CRM1007', 1),
('Renata Dias',    'CRM1008', 5);


-- =====================================================================
-- 2. USUÁRIOS
-- Um login por médico, mais atendente, supervisor e o usuário 'sistema'
-- (usado no log para ações automáticas, como o job das 23:59).
-- =====================================================================

INSERT INTO usuarios (nome, email, senha_hash, id_perfil, id_medico) VALUES
('Ana Souza',         'anarecep@hospital.com',  '$2b$12$/0Y36Uxg6SjAL2ZA3.5Doumxgdb6Rr7fStANeQg.oRSHOgcC6q2x.', (SELECT id_perfil FROM perfis WHERE nome = 'ATENDENTE'),  NULL),
('João Silva',        'joaosup@hospital.com',   '$2b$12$/0Y36Uxg6SjAL2ZA3.5Doumxgdb6Rr7fStANeQg.oRSHOgcC6q2x.', (SELECT id_perfil FROM perfis WHERE nome = 'SUPERVISOR'),  NULL),
('sistema',           'sistema@interno.local',  '!',                                                            (SELECT id_perfil FROM perfis WHERE nome = 'SISTEMA'),     NULL),
('Dr. Carlos Lima',   'drcarlos@hospital.com',  '$2b$12$/0Y36Uxg6SjAL2ZA3.5Doumxgdb6Rr7fStANeQg.oRSHOgcC6q2x.', (SELECT id_perfil FROM perfis WHERE nome = 'MEDICO'),      (SELECT id_medico FROM medicos WHERE crm = 'CRM1001')),
('Dra. Marina Alves', 'dramarina@hospital.com', '$2b$12$/0Y36Uxg6SjAL2ZA3.5Doumxgdb6Rr7fStANeQg.oRSHOgcC6q2x.', (SELECT id_perfil FROM perfis WHERE nome = 'MEDICO'),      (SELECT id_medico FROM medicos WHERE crm = 'CRM1002')),
('Dra. Fernanda Rocha','drafernanda@hospital.com','$2b$12$/0Y36Uxg6SjAL2ZA3.5Doumxgdb6Rr7fStANeQg.oRSHOgcC6q2x.', (SELECT id_perfil FROM perfis WHERE nome = 'MEDICO'),    (SELECT id_medico FROM medicos WHERE crm = 'CRM1003')),
('Dr. Ricardo Souza', 'drricardo@hospital.com', '$2b$12$/0Y36Uxg6SjAL2ZA3.5Doumxgdb6Rr7fStANeQg.oRSHOgcC6q2x.', (SELECT id_perfil FROM perfis WHERE nome = 'MEDICO'),      (SELECT id_medico FROM medicos WHERE crm = 'CRM1004')),
('Dra. Patrícia Gomes','drapatricia@hospital.com','$2b$12$/0Y36Uxg6SjAL2ZA3.5Doumxgdb6Rr7fStANeQg.oRSHOgcC6q2x.', (SELECT id_perfil FROM perfis WHERE nome = 'MEDICO'),    (SELECT id_medico FROM medicos WHERE crm = 'CRM1005')),
('Dr. André Martins', 'drandre@hospital.com',   '$2b$12$/0Y36Uxg6SjAL2ZA3.5Doumxgdb6Rr7fStANeQg.oRSHOgcC6q2x.', (SELECT id_perfil FROM perfis WHERE nome = 'MEDICO'),      (SELECT id_medico FROM medicos WHERE crm = 'CRM1006')),
('Dr. Paulo Teixeira','drpaulo@hospital.com',   '$2b$12$/0Y36Uxg6SjAL2ZA3.5Doumxgdb6Rr7fStANeQg.oRSHOgcC6q2x.', (SELECT id_perfil FROM perfis WHERE nome = 'MEDICO'),      (SELECT id_medico FROM medicos WHERE crm = 'CRM1007')),
('Dra. Renata Dias',  'drarenata@hospital.com',  '$2b$12$/0Y36Uxg6SjAL2ZA3.5Doumxgdb6Rr7fStANeQg.oRSHOgcC6q2x.', (SELECT id_perfil FROM perfis WHERE nome = 'MEDICO'),      (SELECT id_medico FROM medicos WHERE crm = 'CRM1008'));

SET @sup = (SELECT id_usuario FROM usuarios WHERE email = 'joaosup@hospital.com');
SET @sis = (SELECT id_usuario FROM usuarios WHERE email = 'sistema@interno.local');


-- =====================================================================
-- 3. PACIENTES (50)
-- Os ids vão de 1 a 50, na ordem abaixo (os cenários usam esses ids).
-- Pacientes 37 a 40 usam nome social: a regra clínica vale para o
-- SEXO BIOLÓGICO, não para o gênero.
-- Pacientes 1, 2, 19, 20 e 36 são crianças (Pediatria).
-- Pacientes 41 a 45: NOVOS, sem nenhum agendamento (teste do primeiro atendimento).
--   41 homem adulto, 42 mulher adulta, 43 criança (10 anos), 44 mulher idosa,
--   45 adolescente de 17 anos (abaixo da idade mínima de Urologia e Cardiologia
--   e acima da idade máxima da Pediatria).
-- Pacientes 46 a 50: NOVOS, só com consultas futuras (sem histórico).
-- =====================================================================

INSERT INTO pacientes (nome, nome_social, cpf, sexo_biologico, genero, data_nascimento) VALUES
('Lucas Andrade',   NULL, '11111111101', 'M', 'Masculino', '2019-03-10'),
('Mariana Souza',   NULL, '11111111102', 'F', 'Feminino',  '2018-07-22'),
('Pedro Lima',      NULL, '11111111103', 'M', 'Masculino', '2000-05-15'),
('Juliana Alves',   NULL, '11111111104', 'F', 'Feminino',  '1998-11-03'),
('Carlos Mendes',   NULL, '11111111105', 'M', 'Masculino', '1985-01-20'),
('Fernanda Rocha',  NULL, '11111111106', 'F', 'Feminino',  '1990-09-12'),
('José Oliveira',   NULL, '11111111107', 'M', 'Masculino', '1950-04-18'),
('Maria Fernandes', NULL, '11111111108', 'F', 'Feminino',  '1948-06-25'),
('Bruno Carvalho',  NULL, '11111111111', 'M', 'Masculino', '2002-10-01'),
('Camila Ribeiro',  NULL, '11111111112', 'F', 'Feminino',  '1988-12-05'),
('Rafael Martins',  NULL, '11111111113', 'M', 'Masculino', '1975-03-27'),
('Patrícia Gomes',  NULL, '11111111114', 'F', 'Feminino',  '1982-07-19'),
('Eduardo Nunes',   NULL, '11111111115', 'M', 'Masculino', '1999-01-11'),
('Larissa Teixeira',NULL, '11111111116', 'F', 'Feminino',  '2005-06-21'),
('Fernando Barros', NULL, '11111111117', 'M', 'Masculino', '1965-09-09'),
('Sônia Batista',   NULL, '11111111118', 'F', 'Feminino',  '1970-11-30'),
('Igor Freitas',    NULL, '11111111119', 'M', 'Masculino', '2008-04-02'),
('Beatriz Moraes',  NULL, '11111111120', 'F', 'Feminino',  '2010-02-17'),
('Thiago Pinto',    NULL, '11111111121', 'M', 'Masculino', '2020-05-12'),
('Isabela Moura',   NULL, '11111111122', 'F', 'Feminino',  '2017-09-08'),
('Lucas Ferreira',  NULL, '11111111123', 'M', 'Masculino', '2001-03-19'),
('Amanda Duarte',   NULL, '11111111124', 'F', 'Feminino',  '1999-11-27'),
('Renato Barros',   NULL, '11111111125', 'M', 'Masculino', '1987-02-10'),
('Carla Mendes',    NULL, '11111111126', 'F', 'Feminino',  '1992-06-14'),
('Antônio Ribeiro', NULL, '11111111127', 'M', 'Masculino', '1955-08-03'),
('Helena Costa',    NULL, '11111111128', 'F', 'Feminino',  '1952-01-22'),
('Diego Alves',     NULL, '11111111131', 'M', 'Masculino', '2003-10-25'),
('Natália Rocha',   NULL, '11111111132', 'F', 'Feminino',  '1989-12-30'),
('Fábio Martins',   NULL, '11111111133', 'M', 'Masculino', '1978-05-06'),
('Simone Teixeira', NULL, '11111111134', 'F', 'Feminino',  '1983-03-21'),
('Gustavo Nunes',   NULL, '11111111135', 'M', 'Masculino', '2000-08-17'),
('Larissa Freitas', NULL, '11111111136', 'F', 'Feminino',  '2006-02-11'),
('Marcos Vinícius', NULL, '11111111137', 'M', 'Masculino', '1968-09-29'),
('Vera Lúcia',      NULL, '11111111138', 'F', 'Feminino',  '1972-11-13'),
('Caio Rodrigues',  NULL, '11111111139', 'M', 'Masculino', '2007-01-05'),
('Bianca Cardoso',  NULL, '11111111140', 'F', 'Feminino',  '2018-06-23'),
('Gabriel Santos', 'Gabriela Santos', '11111111109', 'M', 'Feminino',  '1995-02-14'),
('Aline Costa',    'Alan Costa',      '11111111110', 'F', 'Masculino', '1993-08-30'),
('Bruno Santos',   'Bruna Santos',    '11111111129', 'M', 'Feminino',  '1996-04-18'),
('Juliana Lima',   'Juliano Lima',    '11111111130', 'F', 'Masculino', '1994-07-09'),
('Rodrigo Pacheco', NULL, '11111111141', 'M', 'Masculino', '1984-08-12'),
('Tatiane Lopes',   NULL, '11111111142', 'F', 'Feminino',  '1991-03-05'),
('Miguel Araújo',   NULL, '11111111143', 'M', 'Masculino', '2016-05-20'),
('Débora Fonseca',  NULL, '11111111144', 'F', 'Feminino',  '1960-11-02'),
('Leandro Cunha',   NULL, '11111111145', 'M', 'Masculino', '2009-09-15'),
('Sandra Vieira',   NULL, '11111111146', 'F', 'Feminino',  '1979-02-08'),
('Hugo Ferraz',     NULL, '11111111147', 'M', 'Masculino', '1972-06-30'),
('Elisa Barbosa',   NULL, '11111111148', 'F', 'Feminino',  '1995-12-01'),
('Otávio Salles',   NULL, '11111111149', 'M', 'Masculino', '1958-04-22'),
('Lívia Monteiro',  NULL, '11111111150', 'F', 'Feminino',  '2015-03-03');


-- =====================================================================
-- 4. AGENDA MÉDICA: próxima semana, turnos de 2 horas (4 blocos de 30 min)
-- Manhã 08:00-10:00 (blocos 08:00, 08:30, 09:00, 09:30)
-- Tarde 14:00-16:00 (blocos 14:00, 14:30, 15:00, 15:30)
-- Médicos 1 a 3: manhã na seg/qua/sex, tarde na ter/qui.
-- Médicos 4 a 6: tarde na seg/qua/sex, manhã na ter/qui.
-- Médico 7 (2º Clínico Geral): turnos opostos ao médico 1, para atender no mesmo dia.
-- Médica 8 (2ª Cardiologista): turnos opostos à médica 5.
-- =====================================================================

INSERT INTO agenda_medica (id_medico, data, hora_inicio, hora_fim, disponivel) VALUES
-- segunda
(1, DATE_ADD(@seg, INTERVAL 0 DAY), '08:00:00', '10:00:00', TRUE),
(2, DATE_ADD(@seg, INTERVAL 0 DAY), '08:00:00', '10:00:00', TRUE),
(3, DATE_ADD(@seg, INTERVAL 0 DAY), '08:00:00', '10:00:00', TRUE),
(4, DATE_ADD(@seg, INTERVAL 0 DAY), '14:00:00', '16:00:00', TRUE),
(5, DATE_ADD(@seg, INTERVAL 0 DAY), '14:00:00', '16:00:00', TRUE),
(6, DATE_ADD(@seg, INTERVAL 0 DAY), '14:00:00', '16:00:00', TRUE),
-- terça
(1, DATE_ADD(@seg, INTERVAL 1 DAY), '14:00:00', '16:00:00', TRUE),
(2, DATE_ADD(@seg, INTERVAL 1 DAY), '14:00:00', '16:00:00', TRUE),
(3, DATE_ADD(@seg, INTERVAL 1 DAY), '14:00:00', '16:00:00', TRUE),
(4, DATE_ADD(@seg, INTERVAL 1 DAY), '08:00:00', '10:00:00', TRUE),
(5, DATE_ADD(@seg, INTERVAL 1 DAY), '08:00:00', '10:00:00', TRUE),
(6, DATE_ADD(@seg, INTERVAL 1 DAY), '08:00:00', '10:00:00', TRUE),
-- quarta
(1, DATE_ADD(@seg, INTERVAL 2 DAY), '08:00:00', '10:00:00', TRUE),
(2, DATE_ADD(@seg, INTERVAL 2 DAY), '08:00:00', '10:00:00', TRUE),
(3, DATE_ADD(@seg, INTERVAL 2 DAY), '08:00:00', '10:00:00', TRUE),
(4, DATE_ADD(@seg, INTERVAL 2 DAY), '14:00:00', '16:00:00', TRUE),
(5, DATE_ADD(@seg, INTERVAL 2 DAY), '14:00:00', '16:00:00', TRUE),
(6, DATE_ADD(@seg, INTERVAL 2 DAY), '14:00:00', '16:00:00', TRUE),
-- quinta
(1, DATE_ADD(@seg, INTERVAL 3 DAY), '14:00:00', '16:00:00', TRUE),
(2, DATE_ADD(@seg, INTERVAL 3 DAY), '14:00:00', '16:00:00', TRUE),
(3, DATE_ADD(@seg, INTERVAL 3 DAY), '14:00:00', '16:00:00', TRUE),
(4, DATE_ADD(@seg, INTERVAL 3 DAY), '08:00:00', '10:00:00', TRUE),
(5, DATE_ADD(@seg, INTERVAL 3 DAY), '08:00:00', '10:00:00', TRUE),
(6, DATE_ADD(@seg, INTERVAL 3 DAY), '08:00:00', '10:00:00', TRUE),
-- sexta
(1, DATE_ADD(@seg, INTERVAL 4 DAY), '08:00:00', '10:00:00', TRUE),
(2, DATE_ADD(@seg, INTERVAL 4 DAY), '08:00:00', '10:00:00', TRUE),
(3, DATE_ADD(@seg, INTERVAL 4 DAY), '08:00:00', '10:00:00', TRUE),
(4, DATE_ADD(@seg, INTERVAL 4 DAY), '14:00:00', '16:00:00', TRUE),
(5, DATE_ADD(@seg, INTERVAL 4 DAY), '14:00:00', '16:00:00', TRUE),
(6, DATE_ADD(@seg, INTERVAL 4 DAY), '14:00:00', '16:00:00', TRUE),
-- médicos 7 e 8 (novos), seg a sex
(7, DATE_ADD(@seg, INTERVAL 0 DAY), '14:00:00', '16:00:00', TRUE),
(8, DATE_ADD(@seg, INTERVAL 0 DAY), '08:00:00', '10:00:00', TRUE),
(7, DATE_ADD(@seg, INTERVAL 1 DAY), '08:00:00', '10:00:00', TRUE),
(8, DATE_ADD(@seg, INTERVAL 1 DAY), '14:00:00', '16:00:00', TRUE),
(7, DATE_ADD(@seg, INTERVAL 2 DAY), '14:00:00', '16:00:00', TRUE),
(8, DATE_ADD(@seg, INTERVAL 2 DAY), '08:00:00', '10:00:00', TRUE),
(7, DATE_ADD(@seg, INTERVAL 3 DAY), '08:00:00', '10:00:00', TRUE),
(8, DATE_ADD(@seg, INTERVAL 3 DAY), '14:00:00', '16:00:00', TRUE),
(7, DATE_ADD(@seg, INTERVAL 4 DAY), '14:00:00', '16:00:00', TRUE),
(8, DATE_ADD(@seg, INTERVAL 4 DAY), '08:00:00', '10:00:00', TRUE);


-- =====================================================================
-- 5. CENÁRIOS DE TESTE (histórico no passado)
-- Cada cenário usa um paciente, para você testar uma regra de cada vez.
-- Legenda: marcado -> faltou é feito pelo job das 23:59 (usuário 'sistema').
-- =====================================================================

-- ---------------------------------------------------------------------
-- CENÁRIO A: 1 ocorrência -> alerta INFORMATIVO
-- Paciente 10 (Camila Ribeiro): faltou há 20 dias.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (10, 'consulta', 3, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 20 DAY), '08:00:00'), 'faltou');
SET @ag_a1 = LAST_INSERT_ID();

INSERT INTO historico_ocorrencias (id_paciente, id_agendamento, tipo, data_ocorrencia)
VALUES (10, @ag_a1, 'faltou', TIMESTAMP(DATE_SUB(@hoje, INTERVAL 20 DAY), '23:59:00'));

INSERT INTO alertas (id_paciente, tipo, mensagem, ativo)
VALUES (10, 'informativo', 'Paciente faltou a uma consulta (1 ocorrência).', TRUE);

-- ---------------------------------------------------------------------
-- CENÁRIO B: 2 ocorrências consecutivas -> alerta ADVERTÊNCIA
-- Paciente 11 (Rafael Martins): duas faltas (há 30 e há 15 dias).
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (11, 'consulta', 4, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 30 DAY), '14:00:00'), 'faltou');
SET @ag_b1 = LAST_INSERT_ID();
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (11, 'consulta', 4, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 15 DAY), '14:00:00'), 'faltou');
SET @ag_b2 = LAST_INSERT_ID();

INSERT INTO historico_ocorrencias (id_paciente, id_agendamento, tipo, data_ocorrencia) VALUES
(11, @ag_b1, 'faltou', TIMESTAMP(DATE_SUB(@hoje, INTERVAL 30 DAY), '23:59:00')),
(11, @ag_b2, 'faltou', TIMESTAMP(DATE_SUB(@hoje, INTERVAL 15 DAY), '23:59:00'));

INSERT INTO alertas (id_paciente, tipo, mensagem, ativo) VALUES
(11, 'informativo', 'Paciente faltou a uma consulta (1 ocorrência).',  TRUE),
(11, 'advertencia', 'Paciente com 2 ocorrências consecutivas. Mais uma ocorrência gera bloqueio de 3 meses.', TRUE);

-- ---------------------------------------------------------------------
-- CENÁRIO C: 3 ocorrências -> BLOQUEIO ATIVO
-- Paciente 12 (Patrícia Gomes): falta, cancelamento tardio e falta.
-- Bloqueio de 3 meses a partir da terceira ocorrência (há 5 dias).
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (12, 'consulta', 3, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 60 DAY), '09:00:00'), 'faltou');
SET @ag_c1 = LAST_INSERT_ID();

INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status, motivo_cancelamento, cancelado_em)
VALUES (12, 'consulta', 3, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 40 DAY), '09:00:00'), 'cancelamento_tardio', 'paciente',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 40 DAY), '06:30:00'));
SET @ag_c2 = LAST_INSERT_ID();

INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (12, 'consulta', 3, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 5 DAY), '09:00:00'), 'faltou');
SET @ag_c3 = LAST_INSERT_ID();

INSERT INTO historico_ocorrencias (id_paciente, id_agendamento, tipo, data_ocorrencia) VALUES
(12, @ag_c1, 'faltou',              TIMESTAMP(DATE_SUB(@hoje, INTERVAL 60 DAY), '23:59:00')),
(12, @ag_c2, 'cancelamento_tardio', TIMESTAMP(DATE_SUB(@hoje, INTERVAL 40 DAY), '06:30:00')),
(12, @ag_c3, 'faltou',              TIMESTAMP(DATE_SUB(@hoje, INTERVAL 5 DAY),  '23:59:00'));

INSERT INTO bloqueios (id_paciente, data_inicio, data_fim_prevista, status)
VALUES (12, DATE_SUB(@hoje, INTERVAL 5 DAY), DATE_ADD(DATE_SUB(@hoje, INTERVAL 5 DAY), INTERVAL 3 MONTH), 'ativo');
SET @blq_c = LAST_INSERT_ID();

INSERT INTO alertas (id_paciente, tipo, mensagem, ativo) VALUES
(12, 'informativo', 'Paciente faltou a uma consulta (1 ocorrência).', TRUE),
(12, 'advertencia', 'Paciente com 2 ocorrências consecutivas.',        TRUE),
(12, 'bloqueio',    'Paciente bloqueado por 3 ocorrências consecutivas (3 meses). Liberação somente por supervisor.', TRUE);

-- ---------------------------------------------------------------------
-- CENÁRIO D: bloqueio LIBERADO ANTES DO PRAZO pelo supervisor
-- Paciente 13 (Eduardo Nunes): 3 faltas, bloqueado há 30 dias, liberado há 2 dias
-- com justificativa. O contador zera; o histórico permanece.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (13, 'consulta', 4, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 60 DAY), '14:00:00'), 'faltou');
SET @ag_d1 = LAST_INSERT_ID();
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (13, 'consulta', 4, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 45 DAY), '14:00:00'), 'faltou');
SET @ag_d2 = LAST_INSERT_ID();
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (13, 'consulta', 4, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 31 DAY), '14:00:00'), 'faltou');
SET @ag_d3 = LAST_INSERT_ID();

INSERT INTO historico_ocorrencias (id_paciente, id_agendamento, tipo, data_ocorrencia) VALUES
(13, @ag_d1, 'faltou', TIMESTAMP(DATE_SUB(@hoje, INTERVAL 60 DAY), '23:59:00')),
(13, @ag_d2, 'faltou', TIMESTAMP(DATE_SUB(@hoje, INTERVAL 45 DAY), '23:59:00')),
(13, @ag_d3, 'faltou', TIMESTAMP(DATE_SUB(@hoje, INTERVAL 31 DAY), '23:59:00'));

INSERT INTO bloqueios (id_paciente, data_inicio, data_fim_prevista, status,
                       id_usuario_liberacao, liberado_em, observacao_liberacao)
VALUES (13, DATE_SUB(@hoje, INTERVAL 30 DAY), DATE_ADD(DATE_SUB(@hoje, INTERVAL 30 DAY), INTERVAL 3 MONTH), 'liberado',
        @sup, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 2 DAY), '09:15:00'),
        'Liberado pelo supervisor: paciente precisa de acompanhamento urgente (dado fictício).');
SET @blq_d = LAST_INSERT_ID();

INSERT INTO alertas (id_paciente, tipo, mensagem, ativo) VALUES
(13, 'informativo', 'Paciente faltou a uma consulta (1 ocorrência).', FALSE),
(13, 'advertencia', 'Paciente com 2 ocorrências consecutivas.',        FALSE),
(13, 'bloqueio',    'Paciente bloqueado por 3 ocorrências consecutivas.', FALSE);

-- ---------------------------------------------------------------------
-- CENÁRIO E: CANCELAMENTO TARDIO (menos de 24 horas de antecedência)
-- Paciente 14 (Larissa Teixeira): cancelou 3 horas antes da consulta.
-- Conta como ocorrência (1) e gera alerta informativo ao atendente.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status, motivo_cancelamento, cancelado_em)
VALUES (14, 'consulta', 3, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 12 DAY), '10:00:00'), 'cancelamento_tardio', 'paciente',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 12 DAY), '07:00:00'));
SET @ag_e1 = LAST_INSERT_ID();

INSERT INTO historico_ocorrencias (id_paciente, id_agendamento, tipo, data_ocorrencia)
VALUES (14, @ag_e1, 'cancelamento_tardio', TIMESTAMP(DATE_SUB(@hoje, INTERVAL 12 DAY), '07:00:00'));

INSERT INTO alertas (id_paciente, tipo, mensagem, ativo)
VALUES (14, 'informativo', 'Cancelamento tardio (menos de 24 horas de antecedência): 1 ocorrência.', TRUE);

-- ---------------------------------------------------------------------
-- CENÁRIO F: CANCELAMENTO AUTOMÁTICO POR DUPLICIDADE
-- Paciente 15 (Fernando Barros): consultou na Ortopedia às 10:00 e tinha outra
-- vaga na mesma especialidade no mesmo dia, às 14:00. O sistema cancelou a
-- segunda e liberou a vaga. NÃO é falta, NÃO é cancelamento tardio, sem alerta.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (15, 'consulta', 6, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 3 DAY), '10:00:00'), 'realizado');
SET @ag_f1 = LAST_INSERT_ID();

INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status, motivo_cancelamento, cancelado_em)
VALUES (15, 'consulta', 6, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 3 DAY), '14:00:00'), 'cancelado', 'duplicidade',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 3 DAY), '10:35:00'));
SET @ag_f2 = LAST_INSERT_ID();

INSERT INTO consultas (id_agendamento, observacoes, diagnostico, encerrada_em)
VALUES (@ag_f1, 'Dor no joelho direito (dado fictício).', 'Tendinite leve (dado fictício).',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 3 DAY), '10:30:00'));

-- ---------------------------------------------------------------------
-- CENÁRIO G: CONSULTA REALIZADA ZERA O CONTADOR
-- Paciente 9 (Bruno Carvalho): faltou há 50 dias (alerta informativo), depois
-- compareceu há 20 dias. O contador voltou a zero e o alerta deu baixa.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (9, 'consulta', 6, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 50 DAY), '10:00:00'), 'faltou');
SET @ag_g1 = LAST_INSERT_ID();

INSERT INTO historico_ocorrencias (id_paciente, id_agendamento, tipo, data_ocorrencia)
VALUES (9, @ag_g1, 'faltou', TIMESTAMP(DATE_SUB(@hoje, INTERVAL 50 DAY), '23:59:00'));

INSERT INTO alertas (id_paciente, tipo, mensagem, ativo)
VALUES (9, 'informativo', 'Paciente faltou a uma consulta (1 ocorrência).', FALSE);

INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (9, 'consulta', 6, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 20 DAY), '10:00:00'), 'realizado');
SET @ag_g2 = LAST_INSERT_ID();

INSERT INTO consultas (id_agendamento, observacoes, diagnostico, encerrada_em)
VALUES (@ag_g2, 'Dor lombar (dado fictício).', 'Lombalgia mecânica (dado fictício).',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 20 DAY), '10:30:00'));

-- ---------------------------------------------------------------------
-- CENÁRIO H: CANCELAMENTO COM 24 HORAS OU MAIS NÃO É FALTA
-- Paciente 24 (Carla Mendes): cancelou 3 dias antes. Sem ocorrência, sem alerta.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status, motivo_cancelamento, cancelado_em)
VALUES (24, 'consulta', 3, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 5 DAY), '15:00:00'), 'cancelado', 'paciente',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 8 DAY), '09:00:00'));

-- ---------------------------------------------------------------------
-- CENÁRIO I: CONSULTA -> PEDIDO DE EXAME -> EXAME REALIZADO -> RETORNO
-- Paciente 16 (Sônia Batista): consulta no Clínico há 10 dias, pedido de
-- Hemograma, exame feito há 7 dias, e retorno marcado para quarta (próxima semana).
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (16, 'consulta', 1, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 10 DAY), '09:00:00'), 'realizado');
SET @ag_i1 = LAST_INSERT_ID();

INSERT INTO consultas (id_agendamento, observacoes, diagnostico, encerrada_em)
VALUES (@ag_i1, 'Cansaço frequente (dado fictício).', 'Investigação em andamento (dado fictício).',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 10 DAY), '09:30:00'));
SET @cons_i1 = LAST_INSERT_ID();

INSERT INTO pedidos_exame (id_consulta, id_tipo_exame, status)
VALUES (@cons_i1, (SELECT id_tipo_exame FROM tipos_exame WHERE nome = 'Hemograma'), 'realizado');
SET @ped_i1 = LAST_INSERT_ID();

INSERT INTO agendamentos (id_paciente, tipo, id_tipo_exame, id_pedido_exame, data_hora, status)
VALUES (16, 'exame', (SELECT id_tipo_exame FROM tipos_exame WHERE nome = 'Hemograma'), @ped_i1,
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 7 DAY), '07:30:00'), 'realizado');

INSERT INTO exames (id_consulta, id_tipo_exame, resultado, data_exame)
VALUES (@cons_i1, (SELECT id_tipo_exame FROM tipos_exame WHERE nome = 'Hemograma'),
        'Valores dentro da referência (dado fictício).', TIMESTAMP(DATE_SUB(@hoje, INTERVAL 7 DAY), '07:30:00'));

-- Retorno ao mesmo médico, indicado pelo médico (exceção à regra dos 7 dias)
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status, retorno, id_agendamento_origem)
VALUES (16, 'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 2 DAY), '09:30:00'), 'marcado', TRUE, @ag_i1);

-- ---------------------------------------------------------------------
-- CENÁRIO J: PEDIDO DE EXAME COM EXAME JÁ MARCADO
-- Paciente 18 (Beatriz Moraes): consulta no Clínico há 3 dias, pedido de Raio-X,
-- exame marcado para quarta (próxima semana). O exame não tem médico.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (18, 'consulta', 1, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 3 DAY), '08:00:00'), 'realizado');
SET @ag_j1 = LAST_INSERT_ID();

INSERT INTO consultas (id_agendamento, observacoes, diagnostico, encerrada_em)
VALUES (@ag_j1, 'Queda com dor no punho (dado fictício).', 'Suspeita de fratura (dado fictício).',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 3 DAY), '08:30:00'));
SET @cons_j1 = LAST_INSERT_ID();

INSERT INTO pedidos_exame (id_consulta, id_tipo_exame, status)
VALUES (@cons_j1, (SELECT id_tipo_exame FROM tipos_exame WHERE nome = 'Raio-X'), 'agendado');
SET @ped_j1 = LAST_INSERT_ID();

INSERT INTO agendamentos (id_paciente, tipo, id_tipo_exame, id_pedido_exame, data_hora, status)
VALUES (18, 'exame', (SELECT id_tipo_exame FROM tipos_exame WHERE nome = 'Raio-X'), @ped_j1,
        TIMESTAMP(DATE_ADD(@seg, INTERVAL 2 DAY), '07:30:00'), 'marcado');

-- ---------------------------------------------------------------------
-- CENÁRIO K: ALTA AMBULATORIAL
-- Paciente 17 (Igor Freitas): consulta na Ortopedia há 20 dias, com alta.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (17, 'consulta', 6, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 20 DAY), '14:00:00'), 'realizado');
SET @ag_k1 = LAST_INSERT_ID();

INSERT INTO consultas (id_agendamento, observacoes, diagnostico, encerrada_em)
VALUES (@ag_k1, 'Reavaliação pós-tratamento (dado fictício).', 'Recuperação completa (dado fictício).',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 20 DAY), '14:30:00'));
SET @cons_k1 = LAST_INSERT_ID();

INSERT INTO altas (id_consulta, data_alta, observacoes)
VALUES (@cons_k1, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 20 DAY), '14:30:00'), 'Alta ambulatorial (dado fictício).');

-- Contadores de ocorrências consecutivas dos cenários acima
-- (cenários D, G e demais pacientes: 0, que é o valor padrão)
UPDATE pacientes SET ocorrencias_consecutivas = 1 WHERE id_paciente = 10;
UPDATE pacientes SET ocorrencias_consecutivas = 2 WHERE id_paciente = 11;
UPDATE pacientes SET ocorrencias_consecutivas = 3 WHERE id_paciente = 12;
UPDATE pacientes SET ocorrencias_consecutivas = 1 WHERE id_paciente = 14;

-- Auditoria dos cenários (ações automáticas são do usuário 'sistema')
INSERT INTO log_acoes (id_usuario, acao, tabela_afetada, registro_id, data_hora, detalhes) VALUES
(@sis, 'MARCAR_FALTA',           'agendamentos', @ag_a1, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 20 DAY), '23:59:05'), 'Job automático: marcado -> faltou'),
(@sis, 'MARCAR_FALTA',           'agendamentos', @ag_c3, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 5 DAY),  '23:59:05'), 'Job automático: marcado -> faltou'),
(@sis, 'CRIAR_BLOQUEIO',         'bloqueios',    @blq_c, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 5 DAY),  '23:59:10'), 'Bloqueio de 3 meses: 3 ocorrências consecutivas'),
(@sis, 'CANCELAR_DUPLICIDADE',   'agendamentos', @ag_f2, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 3 DAY),  '10:35:00'), 'Paciente já atendido na especialidade no dia; vaga das 14:00 liberada'),
(@sup, 'LIBERAR_BLOQUEIO',       'bloqueios',    @blq_d, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 2 DAY),  '09:15:00'), 'Liberação antecipada com justificativa do supervisor');


-- =====================================================================
-- 6. AGENDAMENTOS DA PRÓXIMA SEMANA (consultas marcadas)
-- Todos respeitam: sexo biológico e idade da especialidade, turno do médico,
-- blocos de 30 minutos, uma consulta por especialidade por dia e
-- no máximo uma consulta por paciente por horário.
-- Vagas que ficam sem paciente servem para testar a busca de vagas livres.
-- =====================================================================

INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status) VALUES
-- segunda
(3,  'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '08:00:00'), 'marcado'),
(5,  'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '08:30:00'), 'marcado'),
(8,  'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '09:00:00'), 'marcado'),
(1,  'consulta', 2, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '08:00:00'), 'marcado'),
(2,  'consulta', 2, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '08:30:00'), 'marcado'),
(19, 'consulta', 2, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '09:00:00'), 'marcado'),
(4,  'consulta', 3, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '08:00:00'), 'marcado'),
(6,  'consulta', 3, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '08:30:00'), 'marcado'),
(38, 'consulta', 3, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '09:00:00'), 'marcado'),
(7,  'consulta', 4, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '14:00:00'), 'marcado'),
(37, 'consulta', 4, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '14:30:00'), 'marcado'),
(25, 'consulta', 4, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '15:00:00'), 'marcado'),
(33, 'consulta', 5, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '14:00:00'), 'marcado'),
(26, 'consulta', 5, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '14:30:00'), 'marcado'),
(29, 'consulta', 5, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '15:00:00'), 'marcado'),
(9,  'consulta', 6, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '14:00:00'), 'marcado'),
(20, 'consulta', 6, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '14:30:00'), 'marcado'),
(24, 'consulta', 6, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '15:00:00'), 'marcado'),
-- terça
(13, 'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '14:00:00'), 'marcado'),
(22, 'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '14:30:00'), 'marcado'),
(27, 'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '15:00:00'), 'marcado'),
(36, 'consulta', 2, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '14:00:00'), 'marcado'),
(28, 'consulta', 3, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '14:00:00'), 'marcado'),
(30, 'consulta', 3, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '14:30:00'), 'marcado'),
(11, 'consulta', 4, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '08:00:00'), 'marcado'),
(31, 'consulta', 4, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '08:30:00'), 'marcado'),
(34, 'consulta', 5, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '08:00:00'), 'marcado'),
(23, 'consulta', 5, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '08:30:00'), 'marcado'),
(39, 'consulta', 6, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '08:00:00'), 'marcado'),
(40, 'consulta', 6, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '08:30:00'), 'marcado'),
-- quarta (o retorno da paciente 16 às 09:30 e o exame da paciente 18 já foram inseridos acima)
(10, 'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 2 DAY), '08:00:00'), 'marcado'),
(14, 'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 2 DAY), '08:30:00'), 'marcado'),
(32, 'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 2 DAY), '09:00:00'), 'marcado'),
(18, 'consulta', 3, TIMESTAMP(DATE_ADD(@seg, INTERVAL 2 DAY), '08:00:00'), 'marcado'),
(21, 'consulta', 4, TIMESTAMP(DATE_ADD(@seg, INTERVAL 2 DAY), '14:00:00'), 'marcado'),
(35, 'consulta', 4, TIMESTAMP(DATE_ADD(@seg, INTERVAL 2 DAY), '14:30:00'), 'marcado'),
(17, 'consulta', 5, TIMESTAMP(DATE_ADD(@seg, INTERVAL 2 DAY), '14:00:00'), 'marcado'),
-- quinta
(15, 'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 3 DAY), '14:00:00'), 'marcado'),
(29, 'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 3 DAY), '14:30:00'), 'marcado'),
(25, 'consulta', 5, TIMESTAMP(DATE_ADD(@seg, INTERVAL 3 DAY), '08:00:00'), 'marcado'),
(22, 'consulta', 6, TIMESTAMP(DATE_ADD(@seg, INTERVAL 3 DAY), '08:00:00'), 'marcado'),
-- sexta
(24, 'consulta', 1, TIMESTAMP(DATE_ADD(@seg, INTERVAL 4 DAY), '08:00:00'), 'marcado'),
(34, 'consulta', 3, TIMESTAMP(DATE_ADD(@seg, INTERVAL 4 DAY), '08:00:00'), 'marcado');


-- ---------------------------------------------------------------------
-- 6B. CONSULTAS FUTURAS DOS PACIENTES NOVOS 46 A 50 (sem histórico)
-- Cada uma respeita sexo biológico, idade, turno do médico e blocos de 30 min.
-- Os pacientes 41 a 45 ficam SEM agendamento de propósito.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status) VALUES
(49, 'consulta', 8, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '08:00:00'), 'marcado'),  -- Cardiologia (2ª médica), segunda
(48, 'consulta', 7, TIMESTAMP(DATE_ADD(@seg, INTERVAL 0 DAY), '14:00:00'), 'marcado'),  -- Clínico (2º médico), segunda
(50, 'consulta', 2, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '14:30:00'), 'marcado'),  -- Pediatria, terça
(46, 'consulta', 3, TIMESTAMP(DATE_ADD(@seg, INTERVAL 1 DAY), '15:00:00'), 'marcado'),  -- Ginecologia, terça
(47, 'consulta', 4, TIMESTAMP(DATE_ADD(@seg, INTERVAL 2 DAY), '15:00:00'), 'marcado');  -- Urologia, quarta


-- =====================================================================
-- 7. HISTÓRICO VARIADO PARA PACIENTES ANTIGOS (passado + consulta futura)
-- Todos têm consulta marcada na próxima semana (seção 6). O passado fica
-- sempre a 10 dias ou mais de hoje, para não colidir com a regra dos 7 dias.
-- ---------------------------------------------------------------------
-- CENÁRIO L: Paciente 3 (Pedro Lima): consulta realizada e um cancelamento
-- com 24 horas ou mais de antecedência (sem ocorrência), no Clínico (médico 1).
-- Consulta futura: segunda, 08:00, com o mesmo médico (mais de 7 dias depois).
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (3, 'consulta', 1, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 21 DAY), '09:00:00'), 'realizado');
SET @ag_l1 = LAST_INSERT_ID();

INSERT INTO consultas (id_agendamento, observacoes, diagnostico, encerrada_em)
VALUES (@ag_l1, 'Check-up de rotina (dado fictício).', 'Sem alterações (dado fictício).',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 21 DAY), '09:30:00'));

INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status, motivo_cancelamento, cancelado_em)
VALUES (3, 'consulta', 1, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 14 DAY), '09:30:00'), 'cancelado', 'paciente',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 17 DAY), '10:00:00'));

-- ---------------------------------------------------------------------
-- CENÁRIO M: Paciente 5 (Carlos Mendes): consulta realizada há 45 dias e depois
-- uma falta há 25 dias (1 ocorrência, alerta informativo), no Clínico (médico 1).
-- Consulta futura: segunda, 08:30.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (5, 'consulta', 1, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 45 DAY), '08:30:00'), 'realizado');
SET @ag_m1 = LAST_INSERT_ID();

INSERT INTO consultas (id_agendamento, observacoes, diagnostico, encerrada_em)
VALUES (@ag_m1, 'Dor de cabeça recorrente (dado fictício).', 'Cefaleia tensional (dado fictício).',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 45 DAY), '09:00:00'));

INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (5, 'consulta', 1, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 25 DAY), '08:30:00'), 'faltou');
SET @ag_m2 = LAST_INSERT_ID();

INSERT INTO historico_ocorrencias (id_paciente, id_agendamento, tipo, data_ocorrencia)
VALUES (5, @ag_m2, 'faltou', TIMESTAMP(DATE_SUB(@hoje, INTERVAL 25 DAY), '23:59:00'));

INSERT INTO alertas (id_paciente, tipo, mensagem, ativo)
VALUES (5, 'informativo', 'Paciente faltou a uma consulta (1 ocorrência).', TRUE);

UPDATE pacientes SET ocorrencias_consecutivas = 1 WHERE id_paciente = 5;

INSERT INTO log_acoes (id_usuario, acao, tabela_afetada, registro_id, data_hora, detalhes)
VALUES (@sis, 'MARCAR_FALTA', 'agendamentos', @ag_m2, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 25 DAY), '23:59:05'), 'Job automático: marcado -> faltou');

-- ---------------------------------------------------------------------
-- CENÁRIO N: Paciente 7 (José Oliveira, sexo biológico masculino): consulta
-- realizada na Urologia há 30 dias, com PEDIDO DE PSA ainda SOLICITADO (sem exame
-- marcado). Serve para testar o agendamento de exame e a regra do PSA.
-- Consulta futura: segunda, 14:00, com o mesmo médico.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (7, 'consulta', 4, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 30 DAY), '14:00:00'), 'realizado');
SET @ag_n1 = LAST_INSERT_ID();

INSERT INTO consultas (id_agendamento, observacoes, diagnostico, encerrada_em)
VALUES (@ag_n1, 'Acompanhamento de rotina (dado fictício).', 'Rastreamento solicitado (dado fictício).',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 30 DAY), '14:30:00'));
SET @cons_n1 = LAST_INSERT_ID();

INSERT INTO pedidos_exame (id_consulta, id_tipo_exame, status)
VALUES (@cons_n1, (SELECT id_tipo_exame FROM tipos_exame WHERE nome = 'PSA'), 'solicitado');

-- ---------------------------------------------------------------------
-- CENÁRIO O: Paciente 8 (Maria Fernandes): consulta realizada na Cardiologia há
-- 18 dias, com PEDIDO DE ELETROCARDIOGRAMA ainda SOLICITADO (sem exame marcado).
-- Consulta futura no Clínico: segunda, 09:00 (outra especialidade).
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status)
VALUES (8, 'consulta', 5, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 18 DAY), '14:30:00'), 'realizado');
SET @ag_o1 = LAST_INSERT_ID();

INSERT INTO consultas (id_agendamento, observacoes, diagnostico, encerrada_em)
VALUES (@ag_o1, 'Palpitações ocasionais (dado fictício).', 'Investigação em andamento (dado fictício).',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 18 DAY), '15:00:00'));
SET @cons_o1 = LAST_INSERT_ID();

INSERT INTO pedidos_exame (id_consulta, id_tipo_exame, status)
VALUES (@cons_o1, (SELECT id_tipo_exame FROM tipos_exame WHERE nome = 'Eletrocardiograma'), 'solicitado');

-- ---------------------------------------------------------------------
-- CENÁRIO P: Paciente 6 (Fernanda Rocha): cancelou com 3 dias de antecedência
-- uma consulta de Ginecologia há 10 dias (não é falta, sem ocorrência).
-- Consulta futura: segunda, 08:30, com o mesmo médico.
-- ---------------------------------------------------------------------
INSERT INTO agendamentos (id_paciente, tipo, id_medico, data_hora, status, motivo_cancelamento, cancelado_em)
VALUES (6, 'consulta', 3, TIMESTAMP(DATE_SUB(@hoje, INTERVAL 10 DAY), '08:30:00'), 'cancelado', 'paciente',
        TIMESTAMP(DATE_SUB(@hoje, INTERVAL 13 DAY), '10:00:00'));



SELECT 'perfis' AS tabela, COUNT(*) AS linhas FROM perfis
UNION ALL SELECT 'usuarios', COUNT(*) FROM usuarios
UNION ALL SELECT 'pacientes', COUNT(*) FROM pacientes
UNION ALL SELECT 'medicos', COUNT(*) FROM medicos
UNION ALL SELECT 'agenda_medica', COUNT(*) FROM agenda_medica
UNION ALL SELECT 'agendamentos', COUNT(*) FROM agendamentos
UNION ALL SELECT 'consultas', COUNT(*) FROM consultas
UNION ALL SELECT 'pedidos_exame', COUNT(*) FROM pedidos_exame
UNION ALL SELECT 'exames', COUNT(*) FROM exames
UNION ALL SELECT 'altas', COUNT(*) FROM altas
UNION ALL SELECT 'historico_ocorrencias', COUNT(*) FROM historico_ocorrencias
UNION ALL SELECT 'bloqueios', COUNT(*) FROM bloqueios
UNION ALL SELECT 'alertas', COUNT(*) FROM alertas
UNION ALL SELECT 'log_acoes', COUNT(*) FROM log_acoes;