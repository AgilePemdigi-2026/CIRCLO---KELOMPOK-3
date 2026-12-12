const { Given, Then } = require('@cucumber/cucumber');

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const MIDTRANS_RESULTS = ['success', 'pending', 'error', 'close'];

Given('the Midtrans payment result is {string}', async function (result) {
  if (!MIDTRANS_RESULTS.includes(result)) {
    throw new Error(`Hasil Midtrans "${result}" tidak dikenal.`);
  }

  await this.context.addInitScript((mode) => {
    window.__bddSnapMode = mode;
  }, result);

  if (this.page) {
    await this.page
      .evaluate((mode) => {
        window.__bddSnapMode = mode;
      }, result)
      .catch(() => {});
  }
});

Then('the last order request should have a valid checkout request id', function () {
  const value = this.state.lastOrderRequest?.checkout_request_id;
  if (!UUID_RE.test(String(value || ''))) {
    throw new Error(`ID Checkout tidak valid: "${value}".`);
  }
});

Then('the last order request should have an empty delivery address', function () {
  const value = String(this.state.lastOrderRequest?.alamat ?? '');
  if (value !== '') {
    throw new Error(`Alamat pengiriman seharusnya kosong, diterima "${value}".`);
  }
});

Then('the last created order should have status {string}', function (expected) {
  const order = this.state.buyerOrders[0];
  if (!order) throw new Error('Belum ada pesanan yang dibuat.');
  if (order.status_pesanan !== expected) {
    throw new Error(
      `Status pesanan terakhir seharusnya "${expected}", diterima "${order.status_pesanan}".`,
    );
  }
});

Then('the last Midtrans checkout should be requested for order {int}', function (id) {
  const body = this.state.lastMidtransCheckoutRequest;
  if (!body) throw new Error('Permintaan checkout Midtrans tidak terkirim.');
  if (Number(body.id_pesanan) !== id) {
    throw new Error(`Checkout Midtrans untuk pesanan ${body.id_pesanan}, bukan ${id}.`);
  }
});

Then('the last Midtrans verification should be requested for order {int}', function (id) {
  const body = this.state.lastMidtransVerifyRequest;
  if (!body) throw new Error('Permintaan verifikasi Midtrans tidak terkirim.');
  if (Number(body.id_pesanan) !== id) {
    throw new Error(`Verifikasi Midtrans untuk pesanan ${body.id_pesanan}, bukan ${id}.`);
  }
});

Then('no Midtrans checkout request should be sent', function () {
  if (this.state.lastMidtransCheckoutRequest) {
    throw new Error('Checkout Midtrans seharusnya tidak dipanggil.');
  }
});
