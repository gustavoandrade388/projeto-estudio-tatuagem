-- =====================================================
-- Projeto Integrado - Modelagem de Dados (UNIFEOB)
-- Modelo físico: estúdio de tatuagem
-- SGBD: MySQL 8
-- =====================================================

DROP DATABASE IF EXISTS estudio_tatuagem;
CREATE DATABASE estudio_tatuagem
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE estudio_tatuagem;

-- -----------------------------------------------------
-- Tabelas independentes
-- -----------------------------------------------------
CREATE TABLE Cliente (
    id_cliente       INT AUTO_INCREMENT PRIMARY KEY,
    nome             VARCHAR(100) NOT NULL,
    telefone         VARCHAR(20),
    data_nascimento  DATE,
    data_cadastro    DATE NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Tatuador (
    id_tatuador          INT AUTO_INCREMENT PRIMARY KEY,
    nome                 VARCHAR(100) NOT NULL,
    especialidade        VARCHAR(60),
    percentual_comissao  DECIMAL(5,2) NOT NULL DEFAULT 0,
    CHECK (percentual_comissao BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE Servico (
    id_servico  INT AUTO_INCREMENT PRIMARY KEY,
    nome        VARCHAR(80) NOT NULL,
    tipo        VARCHAR(40) NOT NULL,
    preco_base  DECIMAL(10,2) NOT NULL,
    CHECK (preco_base >= 0)
) ENGINE=InnoDB;

CREATE TABLE Estilo (
    id_estilo  INT AUTO_INCREMENT PRIMARY KEY,
    nome       VARCHAR(60) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Material (
    id_material     INT AUTO_INCREMENT PRIMARY KEY,
    nome            VARCHAR(100) NOT NULL,
    categoria       VARCHAR(40),
    custo_unitario  DECIMAL(10,2) NOT NULL,
    estoque_atual   INT NOT NULL DEFAULT 0,
    CHECK (custo_unitario >= 0),
    CHECK (estoque_atual >= 0)
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Tabelas com chaves estrangeiras
-- -----------------------------------------------------
CREATE TABLE Agendamento (
    id_agendamento  INT AUTO_INCREMENT PRIMARY KEY,
    data_hora       DATETIME NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'agendado',
    observacoes     VARCHAR(255),
    id_cliente      INT NOT NULL,
    id_tatuador     INT NOT NULL,
    CONSTRAINT fk_agendamento_cliente
        FOREIGN KEY (id_cliente)  REFERENCES Cliente (id_cliente),
    CONSTRAINT fk_agendamento_tatuador
        FOREIGN KEY (id_tatuador) REFERENCES Tatuador (id_tatuador),
    CONSTRAINT ck_agendamento_status
        CHECK (status IN ('agendado', 'realizado', 'cancelado', 'faltou'))
) ENGINE=InnoDB;

CREATE TABLE Atendimento (
    id_atendimento    INT AUTO_INCREMENT PRIMARY KEY,
    data_atendimento  DATE NOT NULL,
    local_corpo       VARCHAR(60),
    tamanho_cm        DECIMAL(5,1),
    duracao_horas     DECIMAL(4,1),
    valor_cobrado     DECIMAL(10,2) NOT NULL,
    id_agendamento    INT NOT NULL UNIQUE,
    id_servico        INT NOT NULL,
    id_estilo         INT NOT NULL,
    CONSTRAINT fk_atendimento_agendamento
        FOREIGN KEY (id_agendamento) REFERENCES Agendamento (id_agendamento),
    CONSTRAINT fk_atendimento_servico
        FOREIGN KEY (id_servico) REFERENCES Servico (id_servico),
    CONSTRAINT fk_atendimento_estilo
        FOREIGN KEY (id_estilo) REFERENCES Estilo (id_estilo),
    CHECK (valor_cobrado >= 0)
) ENGINE=InnoDB;

CREATE TABLE Pagamento (
    id_pagamento     INT AUTO_INCREMENT PRIMARY KEY,
    valor            DECIMAL(10,2) NOT NULL,
    forma_pagamento  VARCHAR(30) NOT NULL,
    data_pagamento   DATE NOT NULL,
    tipo             VARCHAR(20) NOT NULL,
    id_atendimento   INT NOT NULL,
    CONSTRAINT fk_pagamento_atendimento
        FOREIGN KEY (id_atendimento) REFERENCES Atendimento (id_atendimento),
    CONSTRAINT ck_pagamento_tipo
        CHECK (tipo IN ('sinal', 'restante', 'integral')),
    CHECK (valor > 0)
) ENGINE=InnoDB;

-- Tabela do relacionamento N:N entre Atendimento e Material
CREATE TABLE Atendimento_Material (
    id_atendimento    INT NOT NULL,
    id_material       INT NOT NULL,
    quantidade_usada  DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (id_atendimento, id_material),
    CONSTRAINT fk_am_atendimento
        FOREIGN KEY (id_atendimento) REFERENCES Atendimento (id_atendimento),
    CONSTRAINT fk_am_material
        FOREIGN KEY (id_material) REFERENCES Material (id_material),
    CHECK (quantidade_usada > 0)
) ENGINE=InnoDB;
