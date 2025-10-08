const { query } = require('../database');
const path = require('path');

// Abre a página do CRUD
exports.abrirCrudPedido = (req, res) => {
  res.sendFile(path.join(__dirname, '../../frontend/pedido/pedido.html'));
};

// Lista todos os pedidos
exports.listarPedidos = async (req, res) => {
  try {
    const pedidos = await query('SELECT * FROM pedido ORDER BY id_pedido');
    for (const pedido of pedidos.rows) {
      const itens = await query(
        'SELECT pizza_id_pizza, quantidade FROM pedido_has_pizza WHERE pedido_id_pedido = $1',
        [pedido.id_pedido]
      );
      pedido.pizzas = itens.rows;
    }
    res.json(pedidos.rows);
  } catch (error) {
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
};

// Cria um novo pedido e seus itens
exports.criarPedido = async (req, res) => {
  try {
    const { cliente_pessoa_id_pessoa, valor_total, status_pedido, data_pedido, pizzas } = req.body;
    if (!cliente_pessoa_id_pessoa || !valor_total || !Array.isArray(pizzas) || pizzas.length === 0) {
      return res.status(400).json({ error: 'Dados obrigatórios faltando' });
    }
    const dataPedidoFinal = data_pedido && data_pedido.trim() !== '' ? data_pedido : null;
    const pedidoResult = await query(
      'INSERT INTO pedido (cliente_pessoa_id_pessoa, valor_total, status_pedido, data_pedido) VALUES ($1, $2, $3, $4) RETURNING *',
      [cliente_pessoa_id_pessoa, valor_total, status_pedido ?? 'Pendente', dataPedidoFinal]
    );
    const pedido = pedidoResult.rows[0];
    for (const item of pizzas) {
      await query(
        'INSERT INTO pedido_has_pizza (pedido_id_pedido, pizza_id_pizza, quantidade) VALUES ($1, $2, $3)',
        [pedido.id_pedido, item.pizza_id_pizza, item.quantidade ?? 1]
      );
    }
    res.status(201).json(pedido);
  } catch (error) {
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
};

// Busca um pedido por ID
exports.obterPedido = async (req, res) => {
  try {
    const id = parseInt(req.params.id);
    const pedidoResult = await query('SELECT * FROM pedido WHERE id_pedido = $1', [id]);
    if (pedidoResult.rows.length === 0) {
      return res.status(404).json({ error: 'Pedido não encontrado' });
    }
    const pedido = pedidoResult.rows[0];
    const itens = await query(
      'SELECT pizza_id_pizza, quantidade FROM pedido_has_pizza WHERE pedido_id_pedido = $1',
      [id]
    );
    pedido.pizzas = itens.rows;
    res.json(pedido);
  } catch (error) {
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
};

// Atualiza pedido e seus itens
exports.atualizarPedido = async (req, res) => {
  try {
    const id = parseInt(req.params.id);
    const { cliente_pessoa_id_pessoa, valor_total, status_pedido, data_pedido, pizzas } = req.body;
    const pedidoResult = await query('SELECT * FROM pedido WHERE id_pedido = $1', [id]);
    if (pedidoResult.rows.length === 0) {
      return res.status(404).json({ error: 'Pedido não encontrado' });
    }
    const current = pedidoResult.rows[0];
    const updated = {
      cliente: cliente_pessoa_id_pessoa ?? current.cliente_pessoa_id_pessoa,
      valor: valor_total ?? current.valor_total,
      status: status_pedido ?? current.status_pedido,
      data: data_pedido && data_pedido.trim() !== '' ? data_pedido : current.data_pedido
    };
    const result = await query(
      'UPDATE pedido SET cliente_pessoa_id_pessoa = $1, valor_total = $2, status_pedido = $3, data_pedido = $4 WHERE id_pedido = $5 RETURNING *',
      [updated.cliente, updated.valor, updated.status, updated.data, id]
    );
    // Atualiza os itens do pedido
    if (Array.isArray(pizzas)) {
      await query('DELETE FROM pedido_has_pizza WHERE pedido_id_pedido = $1', [id]);
      for (const item of pizzas) {
        await query(
          'INSERT INTO pedido_has_pizza (pedido_id_pedido, pizza_id_pizza, quantidade) VALUES ($1, $2, $3)',
          [id, item.pizza_id_pizza, item.quantidade ?? 1]
        );
      }
    }
    res.json(result.rows[0]);
  } catch (error) {
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
};

// Exclui pedido e seus itens
exports.deletarPedido = async (req, res) => {
  try {
    const id = parseInt(req.params.id);
    const pedidoResult = await query('SELECT * FROM pedido WHERE id_pedido = $1', [id]);
    if (pedidoResult.rows.length === 0) {
      return res.status(404).json({ error: 'Pedido não encontrado' });
    }
    await query('DELETE FROM pedido_has_pizza WHERE pedido_id_pedido = $1', [id]);
    await query('DELETE FROM pedido WHERE id_pedido = $1', [id]);
    res.status(204).send();
  } catch (error) {
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
};