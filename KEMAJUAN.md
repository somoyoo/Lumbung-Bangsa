# Kemajuan "Lumbung Bangsa"

| Bagian | Status |
|---|---|
| Fondasi (gerak, kamera, senter, kilat, penjaga, simpan, menu, tombol sentuh) | selesai |
| Prolog | selesai |
| Bab 1 sampai Bab 6 | selesai |
| Penutup, adegan tambahan 12 bukti, kredit | selesai |
| Uji seluruh game menu sampai kredit | sedang dikerjakan |
| Paket Windows (.exe) dan Android (.apk) | sedang dikerjakan |

Cara menguji (Linux): `alat/impor.sh` lalu `alat/uji_bagian.sh <bab> "0 1 2" batas=120`, atau seluruh game: `alat/uji.sh layar foto=6 dir=/tmp/foto cepat`.
Pilihan penguji: `tangkap` (sengaja tertangkap sekali per bab), `simpan` (simpan, ke menu, lalu lanjut), `penuh` (mulai dengan 12 bukti).
