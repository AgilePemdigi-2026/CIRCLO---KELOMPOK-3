const { Given, Then } = require('@cucumber/cucumber');

const WAIT_MS = 10 * 1000;

Given('CIRCLO AI is unavailable', function () {
  this.state.chatUnavailable = true;
});

Then('the chat send button should be disabled', async function () {
  const button = this.page.locator('form button[type="submit"]').last();
  await button.waitFor({ state: 'visible', timeout: WAIT_MS });

  if (!(await button.isDisabled())) {
    throw new Error('Tombol kirim chat seharusnya nonaktif saat pesan kosong.');
  }
});
