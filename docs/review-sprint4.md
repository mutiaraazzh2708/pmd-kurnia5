# Review Sprint 4 dengan Mitra - Toko Grosir PMD Kurnia 5

Dokumen ini merangkum hasil implementasi dan poin review bersama mitra untuk **Sprint 4 (US-15 s.d. US-19)**.

---

## 1. Ringkasan Fitur Sprint 4

| Issue | User Story | Implementasi Backend | Status |
|---|---|---|---|
| Prasyarat | Simpan `harga_beli` di `detail_transaksi` | Migrasi kolom `harga_beli` di `detail_transaksi` & penyimpanan otomatis di `TransaksiController::store` | Selesai |
| `#101` | **US-15:** Stok toko berkurang otomatis saat transaksi tersimpan | Pengurangan atomik kolom `produk.stok` dalam `DB::transaction` + `lockForUpdate()`, validasi stok cukup, harga grosir untuk `reseller` | Selesai |
| `#105` | **US-17:** REST API laba kotor per periode | `GET /api/laba-kotor` (khusus `pemilik`) dengan filter `periode` (`hari_ini`, `minggu_ini`, `bulan_ini`, `semua`) atau `tanggal_mulai`–`tanggal_selesai` | Selesai |
| `#107` | **US-19:** REST API laporan keuangan | `GET /api/laporan-keuangan` (khusus `pemilik`) memuat ringkasan & rincian penjualan, retur, pembelian barang masuk, serta arus kas bersih | Selesai |

---

## 2. Spesifikasi Endpoint Baru

### `GET /api/laba-kotor` (Khusus `pemilik`)
* **Query opsional:** `periode` (`hari_ini`, `minggu_ini`, `bulan_ini`, `semua`) atau `tanggal_mulai` & `tanggal_selesai` (`YYYY-MM-DD`).
* **Output utama:** `jumlah_transaksi`, `total_penjualan`, `total_modal`, `laba_kotor`, `margin_persen`, `rincian_produk`.

### `GET /api/laporan-keuangan` (Khusus `pemilik`)
* **Query opsional:** `periode` (`hari_ini`, `minggu_ini`, `bulan_ini`, `semua`) atau `tanggal_mulai` & `tanggal_selesai` (`YYYY-MM-DD`).
* **Output utama:**
  * `ringkasan`: `total_penjualan`, `jumlah_transaksi`, `total_retur`, `jumlah_retur`, `penjualan_bersih`, `total_pembelian`, `jumlah_barang_masuk`, `arus_kas_bersih`.
  * `penjualan_per_metode`: `tunai`, `transfer`, `qris`.
  * `daftar_penjualan`, `daftar_retur`, `daftar_pembelian`.

---

## 3. Catatan Review Mitra
* **Tanggal Review:** *(isi saat pertemuan dengan mitra)*
* **Peserta:** *(isi nama pemilik toko & tim pengembang)*
* **Hasil Uji / Masukan Mitra:**
  * [ ] Perhitungan pengurangan stok toko otomatis saat transaksi kasir sesuai dengan kondisi di toko.
  * [ ] Nilai penjualan, modal (`harga_beli`), dan laba kotor per periode sesuai dengan catatan mitra.
  * [ ] Laporan keuangan (penjualan, retur, pembelian barang dari supplier) sesuai kebutuhan pemilik.
* **Tindak Lanjut:** *(isi jika ada penyesuaian setelah demo)*
