# Sumber: Dashboard Government terbaru (KPI, tren bulanan, distribusi material,
# matriks wilayah, rekomendasi AI). Mengikuti app/monitoring/page.jsx,
# app/monitoring/material/page.jsx, app/monitoring/wilayah/page.jsx,
# app/monitoring/rekomendasi/page.jsx, components/government/*, dan
# app/api/government/route.js.

@government
Feature: Dashboard Government
  Sebagai Pemerintah, saya ingin memantau distribusi dan penyerapan material
  agar dapat menilai aktivitas ekosistem daur ulang.

  Scenario: Pemerintah melihat KPI dan tren ringkasan ekosistem
    Given I am logged in as a "Government"
    And I am on "/monitoring"
    Then I should see "Monitoring Ekosistem"
    And I should see "Wawasan AI"
    And I should see "Tren Bulanan"
    And the government KPI "Ton Dialihkan" should show "2,4"
    And the government KPI "Kecocokan Berhasil (pesanan)" should show "48"
    And the government KPI "Pengelola Aktif" should show "12"
    And the government KPI "Nilai Transaksi" should show "Rp15,8 jt"
    And the government KPI "Rasio Serapan Material" should show "40%"
    And the government KPI "Kota/Kabupaten Bertransaksi" should show "3/3"

  Scenario: Pemerintah melihat statistik distribusi material dan neraca pasokan
    Given I am logged in as a "Government"
    And I am on "/monitoring/material"
    Then I should see "Statistik Distribusi Material"
    And I should see "Material Terserap: 24"
    And I should see "Material Belum Terserap: 36"
    And the distribution chart should list category "Tekstil" with "12 terserap, 18 belum terserap"
    And I should see "30 listing"
    And I should see "Neraca Pasokan vs Permintaan"
    And I should see "Defisit"

  Scenario: Pemerintah melihat matriks dan persebaran wilayah
    Given I am logged in as a "Government"
    And I am on "/monitoring/wilayah"
    Then I should see "Matriks Pasokan vs Permintaan"
    And I should see "Persebaran per Kota/Kabupaten"
    And the regional table should show "Surabaya" with 30 listings and 9 orders
    And the regional table should show "Sidoarjo" with 20 listings and 5 orders
    And the regional table should show "Malang" with 10 listings and 3 orders

  Scenario: Pemerintah melihat rekomendasi dan insight AI
    Given I am logged in as a "Government"
    And I am on "/monitoring/rekomendasi"
    Then I should see "Wawasan AI"
    And I should see "dibuat oleh AI"
    And I should see "Wilayah Surabaya mendominasi aktivitas dengan 18 listing dan 9 pesanan. Prioritaskan pendampingan untuk kategori Kayu yang belum terserap. Tingkatkan promosi material Plastik di Malang."
    And I should see "Peluang Pengembangan"
    And I should see "Kekurangan 300 kg"
    And I should see "Kondisi Wilayah"

  Scenario: Pemerintah menyaring laporan berdasarkan periode
    Given I am logged in as a "Government"
    And I am on "/monitoring"
    Then I should see "Kecocokan Berhasil (pesanan)"
    When I select "7 hari terakhir" from "Periode Monitoring"
    Then I should see "Data Berdasarkan Periode: 7 hari terakhir"

  Scenario: Pemerintah menyaring laporan berdasarkan kategori material
    Given I am logged in as a "Government"
    And I am on "/monitoring/material"
    Then I should see "Material Terserap: 24"
    When I select "Tekstil" from "Kategori Material"
    Then I should see "Statistik Berdasarkan Kategori: Tekstil"
    And I should see "Material Terserap: 12"
    And the distribution chart should list category "Tekstil" with "12 terserap, 18 belum terserap"

  Scenario: Pemerintah mengekspor laporan monitoring
    Given I am logged in as a "Government"
    And I am on "/monitoring"
    Then I should see "Kecocokan Berhasil (pesanan)"
    When I export the monitoring report
    Then the downloaded monitoring report should be a CSV

  Scenario: Buyer tidak dapat mengakses dashboard Government
    Given I am logged in as a "Buyer"
    And I am on "/monitoring"
    Then I should see "Halaman ini khusus Pemerintah/Admin."
    And I should see "Ke halaman login"
    And I should not see "Wawasan AI"
