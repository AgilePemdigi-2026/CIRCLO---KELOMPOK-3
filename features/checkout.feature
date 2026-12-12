# Alur mengikuti app/checkout/page.jsx dan components/checkout/CheckoutFlow.jsx.
# Pembayaran terbaru memakai popup Midtrans Sandbox, bukan pilihan VA/QRIS manual.

Feature: Checkout Pesanan
  Sebagai Buyer, saya ingin memesan material dan membayar melalui Midtrans
  agar pesanan dapat diproses Seller.

  Scenario: Buyer membuka checkout dari detail material
    Given I am logged in as a "Buyer"
    And I am on "/checkout?id=1&nama=Kain%20Katun%20Hitam&harga=3000&stok=250&satuan=kg"
    Then I should see "Tentukan Jumlah Pesanan"
    And I should see "Stok tersedia: 250 kg"

  Scenario: Buyer gagal lanjut jika jumlah pesanan nol
    Given I am logged in as a "Buyer"
    And I am on "/checkout?id=1&nama=Kain%20Katun%20Hitam&harga=3000&stok=250&satuan=kg"
    When I set the order quantity to "0"
    And I press "Lanjut"
    Then I should see "Jumlah pesanan harus berupa bilangan bulat lebih dari 0."

  Scenario: Buyer gagal lanjut jika data alamat wajib kosong
    Given I am logged in as a "Buyer"
    And I am on "/checkout?id=1&nama=Kain%20Katun%20Hitam&harga=3000&stok=250&satuan=kg"
    When I press "Lanjut"
    And I press "Lanjut"
    Then I should see "Nama penerima minimal 3 karakter."
    And I should see "Nomor HP harus diawali 08 dan terdiri dari 10–13 digit."
    And I should see "Alamat lengkap minimal 10 karakter."
    And I should see "Kota/Kabupaten minimal 3 karakter."
    And I should see "Provinsi minimal 3 karakter."
    And I should see "Kode pos harus terdiri dari 5 angka."

  Scenario: Buyer gagal lanjut jika nomor HP tidak valid
    Given I am logged in as a "Buyer"
    And I am on "/checkout?id=1&nama=Kain%20Katun%20Hitam&harga=3000&stok=250&satuan=kg"
    When I press "Lanjut"
    And I fill in "Nama Penerima" with "Budi Buyer"
    And I fill in "Nomor HP" with "12345"
    And I fill in "Alamat Lengkap" with "Jl. Raya Surabaya No. 10"
    And I fill in "Kota/Kabupaten" with "Surabaya"
    And I fill in "Provinsi" with "Jawa Timur"
    And I fill in "Kode Pos" with "60286"
    And I press "Lanjut"
    Then I should see "Nomor HP harus diawali 08"

  Scenario: Buyer diarahkan ke pembayaran Midtrans
    Given I am logged in as a "Buyer"
    And I am on "/checkout?id=1&nama=Kain%20Katun%20Hitam&harga=3000&stok=250&satuan=kg"
    When I set the order quantity to "2"
    And I press "Lanjut"
    And I fill in "Nama Penerima" with "Budi Buyer"
    And I fill in "Nomor HP" with "081234567890"
    And I fill in "Alamat Lengkap" with "Jl. Raya Surabaya No. 10"
    And I fill in "Kota/Kabupaten" with "Surabaya"
    And I fill in "Provinsi" with "Jawa Timur"
    And I fill in "Kode Pos" with "60286"
    And I press "Lanjut"
    Then I should see "Pembayaran"
    And I should see "Pembayaran melalui Midtrans"
    And I should see "Bayar dengan Midtrans"
    And the checkout confirmation should show delivery method "Dikirim"
    And the checkout confirmation should show payment method "Midtrans Sandbox"

  Scenario: Buyer berhasil membayar pesanan melalui Midtrans
    Given I am logged in as a "Buyer"
    And I am on "/checkout?id=1&nama=Kain%20Katun%20Hitam&harga=3000&stok=250&satuan=kg"
    When I set the order quantity to "2"
    And I press "Lanjut"
    And I fill in "Nama Penerima" with "Budi Buyer"
    And I fill in "Nomor HP" with "081234567890"
    And I fill in "Alamat Lengkap" with "Jl. Raya Surabaya No. 10"
    And I fill in "Kota/Kabupaten" with "Surabaya"
    And I fill in "Provinsi" with "Jawa Timur"
    And I fill in "Kode Pos" with "60286"
    And I press "Lanjut"
    And I press "Bayar dengan Midtrans"
    Then I should be on "/orders"
    And I should see "Daftar Pesanan"
    And I should see "Kain Katun Hitam"
    And I should see "Pesanan #99"
    And I should see "Dikonfirmasi"
    And the last order request should contain:
      | field       | value                                                                                                              |
      | id_material | 1                                                                                                                |
      | kuantitas   | 2                                                                                                                |
      | metode_kirim| Dikirim                                                                                                          |
      | alamat      | Penerima: Budi Buyer, No. HP: 081234567890, Jl. Raya Surabaya No. 10, Surabaya, Jawa Timur, 60286              |
    And the last order request should have a valid checkout request id
    And the last Midtrans checkout should be requested for order 99
    And the last Midtrans verification should be requested for order 99

  Scenario: Buyer gagal membayar jika jumlah melebihi stok
    Given I am logged in as a "Buyer"
    And I am on "/checkout?id=1&nama=Kain%20Katun%20Hitam&harga=3000&stok=250&satuan=kg"
    When I set the order quantity to "999"
    And I press "Lanjut"
    And I fill in "Nama Penerima" with "Budi Buyer"
    And I fill in "Nomor HP" with "081234567890"
    And I fill in "Alamat Lengkap" with "Jl. Raya Surabaya No. 10"
    And I fill in "Kota/Kabupaten" with "Surabaya"
    And I fill in "Provinsi" with "Jawa Timur"
    And I fill in "Kode Pos" with "60286"
    And I press "Lanjut"
    And I press "Bayar dengan Midtrans"
    Then I should see "Stok material tidak mencukupi."
    And I should be on "/checkout"
    And no Midtrans checkout request should be sent

  Scenario: Buyer memilih ambil di tempat dan membayar melalui Midtrans
    Given I am logged in as a "Buyer"
    And I am on "/checkout?id=1&nama=Kain%20Katun%20Hitam&harga=3000&stok=250&satuan=kg"
    When I set the order quantity to "2"
    And I select "Ambil di tempat" from "Metode Pengiriman"
    And I press "Lanjut"
    Then I should see "Alamat pengiriman tidak diperlukan."
    When I press "Lanjut"
    Then the checkout confirmation should show delivery method "Ambil di tempat"
    And the checkout confirmation should show payment method "Midtrans Sandbox"
    When I press "Bayar dengan Midtrans"
    Then I should be on "/orders"
    And I should see "Pesanan #99"
    And the last order request should contain:
      | field        | value            |
      | id_material  | 1                |
      | kuantitas    | 2                |
      | metode_kirim | Ambil di tempat  |
    And the last order request should have an empty delivery address
    And the last Midtrans checkout should be requested for order 99
    And the last Midtrans verification should be requested for order 99

  Scenario: Buyer menutup popup pembayaran Midtrans dan pesanan tetap tercatat
    Given I am logged in as a "Buyer"
    And the Midtrans payment result is "close"
    And I am on "/checkout?id=1&nama=Kain%20Katun%20Hitam&harga=3000&stok=250&satuan=kg"
    When I set the order quantity to "2"
    And I press "Lanjut"
    And I fill in "Nama Penerima" with "Budi Buyer"
    And I fill in "Nomor HP" with "081234567890"
    And I fill in "Alamat Lengkap" with "Jl. Raya Surabaya No. 10"
    And I fill in "Kota/Kabupaten" with "Surabaya"
    And I fill in "Provinsi" with "Jawa Timur"
    And I fill in "Kode Pos" with "60286"
    And I press "Lanjut"
    And I press "Bayar dengan Midtrans"
    Then I should see "Popup pembayaran ditutup."
    And I should be on "/checkout"
    And the last created order should have status "Menunggu Pembayaran"

  Scenario: Buyer menunggu pembayaran Midtrans
    Given I am logged in as a "Buyer"
    And the Midtrans payment result is "pending"
    And I am on "/checkout?id=1&nama=Kain%20Katun%20Hitam&harga=3000&stok=250&satuan=kg"
    When I set the order quantity to "2"
    And I press "Lanjut"
    And I fill in "Nama Penerima" with "Budi Buyer"
    And I fill in "Nomor HP" with "081234567890"
    And I fill in "Alamat Lengkap" with "Jl. Raya Surabaya No. 10"
    And I fill in "Kota/Kabupaten" with "Surabaya"
    And I fill in "Provinsi" with "Jawa Timur"
    And I fill in "Kode Pos" with "60286"
    And I press "Lanjut"
    And I press "Bayar dengan Midtrans"
    Then I should see "Pembayaran masih menunggu penyelesaian."
    And I should be on "/checkout"
    And the last created order should have status "Menunggu Pembayaran"

  Scenario: Buyer gagal membayar karena kendala Midtrans
    Given I am logged in as a "Buyer"
    And the Midtrans payment result is "error"
    And I am on "/checkout?id=1&nama=Kain%20Katun%20Hitam&harga=3000&stok=250&satuan=kg"
    When I set the order quantity to "2"
    And I press "Lanjut"
    And I fill in "Nama Penerima" with "Budi Buyer"
    And I fill in "Nomor HP" with "081234567890"
    And I fill in "Alamat Lengkap" with "Jl. Raya Surabaya No. 10"
    And I fill in "Kota/Kabupaten" with "Surabaya"
    And I fill in "Provinsi" with "Jawa Timur"
    And I fill in "Kode Pos" with "60286"
    And I press "Lanjut"
    And I press "Bayar dengan Midtrans"
    Then I should see "Terjadi kendala pembayaran."
    And I should be on "/checkout"
    And the last created order should have status "Menunggu Pembayaran"
