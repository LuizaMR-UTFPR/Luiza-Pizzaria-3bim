const pedido = JSON.parse(localStorage.getItem('pedidoResumo'));
const qrCodeArea = document.getElementById('qrCodeArea');
const valorPix = document.getElementById('valorPix');
const pixPayload = document.getElementById('pixPayload');

// Coloque sua chave PIX real aqui!
const chavePix = '+5544999074747'; // Exemplo: 'meuemail@pix.com.br'
const nomeRecebedor = 'Luiza Marcacini Rodolfo';
const cidadeRecebedor = 'Peabiru';

async function gerarPix() {
  if (!pedido) {
    qrCodeArea.innerHTML = '<p>Nenhum pedido encontrado.</p>';
    valorPix.textContent = '';
    pixPayload.textContent = '';
    return;
  }
  valorPix.textContent = `Valor: R$ ${Number(pedido.valor_total).toFixed(2)}`;
  try {
    const res = await fetch('http://localhost:3001/pix/gerar', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        valor: pedido.valor_total,
        chave: chavePix,
        nome: nomeRecebedor,
        cidade: cidadeRecebedor
      })
    });
    const data = await res.json();
    qrCodeArea.innerHTML = `<img src="${data.qrCode}" alt="QR Code PIX" style="width:300px;height:300px;">`;
    pixPayload.textContent = `Copia e Cola PIX: ${data.payload}`;
  } catch {
    qrCodeArea.innerHTML = '<p>Erro ao gerar QR Code PIX.</p>';
    pixPayload.textContent = '';
  }
}

gerarPix();