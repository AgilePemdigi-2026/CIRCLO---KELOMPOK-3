# Aturan AI terbaru (circlo_ai/prompting.py):
# - AI tidak menawarkan/mendorong pembelian bila pengguna belum memintanya.
# - Katalog (harga, stok, lokasi, tombol Pesan) hanya muncul saat pengguna
#   secara eksplisit meminta barang/harga/stok/lokasi atau menyatakan niat membeli.

Feature: Asisten Material AI
  Sebagai Buyer, saya ingin menjelaskan kebutuhan material dengan bahasa
  sehari-hari agar mendapat panduan usaha dan rekomendasi material yang relevan.

  Scenario: Buyer membuka halaman asisten material
    Given I am on "/cari-material"
    Then I should see "Mencari Kebutuhan & Material"
    And I should see "CIRCLO AI"
    And I should see "kota"
    And I should see "modal"

  Scenario: Buyer menjelaskan ide usaha dan AI menanyakan kota serta modal
    Given I am on "/cari-material"
    When I send the material request "Saya butuh kain katun untuk membuat tas"
    Then I should see "kota mana"
    And I should see "modal awal"
    And I should not see "Kain Katun Hitam"
    And I should not see "Rp 3.000"

  Scenario: Buyer meminta katalog secara eksplisit dan melihat material
    Given I am on "/cari-material"
    When I send the material request "Cari material kain katun di Surabaya"
    Then I should see "Kain Katun Hitam"
    And I should see "Rp 3.000"
    And I should see "stok 250 kg"
    And I should see "Pesan"

  Scenario: Buyer menyatakan niat membeli dan AI menampilkan material
    Given I am on "/cari-material"
    When I send the material request "Saya mau beli kain katun 2 kg"
    Then I should see "Kain Katun Hitam"
    And I should see "Rp 3.000"
    And I should see "Pesan"

  Scenario: Buyer tidak dapat mengirim pesan kosong
    Given I am on "/cari-material"
    Then the chat send button should be disabled

  Scenario: Buyer menerima pesan kesalahan saat AI tidak tersedia
    Given CIRCLO AI is unavailable
    And I am on "/cari-material"
    When I send the material request "Saya butuh kain katun"
    Then I should see "Tidak bisa menghubungi AI"
