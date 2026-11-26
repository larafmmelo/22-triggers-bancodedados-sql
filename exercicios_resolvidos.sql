-- ============================================================================
-- AULA 22 - GATILHOS (TRIGGERS) NO MYSQL - EXERCÍCIOS RESOLVIDOS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. No banco de uma agência de viagens, crie um gatilho BEFORE INSERT para
-- impedir que uma reserva de viagem tenha preço negativo.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS agencia_viagens.validar_preco_reserva;

DELIMITER $$
CREATE TRIGGER agencia_viagens.validar_preco_reserva
BEFORE INSERT ON agencia_viagens.Reserva
FOR EACH ROW
BEGIN
    IF NEW.preco < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O preço da reserva não pode ser negativo.';
    END IF;
END$$
DELIMITER ;


-- ----------------------------------------------------------------------------
-- 2. No banco de uma farmácia, faça um gatilho rejeitar a inclusão de um
-- medicamento cuja quantidade inicial em estoque seja menor que zero.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS farmacia.validar_estoque_inicial_medicamento;

DELIMITER $$
CREATE TRIGGER farmacia.validar_estoque_inicial_medicamento
BEFORE INSERT ON farmacia.Medicamento
FOR EACH ROW
BEGIN
    IF NEW.quantidade_estoque < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A quantidade inicial em estoque do medicamento não pode ser negativa.';
    END IF;
END$$
DELIMITER ;


-- ----------------------------------------------------------------------------
-- 3. Crie um gatilho de validação para impedir que um caixa de supermercado
-- registre uma venda sem identificador de cliente quando essa informação for
-- obrigatória.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS supermercado.validar_cliente_venda;

DELIMITER $$
CREATE TRIGGER supermercado.validar_cliente_venda
BEFORE INSERT ON supermercado.Venda
FOR EACH ROW
BEGIN
    IF NEW.cliente_obrigatorio = TRUE AND NEW.id_cliente IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O identificador do cliente é obrigatório para esta venda.';
    END IF;
END$$
DELIMITER ;


-- ----------------------------------------------------------------------------
-- 4. Crie um gatilho BEFORE UPDATE que impeça a alteração do código de barras
-- de um produto já cadastrado no banco de um supermercado.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS supermercado.impedir_alteracao_codigo_barras;

DELIMITER $$
CREATE TRIGGER supermercado.impedir_alteracao_codigo_barras
BEFORE UPDATE ON supermercado.Produto
FOR EACH ROW
BEGIN
    IF NEW.codigo_barras <> OLD.codigo_barras THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Não é permitido alterar o código de barras de um produto já cadastrado.';
    END IF;
END$$
DELIMITER ;


-- ----------------------------------------------------------------------------
-- 5. No banco de um supermercado, registre em uma tabela de auditoria as
-- mudanças de endereço de um fornecedor usando OLD e NEW.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS supermercado.auditar_endereco_fornecedor;

DELIMITER $$
CREATE TRIGGER supermercado.auditar_endereco_fornecedor
AFTER UPDATE ON supermercado.Fornecedor
FOR EACH ROW
BEGIN
    IF OLD.endereco <> NEW.endereco THEN
        INSERT INTO supermercado.AuditoriaFornecedor (id_fornecedor, endereco_antigo, endereco_novo, data_alteracao)
        VALUES (NEW.id, OLD.endereco, NEW.endereco, CURRENT_TIMESTAMP);
    END IF;
END$$
DELIMITER ;


-- ----------------------------------------------------------------------------
-- 6. Como um gatilho, registre a data e o identificador do lote sempre que uma
-- linha de lote de uma padaria for excluída.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS padaria.auditar_exclusao_lote;

DELIMITER $$
CREATE TRIGGER padaria.auditar_exclusao_lote
AFTER DELETE ON padaria.Lote
FOR EACH ROW
BEGIN
    INSERT INTO padaria.AuditoriaLoteExcluido (id_lote, data_exclusao)
    VALUES (OLD.id, CURRENT_TIMESTAMP);
END$$
DELIMITER ;


-- ----------------------------------------------------------------------------
-- 7. No banco de uma agência de viagens, escreva um trigger AFTER INSERT que
-- registre cada novo item de uma reserva em uma tabela de histórico.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS agencia_viagens.registrar_historico_item_reserva;

DELIMITER $$
CREATE TRIGGER agencia_viagens.registrar_historico_item_reserva
AFTER INSERT ON agencia_viagens.ItemReserva
FOR EACH ROW
BEGIN
    INSERT INTO agencia_viagens.HistoricoItemReserva (id_item_reserva, id_reserva, descricao, registrado_em)
    VALUES (NEW.id, NEW.id_reserva, NEW.descricao, CURRENT_TIMESTAMP);
END$$
DELIMITER ;


-- ----------------------------------------------------------------------------
-- 8. No banco de uma agência de viagens, faça um BEFORE UPDATE que valide que
-- a data de retorno de uma viagem não antecede a data de ida.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS agencia_viagens.validar_datas_viagem;

DELIMITER $$
CREATE TRIGGER agencia_viagens.validar_datas_viagem
BEFORE UPDATE ON agencia_viagens.Viagem
FOR EACH ROW
BEGIN
    IF NEW.data_retorno < NEW.data_ida THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A data de retorno não pode ser anterior à data de ida.';
    END IF;
END$$
DELIMITER ;


-- ----------------------------------------------------------------------------
-- 9. Em uma tabela de movimentação de uma farmácia, rejeite um débito que
-- resulte em estoque negativo.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS farmacia.validar_debito_estoque;

DELIMITER $$
CREATE TRIGGER farmacia.validar_debito_estoque
BEFORE INSERT ON farmacia.MovimentacaoEstoque
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;

    IF NEW.tipo_movimentacao = 'DEBITO' THEN
        SELECT quantidade_estoque INTO v_estoque_atual
        FROM farmacia.Medicamento
        WHERE id = NEW.id_medicamento;

        IF (v_estoque_atual - NEW.quantidade) < 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Saldo em estoque insuficiente para realizar o débito.';
        END IF;
    END IF;
END$$
DELIMITER ;


-- ----------------------------------------------------------------------------
-- 10. Crie um gatilho AFTER UPDATE que registre o preço antigo e o novo preço
-- de um produto de supermercado, mas somente quando o preço mudar.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS supermercado.auditar_preco_produto;

DELIMITER $$
CREATE TRIGGER supermercado.auditar_preco_produto
AFTER UPDATE ON supermercado.Produto
FOR EACH ROW
BEGIN
    IF OLD.preco <> NEW.preco THEN
        INSERT INTO supermercado.HistoricoPrecoProduto (id_produto, preco_antigo, preco_novo, data_alteracao)
        VALUES (NEW.id, OLD.preco, NEW.preco, CURRENT_TIMESTAMP);
    END IF;
END$$
DELIMITER ;


-- ----------------------------------------------------------------------------
-- 11. Explique a diferença entre BEFORE INSERT e AFTER INSERT.
-- ----------------------------------------------------------------------------
/*
RESPOSTA:
- BEFORE INSERT: É disparado ANTES da nova linha ser efetivamente gravada na
  tabela. Permite validar os dados de entrada (lançando erros via SIGNAL) e
  modificar os valores que serão inseridos usando SET NEW.coluna = valor.
- AFTER INSERT: É disparado DEPOIS que a nova linha já foi gravada na tabela
  (e passou pelas restrições de chave primária, NOT NULL, etc.). Os valores de
  NEW são apenas para leitura e o momento é ideal para registrar logs/auditoria
  ou propagar atualizações para outras tabelas.
*/


-- ----------------------------------------------------------------------------
-- 12. Para um gatilho BEFORE DELETE, indique qual pseudotabela (NEW / OLD)
-- contém os valores da linha removida.
-- ----------------------------------------------------------------------------
/*
RESPOSTA:
A pseudotabela OLD contém os valores da linha que está prestes a ser removida
(somente leitura). A pseudotabela NEW não está disponível em eventos DELETE.
*/


-- ----------------------------------------------------------------------------
-- 13. Indique quais pseudotabelas (NEW / OLD) estão disponíveis em um trigger
-- AFTER UPDATE.
-- ----------------------------------------------------------------------------
/*
RESPOSTA:
Ambas as pseudotabelas (OLD e NEW) estão disponíveis:
- OLD: contém os valores anteriores da linha antes da atualização (somente leitura).
- NEW: contém os valores novos após a atualização (em AFTER UPDATE, também
  somente leitura).
*/


-- ----------------------------------------------------------------------------
-- 14. Explique por que FOR EACH ROW é executado mais de uma vez quando uma
-- instrução atualiza várias linhas.
-- ----------------------------------------------------------------------------
/*
RESPOSTA:
No MySQL, os gatilhos operam em nível de linha (FOR EACH ROW), e não em nível de
instrução. Isso significa que o banco de dados dispara e executa o bloco do
gatilho individualmente para cada registro afetado pelo comando UPDATE, permitindo
avaliar os valores específicos (OLD e NEW) de cada linha modificada.
*/


-- ----------------------------------------------------------------------------
-- 15. Explique a função de SIGNAL SQLSTATE '45000' em uma regra de validação.
-- ----------------------------------------------------------------------------
/*
RESPOSTA:
SIGNAL SQLSTATE '45000' serve para gerar/lançar intencionalmente uma exceção de
erro genérica definida pela aplicação/usuário. Quando executado dentro de um
gatilho, ele interrompe imediatamente a execução do trigger, cancela a instrução
DML (INSERT, UPDATE ou DELETE) que o disparou e retorna a mensagem de erro
configurada em MESSAGE_TEXT.
*/


-- ----------------------------------------------------------------------------
-- 16. Consulte (apresente) a definição de um gatilho chamado validar_preco_pacote.
-- ----------------------------------------------------------------------------
SHOW CREATE TRIGGER validar_preco_pacote;


-- ----------------------------------------------------------------------------
-- 17. Remova o trigger auditar_movimento_estoque sem excluir a tabela à qual
-- ele pertence.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS auditar_movimento_estoque;


-- ----------------------------------------------------------------------------
-- 18. Explique por que um trigger não deve tentar atualizar a mesma tabela que
-- disparou o evento.
-- ----------------------------------------------------------------------------
/*
RESPOSTA:
O MySQL proíbe que um trigger modifique (via INSERT, UPDATE ou DELETE) a mesma
tabela que o disparou para evitar loops infinitos de recursão (onde um UPDATE
dispara o trigger, que faz outro UPDATE, que dispara o trigger novamente) e
inconsistências de bloqueio/leitura durante a execução da instrução. Se for
necessário alterar valores da própria linha, deve-se usar SET NEW.coluna em um
gatilho BEFORE.
*/


-- ----------------------------------------------------------------------------
-- 19. Analise um sistema com regras de auditoria implementadas em vários
-- gatilhos e proponha como tornar seus efeitos mais fáceis de rastrear.
-- ----------------------------------------------------------------------------
/*
RESPOSTA:
Como gatilhos executam de forma implícita e invisível para quem olha apenas o
código da aplicação, múltiplos triggers espalhados dificultam a manutenção e a
depuração. Para torná-los fáceis de rastrear:
1. Padronizar nomenclaturas (ex: trg_<tabela>_<momento>_<evento>, como
   trg_fornecedor_after_update).
2. Centralizar os registros em uma estrutura de auditoria padronizada contendo
   nome da tabela, evento, ID do registro, usuário/sessão, timestamp e dados
   alterados (antes/depois).
3. Manter a lógica dos triggers pequena e focada apenas na captura da mudança,
   evitando regras de negócio complexas encadeadas.
4. Documentar no dicionário de dados e nos scripts de criação quais tabelas
   possuem gatilhos e quais tabelas de destino eles alimentam.
*/


-- ----------------------------------------------------------------------------
-- 20. Escolha um evento adequado (INSERT, UPDATE ou DELETE) e o momento
-- (BEFORE ou AFTER) para validar e auditar a alteração de uma reserva em uma
-- agência de viagens; justifique a escolha.
-- ----------------------------------------------------------------------------
/*
RESPOSTA:
Como se trata da alteração de uma reserva existente, o evento adequado é UPDATE.
Para atender aos dois objetivos (validar e auditar), o ideal é dividir em dois
momentos:
- BEFORE UPDATE para VALIDAÇÃO: ocorre antes de gravar no banco, permitindo
  bloquear dados inválidos (ex: preço negativo ou data de retorno menor que a
  ida) com SIGNAL SQLSTATE '45000' antes que a alteração seja efetivada.
- AFTER UPDATE para AUDITORIA: ocorre somente após a validação passar e a
  alteração ser confirmada na tabela, garantindo que o histórico registre apenas
  mudanças que realmente ocorreram (comparando OLD e NEW) sem gravar logs de
  operações que falharam.
*/
