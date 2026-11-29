-- =====================================================
-- Projeto Integrado - Modelagem de Dados (UNIFEOB)
-- Dados FICTÍCIOS para o estúdio de tatuagem
-- =====================================================

USE estudio_tatuagem;

-- =====================================================
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE Atendimento_Material;
TRUNCATE TABLE Pagamento;
TRUNCATE TABLE Atendimento;
TRUNCATE TABLE Agendamento;
TRUNCATE TABLE Material;
TRUNCATE TABLE Estilo;
TRUNCATE TABLE Servico;
TRUNCATE TABLE Tatuador;
TRUNCATE TABLE Cliente;
SET FOREIGN_KEY_CHECKS = 1;

-- -----------------------------------------------------
-- Cadastros básicos
-- -----------------------------------------------------
INSERT INTO Tatuador (nome, especialidade, percentual_comissao) VALUES
('Rafael Mendes',  'Realismo e blackwork',     50.00),
('Camila Duarte',  'Fineline e aquarela',      50.00),
('Bruno Alves',    'Old school e neotradicional', 45.00);

INSERT INTO Estilo (nome) VALUES
('Realismo'),
('Blackwork'),
('Fineline'),
('Old school'),
('Neotradicional'),
('Aquarela'),
('Geométrico'),
('Lettering');

INSERT INTO Servico (nome, tipo, preco_base) VALUES
('Tatuagem pequena', 'tatuagem',  250.00),
('Tatuagem média',   'tatuagem',  500.00),
('Tatuagem grande',  'tatuagem', 1000.00),
('Retoque',          'retoque',   120.00),
('Cobertura',        'cobertura', 900.00);

INSERT INTO Material (nome, categoria, custo_unitario, estoque_atual) VALUES
('Tinta preta 30ml',        'tinta',       35.00,  12),
('Tinta colorida 30ml',     'tinta',       42.00,  20),
('Agulha RL 3',             'agulha',       4.50, 150),
('Agulha RL 7',             'agulha',       5.00, 120),
('Agulha Magnum 9',         'agulha',       6.50,  90),
('Luvas nitrílicas (par)',  'descartável',  1.80, 300),
('Filme PVC protetor',      'descartável',  3.00, 100),
('Pomada cicatrizante',     'cuidado',      2.50, 140),
('Papel transfer (folha)',  'estêncil',     1.20, 200),
('Bico descartável',        'descartável',  2.80, 160);

INSERT INTO Cliente (nome, telefone, data_nascimento, data_cadastro) VALUES
('Ana Beatriz Souza',     '(19) 99001-0101', '1998-04-12', '2025-03-10'),
('Lucas Ferreira',        '(19) 99001-0102', '1995-09-30', '2025-03-22'),
('Mariana Costa',         '(19) 99001-0103', '2001-01-18', '2025-04-05'),
('Gabriel Oliveira',      '(19) 99001-0104', '1993-11-02', '2025-04-19'),
('Juliana Lima',          '(19) 99001-0105', '1999-07-25', '2025-05-03'),
('Pedro Henrique Alves',  '(19) 99001-0106', '1990-02-14', '2025-05-17'),
('Larissa Martins',       '(19) 99001-0107', '2000-12-05', '2025-06-01'),
('Rafael Pereira',        '(19) 99001-0108', '1996-06-21', '2025-06-14'),
('Camila Rodrigues',      '(19) 99001-0109', '1997-03-09', '2025-06-28'),
('Thiago Santos',         '(19) 99001-0110', '1992-10-16', '2025-07-12'),
('Beatriz Carvalho',      '(19) 99001-0111', '2002-08-27', '2025-07-26'),
('Matheus Ribeiro',       '(19) 99001-0112', '1994-05-08', '2025-08-09'),
('Isabela Gomes',         '(19) 99001-0113', '1999-12-31', '2025-08-23'),
('Felipe Barbosa',        '(19) 99001-0114', '1991-01-22', '2025-09-06'),
('Amanda Rocha',          '(19) 99001-0115', '2000-09-13', '2025-09-20'),
('Gustavo Nunes',         '(19) 99001-0116', '1989-04-03', '2025-10-04'),
('Letícia Araújo',        '(19) 99001-0117', '2001-11-19', '2025-10-18'),
('Vinícius Cardoso',      '(19) 99001-0118', '1998-02-26', '2025-11-01'),
('Fernanda Dias',         '(19) 99001-0119', '1995-07-07', '2025-11-15'),
('Leonardo Moreira',      '(19) 99001-0120', '1993-03-29', '2025-11-29'),
('Bruna Teixeira',        '(19) 99001-0121', '2003-06-10', '2025-12-06'),
('Rodrigo Mendes',        '(19) 99001-0122', '1988-10-23', '2025-12-13'),
('Carolina Freitas',      '(19) 99001-0123', '1997-08-15', '2025-12-20'),
('Daniel Castro',         '(19) 99001-0124', '1996-01-04', '2025-12-22'),
('Paula Monteiro',        '(19) 99001-0125', '2000-05-30', '2025-12-28');

-- -----------------------------------------------------
-- Agendamentos: 160 ao longo de 2026 (jan a nov)
-- -----------------------------------------------------
INSERT INTO Agendamento (data_hora, status, observacoes, id_cliente, id_tatuador)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 160
)
SELECT
    DATE_ADD(DATE_ADD('2026-01-05 00:00:00', INTERVAL (n * 2 + MOD(n, 3)) DAY),
             INTERVAL (10 + MOD(n * 3, 7)) HOUR),
    CASE
        WHEN MOD(n, 10) = 0 THEN 'cancelado'
        WHEN MOD(n, 14) = 0 THEN 'faltou'
        ELSE 'realizado'
    END,
    CASE WHEN MOD(n, 5) = 0 THEN 'Cliente trouxe referência' ELSE NULL END,
    1 + MOD(n * 7, 25),
    1 + MOD(n, 3)
FROM seq
ORDER BY n;

-- -----------------------------------------------------
-- Atendimentos: um para cada agendamento realizado
-- -----------------------------------------------------
INSERT INTO Atendimento
    (data_atendimento, local_corpo, tamanho_cm, duracao_horas, valor_cobrado,
     id_agendamento, id_servico, id_estilo)
SELECT
    DATE(x.data_hora),
    ELT(1 + MOD(x.id_agendamento * 7, 10),
        'Antebraço', 'Braço', 'Costela', 'Panturrilha', 'Coxa',
        'Ombro', 'Costas', 'Pescoço', 'Mão', 'Tornozelo'),
    CASE x.id_servico
        WHEN 1 THEN 5  + MOD(x.id_agendamento, 4)
        WHEN 2 THEN 10 + MOD(x.id_agendamento, 6)
        WHEN 3 THEN 18 + MOD(x.id_agendamento, 9)
        WHEN 4 THEN 4  + MOD(x.id_agendamento, 5)
        ELSE        20 + MOD(x.id_agendamento, 10)
    END,
    CASE x.id_servico
        WHEN 1 THEN 1 + 0.5 * MOD(x.id_agendamento, 2)
        WHEN 2 THEN 2 + 0.5 * MOD(x.id_agendamento, 3)
        WHEN 3 THEN 4 + MOD(x.id_agendamento, 4)
        WHEN 4 THEN 1
        ELSE        5 + MOD(x.id_agendamento, 3)
    END,
    s.preco_base + 20 * MOD(x.id_agendamento, 5),
    x.id_agendamento,
    x.id_servico,
    x.id_estilo
FROM (
    SELECT
        a.id_agendamento,
        a.data_hora,
        CASE MOD(a.id_agendamento, 10)
            WHEN 0 THEN 1 WHEN 1 THEN 1
            WHEN 2 THEN 2 WHEN 3 THEN 2 WHEN 4 THEN 2
            WHEN 5 THEN 3
            WHEN 6 THEN 4 WHEN 7 THEN 4
            WHEN 8 THEN 5
            ELSE 2
        END AS id_servico,
        CASE MOD(a.id_agendamento, 13)
            WHEN 0 THEN 1 WHEN 1 THEN 1 WHEN 2 THEN 1
            WHEN 3 THEN 2 WHEN 4 THEN 2
            WHEN 5 THEN 3 WHEN 6 THEN 3 WHEN 7 THEN 3
            WHEN 8 THEN 4 WHEN 9 THEN 4
            WHEN 10 THEN 5
            WHEN 11 THEN 6
            ELSE 7 + MOD(a.id_agendamento, 2)
        END AS id_estilo
    FROM Agendamento a
    WHERE a.status = 'realizado'
) x
JOIN Servico s ON s.id_servico = x.id_servico
ORDER BY x.id_agendamento;

-- -----------------------------------------------------
-- Pagamentos
-- Valor >= 500: sinal de 30% (3 dias antes) + restante no dia
-- Valor <  500: pagamento integral no dia
-- -----------------------------------------------------
INSERT INTO Pagamento (valor, forma_pagamento, data_pagamento, tipo, id_atendimento)
SELECT
    ROUND(valor_cobrado * 0.3, 2),
    ELT(1 + MOD(id_atendimento, 6),
        'Pix', 'Pix', 'Pix', 'Cartão de crédito', 'Dinheiro', 'Cartão de débito'),
    DATE_SUB(data_atendimento, INTERVAL 3 DAY),
    'sinal',
    id_atendimento
FROM Atendimento
WHERE valor_cobrado >= 500;

INSERT INTO Pagamento (valor, forma_pagamento, data_pagamento, tipo, id_atendimento)
SELECT
    valor_cobrado - ROUND(valor_cobrado * 0.3, 2),
    ELT(1 + MOD(id_atendimento + 1, 6),
        'Pix', 'Pix', 'Pix', 'Cartão de crédito', 'Dinheiro', 'Cartão de débito'),
    data_atendimento,
    'restante',
    id_atendimento
FROM Atendimento
WHERE valor_cobrado >= 500;

INSERT INTO Pagamento (valor, forma_pagamento, data_pagamento, tipo, id_atendimento)
SELECT
    valor_cobrado,
    ELT(1 + MOD(id_atendimento, 6),
        'Pix', 'Pix', 'Pix', 'Cartão de crédito', 'Dinheiro', 'Cartão de débito'),
    data_atendimento,
    'integral',
    id_atendimento
FROM Atendimento
WHERE valor_cobrado < 500;

-- -----------------------------------------------------
-- Materiais usados em cada atendimento
-- -----------------------------------------------------
INSERT INTO Atendimento_Material (id_atendimento, id_material, quantidade_usada)
SELECT id_atendimento, 6, 1 FROM Atendimento
UNION ALL
SELECT id_atendimento, 7, 1 FROM Atendimento
UNION ALL
SELECT id_atendimento, 8, 1 FROM Atendimento
UNION ALL
SELECT id_atendimento, 9, 1 FROM Atendimento
UNION ALL
SELECT id_atendimento, 10, 1 FROM Atendimento
UNION ALL
SELECT id_atendimento, 1,
    CASE id_servico
        WHEN 1 THEN 0.20
        WHEN 2 THEN 0.40
        WHEN 3 THEN 1.00
        WHEN 4 THEN 0.10
        ELSE        1.50
    END
FROM Atendimento
UNION ALL
SELECT id_atendimento, 2, 0.50
FROM Atendimento
WHERE id_estilo IN (4, 5, 6)
UNION ALL
SELECT id_atendimento,
    CASE
        WHEN id_servico IN (1, 4) THEN 3
        WHEN id_servico = 2       THEN 4
        ELSE                           5
    END,
    CASE WHEN id_servico IN (3, 5) THEN 2 ELSE 1 END
FROM Atendimento;

-- -----------------------------------------------------
-- Conferência: quantidade de linhas por tabela
-- -----------------------------------------------------
SELECT 'Cliente' AS tabela, COUNT(*) AS linhas FROM Cliente
UNION ALL SELECT 'Tatuador', COUNT(*) FROM Tatuador
UNION ALL SELECT 'Estilo', COUNT(*) FROM Estilo
UNION ALL SELECT 'Servico', COUNT(*) FROM Servico
UNION ALL SELECT 'Material', COUNT(*) FROM Material
UNION ALL SELECT 'Agendamento', COUNT(*) FROM Agendamento
UNION ALL SELECT 'Atendimento', COUNT(*) FROM Atendimento
UNION ALL SELECT 'Pagamento', COUNT(*) FROM Pagamento
UNION ALL SELECT 'Atendimento_Material', COUNT(*) FROM Atendimento_Material;