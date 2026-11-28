-- =====================================================================
-- 01_schema.sql
-- Sistema Ambulatorial: estrutura do banco de dados (versão 2)
--
-- Cria o banco do zero, já na versão final. Não contém dados
-- (os dados fictícios ficam no 02_seed.sql).
--
-- Requer MySQL 8.0.16 ou superior: a partir dessa versão o MySQL
-- passa a APLICAR as regras CHECK (nas anteriores ele as ignora).
-- =====================================================================

CREATE DATABASE IF NOT EXISTS hospital_ambulatorial CHARACTER SET utf8mb4;
USE hospital_ambulatorial;


-- =====================================================================
-- 1. TABELAS
-- A ordem importa: uma tabela só pode referenciar (FK) tabelas que já existem.
-- =====================================================================

CREATE TABLE perfis (
    id_perfil INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE pacientes (
    id_paciente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    nome_social VARCHAR(150),
    cpf CHAR(11) NOT NULL UNIQUE,
    sexo_biologico ENUM('F','M') NOT NULL,
    genero VARCHAR(50),
    data_nascimento DATE NOT NULL,
    -- Contador de ocorrências consecutivas (faltou + cancelamento tardio).
    -- Zera quando uma consulta é realizada, quando o bloqueio termina
    -- ou quando o supervisor libera o bloqueio antes do prazo.
    ocorrencias_consecutivas INT NOT NULL DEFAULT 0,
    criado_em DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE especialidades (
    id_especialidade INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    permite_sexo ENUM('F','M','AMBOS') DEFAULT 'AMBOS',
    idade_minima INT NULL,
    idade_maxima INT NULL,
    criado_em DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tipos_exame (
    id_tipo_exame INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT,
    permite_sexo ENUM('F','M','AMBOS') NOT NULL DEFAULT 'AMBOS',
    idade_minima INT NULL,
    idade_maxima INT NULL,
    criado_em DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_tipos_exame_idade
    CHECK (idade_minima IS NULL OR idade_maxima IS NULL OR idade_minima <= idade_maxima)
);

CREATE TABLE medicos (
    id_medico INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    crm VARCHAR(20) NOT NULL UNIQUE,
    id_especialidade INT NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_medicos_especialidades
    FOREIGN KEY (id_especialidade) REFERENCES especialidades(id_especialidade)
);

CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    senha_hash VARCHAR(255) NOT NULL,
    id_perfil INT NOT NULL,
    -- Preenchido apenas para usuários com perfil MEDICO (no máximo um login por médico).
    id_medico INT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_usuarios_medico UNIQUE (id_medico),
    CONSTRAINT fk_usuarios_perfis
    FOREIGN KEY (id_perfil) REFERENCES perfis(id_perfil),
    CONSTRAINT fk_usuarios_medicos
    FOREIGN KEY (id_medico) REFERENCES medicos(id_medico)
);

CREATE TABLE agenda_medica (
    id_agenda INT AUTO_INCREMENT PRIMARY KEY,
    id_medico INT NOT NULL,
    data DATE NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fim TIME NOT NULL,
    disponivel BOOLEAN DEFAULT TRUE,

    CONSTRAINT fk_agenda_medica_medicos
    FOREIGN KEY (id_medico) REFERENCES medicos(id_medico)
);

CREATE TABLE agendamentos (
    id_agendamento INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    tipo ENUM('consulta','exame') NOT NULL,
    id_medico INT NULL,
    id_tipo_exame INT NULL,
    data_hora DATETIME NOT NULL,
    status ENUM('marcado','cancelado','cancelamento_tardio','realizado','faltou') NOT NULL DEFAULT 'marcado',
    motivo_cancelamento ENUM('paciente','duplicidade') NULL,
    cancelado_em DATETIME NULL,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Coluna calculada: vale a data/hora só enquanto o agendamento está 'marcado',
    -- senão fica NULL. É ela que faz as UNIQUE abaixo ignorarem agendamentos
    -- cancelados, realizados ou com falta (o MySQL aceita vários NULL numa UNIQUE).
    data_hora_ativa DATETIME
        GENERATED ALWAYS AS (CASE WHEN status = 'marcado' THEN data_hora ELSE NULL END) STORED,

    -- Retorno: consulta indicada pelo médico, ligada ao agendamento de origem.
    retorno BOOLEAN NOT NULL DEFAULT FALSE,
    id_agendamento_origem INT NULL,
    -- Todo agendamento de exame nasce de um pedido de exame feito pelo médico.
    -- (A chave estrangeira deste campo é criada mais abaixo, ver seção 2.)
    id_pedido_exame INT NULL,

    -- Um paciente não tem dois agendamentos ativos no mesmo horário.
    CONSTRAINT uq_agendamentos_paciente_ativo UNIQUE (id_paciente, data_hora_ativa),
    -- Um médico não tem dois agendamentos ativos no mesmo horário (concorrência).
    CONSTRAINT uq_agendamentos_medico_ativo UNIQUE (id_medico, data_hora_ativa),

    CONSTRAINT fk_agendamentos_pacientes
    FOREIGN KEY (id_paciente) REFERENCES pacientes(id_paciente),
    CONSTRAINT fk_agendamentos_medicos
    FOREIGN KEY (id_medico) REFERENCES medicos(id_medico),
    CONSTRAINT fk_agendamentos_tipos_exame
    FOREIGN KEY (id_tipo_exame) REFERENCES tipos_exame(id_tipo_exame),
    CONSTRAINT fk_agendamentos_origem
    FOREIGN KEY (id_agendamento_origem) REFERENCES agendamentos(id_agendamento),

    -- Cancelado exige motivo e data; os demais status não podem tê-los.
    CONSTRAINT ck_agendamentos_cancelamento CHECK (
        (status IN ('cancelado','cancelamento_tardio')
            AND cancelado_em IS NOT NULL AND motivo_cancelamento IS NOT NULL)
        OR
        (status NOT IN ('cancelado','cancelamento_tardio')
            AND cancelado_em IS NULL AND motivo_cancelamento IS NULL)
    ),
    -- Consulta exige médico; exame exige tipo de exame e pedido (e não tem médico).
    CONSTRAINT ck_agendamentos_tipo CHECK (
        (tipo = 'consulta' AND id_medico IS NOT NULL
            AND id_tipo_exame IS NULL AND id_pedido_exame IS NULL)
        OR
        (tipo = 'exame' AND id_tipo_exame IS NOT NULL
            AND id_medico IS NULL AND id_pedido_exame IS NOT NULL)
    ),
    -- Retorno só existe para consulta e precisa apontar para o agendamento de origem.
    CONSTRAINT ck_agendamentos_retorno CHECK (
        retorno = FALSE OR (tipo = 'consulta' AND id_agendamento_origem IS NOT NULL)
    ),
    -- Consultas só em blocos de 30 minutos (:00 ou :30).
    CONSTRAINT ck_agendamentos_slot_30min CHECK (
        tipo <> 'consulta' OR (MINUTE(data_hora) IN (0, 30) AND SECOND(data_hora) = 0)
    )
);

CREATE TABLE consultas (
    id_consulta INT AUTO_INCREMENT PRIMARY KEY,
    id_agendamento INT NOT NULL UNIQUE,
    observacoes TEXT,
    diagnostico TEXT,
    encerrada_em DATETIME NULL,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_consultas_agendamentos
    FOREIGN KEY (id_agendamento) REFERENCES agendamentos(id_agendamento)
);

-- O médico pede o exame durante a consulta.
CREATE TABLE pedidos_exame (
    id_pedido_exame INT AUTO_INCREMENT PRIMARY KEY,
    id_consulta INT NOT NULL,
    id_tipo_exame INT NOT NULL,
    status ENUM('solicitado','agendado','realizado','cancelado') NOT NULL DEFAULT 'solicitado',
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_pedidos_exame_consultas
    FOREIGN KEY (id_consulta) REFERENCES consultas(id_consulta),
    CONSTRAINT fk_pedidos_exame_tipos
    FOREIGN KEY (id_tipo_exame) REFERENCES tipos_exame(id_tipo_exame)
);

CREATE TABLE exames (
    id_exame INT AUTO_INCREMENT PRIMARY KEY,
    id_consulta INT NOT NULL,
    id_tipo_exame INT NOT NULL,
    resultado TEXT,
    data_exame DATETIME NOT NULL,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_exames_consultas
    FOREIGN KEY (id_consulta) REFERENCES consultas(id_consulta),
    CONSTRAINT fk_exames_tipos_exame
    FOREIGN KEY (id_tipo_exame) REFERENCES tipos_exame(id_tipo_exame)
);

-- Alta ambulatorial: registra o encerramento do tratamento em uma consulta.
CREATE TABLE altas (
    id_alta INT AUTO_INCREMENT PRIMARY KEY,
    id_consulta INT NOT NULL UNIQUE,
    data_alta DATETIME NOT NULL,
    observacoes TEXT,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_altas_consultas
    FOREIGN KEY (id_consulta) REFERENCES consultas(id_consulta)
);

-- Histórico das ocorrências de cada paciente (faltou e cancelamento tardio).
CREATE TABLE historico_ocorrencias (
    id_ocorrencia INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    id_agendamento INT NOT NULL,
    tipo ENUM('faltou','cancelamento_tardio') NOT NULL DEFAULT 'faltou',
    data_ocorrencia DATETIME NOT NULL,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_historico_ocorrencias_pacientes
    FOREIGN KEY (id_paciente) REFERENCES pacientes(id_paciente),
    CONSTRAINT fk_historico_ocorrencias_agendamentos
    FOREIGN KEY (id_agendamento) REFERENCES agendamentos(id_agendamento)
);

-- Bloqueios de agendamento. A liberação antecipada exige supervisor, data e justificativa.
CREATE TABLE bloqueios (
    id_bloqueio INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim_prevista DATE NOT NULL,
    motivo VARCHAR(100) NOT NULL DEFAULT 'ocorrencias consecutivas',
    status ENUM('ativo','encerrado','liberado') NOT NULL DEFAULT 'ativo',
    id_usuario_liberacao INT NULL,
    liberado_em DATETIME NULL,
    observacao_liberacao TEXT NULL,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_bloqueios_pacientes
    FOREIGN KEY (id_paciente) REFERENCES pacientes(id_paciente),
    CONSTRAINT fk_bloqueios_usuarios
    FOREIGN KEY (id_usuario_liberacao) REFERENCES usuarios(id_usuario),
    CONSTRAINT ck_bloqueios_periodo
    CHECK (data_fim_prevista > data_inicio),
    CONSTRAINT ck_bloqueios_liberacao CHECK (
        status <> 'liberado'
        OR (id_usuario_liberacao IS NOT NULL
            AND liberado_em IS NOT NULL
            AND observacao_liberacao IS NOT NULL)
    )
);

CREATE TABLE alertas (
    id_alerta INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    tipo ENUM('informativo','advertencia','bloqueio') NOT NULL,
    mensagem TEXT NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_alertas_pacientes
    FOREIGN KEY (id_paciente) REFERENCES pacientes(id_paciente)
);

-- Auditoria. Ações automáticas são registradas pelo usuário 'sistema'.
CREATE TABLE log_acoes (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    acao VARCHAR(100) NOT NULL,
    tabela_afetada VARCHAR(100) NOT NULL,
    registro_id INT,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    detalhes TEXT,

    CONSTRAINT fk_log_acoes_usuarios
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
);


-- =====================================================================
-- 2. REFERÊNCIA CIRCULAR
-- agendamentos -> pedidos_exame -> consultas -> agendamentos.
-- Uma tabela não pode referenciar outra que ainda não existe, então esta
-- chave estrangeira é criada depois que as três tabelas já existem.
-- =====================================================================

ALTER TABLE agendamentos
    ADD CONSTRAINT fk_agendamentos_pedido_exame
    FOREIGN KEY (id_pedido_exame) REFERENCES pedidos_exame(id_pedido_exame);


-- =====================================================================
-- 3. ÍNDICES
-- (Os índices das UNIQUE e das chaves estrangeiras já são criados pelo MySQL.)
-- =====================================================================

CREATE INDEX idx_agendamento_data ON agendamentos(data_hora);
CREATE INDEX idx_agendamento_status ON agendamentos(status);
CREATE INDEX idx_exame_consulta ON exames(id_consulta);
CREATE INDEX idx_historico_paciente ON historico_ocorrencias(id_paciente);
CREATE INDEX idx_historico_agendamento ON historico_ocorrencias(id_agendamento);
CREATE INDEX idx_bloqueios_paciente ON bloqueios(id_paciente, status);
CREATE INDEX idx_log_acoes_usuario ON log_acoes(id_usuario);
CREATE INDEX idx_log_acoes_data_hora ON log_acoes(data_hora);


-- =====================================================================
-- 4. VIEWS
-- =====================================================================

-- Pacientes bloqueados agora: bloqueio ativo e ainda dentro do prazo.
-- O paciente só pode agendar a partir do dia seguinte ao fim do bloqueio.
CREATE OR REPLACE VIEW v_pacientes_bloqueados AS
SELECT p.id_paciente, p.nome, b.id_bloqueio, b.data_inicio, b.data_fim_prevista
FROM pacientes p
JOIN bloqueios b ON b.id_paciente = p.id_paciente
WHERE b.status = 'ativo'
  AND b.data_fim_prevista >= CURDATE();

-- Vagas livres: blocos de 30 minutos dos turnos da agenda médica que ainda não
-- têm consulta marcada, de agora em diante. O último bloco do turno começa 30
-- minutos antes do fim (turno 08:00-10:00: 08:00, 08:30, 09:00 e 09:30).
-- Um agendamento cancelado, realizado ou com falta NÃO ocupa o bloco.
CREATE OR REPLACE VIEW v_vagas_livres AS
WITH RECURSIVE blocos AS (
    SELECT am.id_medico, am.data, am.hora_inicio AS horario, am.hora_fim
    FROM agenda_medica am
    WHERE am.disponivel = TRUE
      AND ADDTIME(am.hora_inicio, '00:30:00') <= am.hora_fim
    UNION ALL
    SELECT b.id_medico, b.data, ADDTIME(b.horario, '00:30:00'), b.hora_fim
    FROM blocos b
    WHERE ADDTIME(b.horario, '01:00:00') <= b.hora_fim
)
SELECT m.id_medico,
       m.nome AS medico,
       e.nome AS especialidade,
       b.data,
       b.horario,
       TIMESTAMP(b.data, b.horario) AS data_hora
FROM blocos b
JOIN medicos m ON m.id_medico = b.id_medico
JOIN especialidades e ON e.id_especialidade = m.id_especialidade
LEFT JOIN agendamentos a
       ON a.id_medico = b.id_medico
      AND a.data_hora_ativa = TIMESTAMP(b.data, b.horario)
WHERE a.id_agendamento IS NULL
  AND m.ativo = TRUE
  AND TIMESTAMP(b.data, b.horario) >= NOW();

-- Histórico do paciente: todos os agendamentos (consultas e exames) com médico,
-- especialidade, diagnóstico e motivo de cancelamento. O resultado dos exames
-- será incluído quando a tabela exames passar a apontar para o pedido (fase da API).
-- Faltas e cancelamentos tardios também estão na tabela historico_ocorrencias.
CREATE OR REPLACE VIEW v_historico_paciente AS
SELECT a.id_paciente,
       p.nome AS paciente,
       a.id_agendamento,
       a.tipo,
       a.data_hora,
       a.status,
       a.motivo_cancelamento,
       a.retorno,
       m.nome AS medico,
       e.nome AS especialidade,
       te.nome AS tipo_exame,
       c.observacoes,
       c.diagnostico
FROM agendamentos a
JOIN pacientes p ON p.id_paciente = a.id_paciente
LEFT JOIN medicos m ON m.id_medico = a.id_medico
LEFT JOIN especialidades e ON e.id_especialidade = m.id_especialidade
LEFT JOIN tipos_exame te ON te.id_tipo_exame = a.id_tipo_exame
LEFT JOIN consultas c ON c.id_agendamento = a.id_agendamento;


USE hospital_ambulatorial;

SELECT TABLE_TYPE, COUNT(*) AS qtd
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'hospital_ambulatorial'
GROUP BY TABLE_TYPE;

USE hospital_ambulatorial;
SELECT COUNT(*) AS pacientes FROM pacientes;
