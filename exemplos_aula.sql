-- ============================================================================
-- AULA 22 - GATILHOS (TRIGGERS) NO MYSQL - EXEMPLOS DE AULA
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Validando uma inserção em Estoque (BEFORE INSERT)
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS empresa.validar_estoque;

DELIMITER $$
CREATE TRIGGER IF NOT EXISTS empresa.validar_estoque
BEFORE INSERT ON empresa.Estoque
FOR EACH ROW
BEGIN
    IF NEW.quantidade < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A quantidade em estoque não pode ser negativa.';
    END IF;
END$$
DELIMITER ;

-- Teste de inserção (deve disparar erro devido à quantidade negativa):
INSERT INTO empresa.Estoque (id_produto, cnpj_filial, preco, quantidade, validade)
VALUES (1, '10101010000110', 8.50, -1, '2027-12-31');


-- ----------------------------------------------------------------------------
-- 2. Validando alterações em Estoque (BEFORE UPDATE)
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS empresa.validar_atualizacao_estoque;

DELIMITER $$
CREATE TRIGGER IF NOT EXISTS empresa.validar_atualizacao_estoque
BEFORE UPDATE ON empresa.Estoque
FOR EACH ROW
BEGIN
    IF NEW.quantidade < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A quantidade em estoque não pode ser negativa.';
    END IF;
END$$
DELIMITER ;

-- Teste de atualização (deve disparar erro devido à quantidade negativa):
UPDATE empresa.Estoque
SET    quantidade = -1
WHERE  id_produto = 1
AND    cnpj_filial = '10101010000110';


-- ----------------------------------------------------------------------------
-- 3. Exemplos de AFTER INSERT, AFTER UPDATE, BEFORE DELETE e AFTER DELETE
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS ClienteTriggerExemplo;
CREATE TABLE IF NOT EXISTS ClienteTriggerExemplo (
    id INT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

DROP TABLE IF EXISTS AuditoriaTriggerExemplo;
CREATE TABLE IF NOT EXISTS AuditoriaTriggerExemplo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    evento VARCHAR(20) NOT NULL,
    cliente_id INT NOT NULL,
    nome_antigo VARCHAR(100),
    nome_novo VARCHAR(100),
    registrado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- AFTER INSERT
DROP TRIGGER IF EXISTS exemplo_cliente_depois_inserir;

DELIMITER $$
CREATE TRIGGER IF NOT EXISTS exemplo_cliente_depois_inserir
AFTER INSERT ON ClienteTriggerExemplo
FOR EACH ROW
BEGIN
    INSERT INTO AuditoriaTriggerExemplo (evento, cliente_id, nome_novo)
    VALUES ('INSERT', NEW.id, NEW.nome);
END$$
DELIMITER ;

-- AFTER UPDATE
DROP TRIGGER IF EXISTS exemplo_cliente_depois_atualizar;

DELIMITER $$
CREATE TRIGGER IF NOT EXISTS exemplo_cliente_depois_atualizar
AFTER UPDATE ON ClienteTriggerExemplo
FOR EACH ROW
BEGIN
    INSERT INTO AuditoriaTriggerExemplo (evento, cliente_id, nome_antigo, nome_novo)
    VALUES ('UPDATE', NEW.id, OLD.nome, NEW.nome);
END$$
DELIMITER ;

-- BEFORE DELETE
DROP TRIGGER IF EXISTS exemplo_cliente_antes_excluir;

DELIMITER $$
CREATE TRIGGER IF NOT EXISTS exemplo_cliente_antes_excluir
BEFORE DELETE ON ClienteTriggerExemplo
FOR EACH ROW
BEGIN
    INSERT INTO AuditoriaTriggerExemplo (evento, cliente_id, nome_antigo)
    VALUES ('BEFORE DELETE', OLD.id, OLD.nome);
END$$
DELIMITER ;

-- AFTER DELETE
DROP TRIGGER IF EXISTS exemplo_cliente_depois_excluir;

DELIMITER $$
CREATE TRIGGER IF NOT EXISTS exemplo_cliente_depois_excluir
AFTER DELETE ON ClienteTriggerExemplo
FOR EACH ROW
BEGIN
    INSERT INTO AuditoriaTriggerExemplo (evento, cliente_id, nome_antigo)
    VALUES ('AFTER DELETE', OLD.id, OLD.nome);
END$$
DELIMITER ;

-- Comandos para disparar cada evento:
-- Dispara o AFTER INSERT.
INSERT INTO ClienteTriggerExemplo (id, nome)
VALUES (1, 'Ana');

-- Dispara o AFTER UPDATE.
UPDATE ClienteTriggerExemplo
SET nome = 'Ana Silva'
WHERE id = 1;

-- Dispara o BEFORE DELETE e, em seguida, o AFTER DELETE.
DELETE FROM ClienteTriggerExemplo
WHERE id = 1;

-- Consulta os registros produzidos pelos gatilhos:
SELECT evento, cliente_id, nome_antigo, nome_novo,
       DATE_FORMAT(registrado_em, '%Y-%m-%d %H:%i:%s') AS registrado_em
FROM AuditoriaTriggerExemplo
ORDER BY id;


-- ----------------------------------------------------------------------------
-- 4. Consultando e Removendo Triggers
-- ----------------------------------------------------------------------------
SHOW TRIGGERS;

SHOW CREATE TRIGGER empresa.validar_estoque;

DROP TRIGGER IF EXISTS empresa.validar_estoque;
DROP TRIGGER IF EXISTS empresa.validar_atualizacao_estoque;
DROP TRIGGER IF EXISTS empresa.exemplo_cliente_depois_inserir;
DROP TRIGGER IF EXISTS empresa.exemplo_cliente_depois_atualizar;
DROP TRIGGER IF EXISTS empresa.exemplo_cliente_antes_excluir;
DROP TRIGGER IF EXISTS empresa.exemplo_cliente_depois_excluir;

SHOW TRIGGERS;
