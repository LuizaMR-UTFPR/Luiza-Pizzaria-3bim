const express = require('express');
const router = express.Router();
const { QrCodePix } = require('qrcode-pix');

router.post('/gerar', async (req, res) => {
  const { valor, chave, nome, cidade } = req.body;
  try {
    const qrCodePix = QrCodePix({
      version: '01',
      key: chave,
      name: nome,
      city: cidade,
      amount: valor.toFixed(2),
      message: 'Pagamento pedido pizzaria'
    });
    const payload = await qrCodePix.payload();
    const qrCode = await qrCodePix.toDataURL();
    res.json({ payload, qrCode });
  } catch (error) {
    res.status(500).json({ error: 'Erro ao gerar QR Code PIX' });
  }
});

module.exports = router;