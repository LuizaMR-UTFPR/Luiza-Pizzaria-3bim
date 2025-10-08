-- Criando o schema e configurando o search_path
SET search_path TO public;

-- =======================
-- Tabela pessoa (clientes, funcionários, gerentes)
-- =======================
CREATE TABLE pessoa (
  id_pessoa SERIAL PRIMARY KEY,
  nome_pessoa VARCHAR(50) NOT NULL,
  email_pessoa VARCHAR(70) NOT NULL UNIQUE,
  senha_pessoa VARCHAR(32) NOT NULL,
  telefone_pessoa VARCHAR(20),
  primeiro_acesso_pessoa BOOLEAN NOT NULL DEFAULT TRUE,
  data_nascimento TIMESTAMP DEFAULT NULL
);

-- =======================
-- Tabela cliente
-- =======================
CREATE TABLE cliente (
  pessoa_id_pessoa INTEGER PRIMARY KEY,
  endereco_cliente VARCHAR(100) NOT NULL
);

-- =======================
-- Tabela funcionario
-- =======================
CREATE TABLE funcionario (
  pessoa_id_pessoa INTEGER PRIMARY KEY,
  cargo_funcionario VARCHAR(45) NOT NULL,
  salario_funcionario NUMERIC(10,2) NOT NULL
);

-- =======================
-- Tabela gerente
-- =======================
CREATE TABLE gerente (
  pessoa_id_pessoa INTEGER PRIMARY KEY
);

-- =======================
-- Tabela pizza
-- =======================
CREATE TABLE pizza (
  id_pizza SERIAL PRIMARY KEY,
  nome_pizza VARCHAR(50) NOT NULL,
  descricao_pizza VARCHAR(255),
  preco_pizza NUMERIC(10,2) NOT NULL
);

-- =======================
-- Tabela sabor
-- =======================
CREATE TABLE sabor (
  id_sabor SERIAL PRIMARY KEY,
  nome_sabor VARCHAR(50) NOT NULL,
  descricao_sabor VARCHAR(255)
);

-- =======================
-- Relacionamento pizza x sabor (N:N)
-- =======================
CREATE TABLE pizza_has_sabor (
  pizza_id_pizza INTEGER NOT NULL,
  sabor_id_sabor INTEGER NOT NULL,
  PRIMARY KEY (pizza_id_pizza, sabor_id_sabor)
);

-- =======================
-- Tabela pedido
-- =======================
CREATE TABLE pedido (
  id_pedido SERIAL PRIMARY KEY,
  cliente_pessoa_id_pessoa INTEGER NOT NULL,
  data_pedido TIMESTAMP NOT NULL DEFAULT NOW(),
  status_pedido VARCHAR(20) NOT NULL DEFAULT 'Pendente',
  valor_total NUMERIC(10,2) NOT NULL
);

-- =======================
-- Relacionamento pedido x pizza (N:N)
-- =======================
CREATE TABLE pedido_has_pizza (
  pedido_id_pedido INTEGER NOT NULL,
  pizza_id_pizza INTEGER NOT NULL,
  quantidade INTEGER NOT NULL DEFAULT 1,
  PRIMARY KEY (pedido_id_pedido, pizza_id_pizza)
);

-- =======================
-- CONSTRAINTS
-- =======================
ALTER TABLE cliente ADD CONSTRAINT fk_cliente_pessoa
  FOREIGN KEY (pessoa_id_pessoa)
  REFERENCES pessoa (id_pessoa)
  ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE funcionario ADD CONSTRAINT fk_funcionario_pessoa
  FOREIGN KEY (pessoa_id_pessoa)
  REFERENCES pessoa (id_pessoa)
  ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE gerente ADD CONSTRAINT fk_gerente_pessoa
  FOREIGN KEY (pessoa_id_pessoa)
  REFERENCES pessoa (id_pessoa)
  ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE pizza_has_sabor ADD CONSTRAINT fk_pizza_sabor_pizza
  FOREIGN KEY (pizza_id_pizza)
  REFERENCES pizza (id_pizza)
  ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE pizza_has_sabor ADD CONSTRAINT fk_pizza_sabor_sabor
  FOREIGN KEY (sabor_id_sabor)
  REFERENCES sabor (id_sabor)
  ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE pedido ADD CONSTRAINT fk_pedido_cliente
  FOREIGN KEY (cliente_pessoa_id_pessoa)
  REFERENCES cliente (pessoa_id_pessoa)
  ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE pedido_has_pizza ADD CONSTRAINT fk_pedido_pizza_pedido
  FOREIGN KEY (pedido_id_pedido)
  REFERENCES pedido (id_pedido)
  ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE pedido_has_pizza ADD CONSTRAINT fk_pedido_pizza_pizza
  FOREIGN KEY (pizza_id_pizza)
  REFERENCES pizza (id_pizza)
  ON DELETE CASCADE ON UPDATE CASCADE;

-- =======================
-- INSERTS EXEMPLO
-- =======================

-- Pessoas (clientes e funcionários)
INSERT INTO pessoa (nome_pessoa, email_pessoa, senha_pessoa, telefone_pessoa, data_nascimento) VALUES
('Ana Souza', 'ana@email.com', 'senha123', '11999990000', '1995-05-10'),
('Bruno Lima', 'bruno@email.com', 'senha234', '11988887777', '1988-08-20'),
('Carlos Oliveira', 'carlos@email.com', 'senha345', '11977776666', '1980-01-15');

-- Clientes
INSERT INTO cliente (pessoa_id_pessoa, endereco_cliente) VALUES
(1, 'Rua das Flores, 123'),
(2, 'Av. Paulista, 1000');

-- Funcionário
INSERT INTO funcionario (pessoa_id_pessoa, cargo_funcionario, salario_funcionario) VALUES
(3, 'Pizzaiolo', 2500.00);

-- Gerente
INSERT INTO gerente (pessoa_id_pessoa) VALUES
(3);

-- Sabores
INSERT INTO sabor (nome_sabor, descricao_sabor) VALUES
('Mussarela', 'Queijo mussarela derretido'),
('Calabresa', 'Calabresa fatiada com cebola'),
('Portuguesa', 'Presunto, ovo, cebola, azeitona e ervilha');

-- Pizzas
INSERT INTO pizza (nome_pizza, descricao_pizza, preco_pizza) VALUES
('Pizza Mussarela', 'Pizza simples de queijo', 40.00),
('Pizza Calabresa', 'Pizza de calabresa com cebola', 45.00);

-- Relacionamento pizza x sabor
INSERT INTO pizza_has_sabor (pizza_id_pizza, sabor_id_sabor) VALUES
(1, 1), -- Mussarela
(2, 2); -- Calabresa

-- Pedido
INSERT INTO pedido (cliente_pessoa_id_pessoa, valor_total) VALUES
(1, 85.00);

-- Pedido x Pizza
INSERT INTO pedido_has_pizza (pedido_id_pedido, pizza_id_pizza, quantidade) VALUES
(1, 1, 1),
(1, 2, 1);

---------------------------------------------------------------------------------------
-- DROP TABLE --
---------------------------------------------------------------------------------------
DROP TABLE IF EXISTS pedido_has_pizza CASCADE;

CREATE TABLE pedido_has_pizza (
  pedido_id_pedido INTEGER NOT NULL,
  pizza_id_pizza INTEGER NOT NULL,
  quantidade INTEGER NOT NULL DEFAULT 1,
  nome_pizza VARCHAR(50) NOT NULL,
  preco_unitario NUMERIC(10,2) NOT NULL,
  valor_total_item NUMERIC(10,2) NOT NULL,
  PRIMARY KEY (pedido_id_pedido, pizza_id_pizza),
  CONSTRAINT fk_pedido_pizza_pedido FOREIGN KEY (pedido_id_pedido)
    REFERENCES pedido (id_pedido)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_pedido_pizza_pizza FOREIGN KEY (pizza_id_pizza)
    REFERENCES pizza (id_pizza)
    ON DELETE CASCADE ON UPDATE CASCADE
);

DROP TABLE pedido CASCADE;
DROP TABLE pedido_has_pizza CASCADE;

-- Tabela pedido
CREATE TABLE pedido (
  id_pedido SERIAL PRIMARY KEY,
  cliente_pessoa_id_pessoa INTEGER NOT NULL,
  valor_total NUMERIC(10,2) NOT NULL,
  status_pedido VARCHAR(50) DEFAULT 'Pendente',
  data_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela pedido_has_pizza (relacionamento N:N entre pedido e pizza)
CREATE TABLE pedido_has_pizza (
  pedido_id_pedido INTEGER NOT NULL,
  pizza_id_pizza INTEGER NOT NULL,
  quantidade INTEGER NOT NULL DEFAULT 1,
  PRIMARY KEY (pedido_id_pedido, pizza_id_pizza),
  FOREIGN KEY (pedido_id_pedido) REFERENCES pedido (id_pedido) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (pizza_id_pizza) REFERENCES pizza (id_pizza) ON DELETE CASCADE ON UPDATE CASCADE
);