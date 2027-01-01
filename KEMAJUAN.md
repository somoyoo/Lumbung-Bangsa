# Kemajuan "Lumbung Bangsa"

Semua bagian dalam `acuan/SKRIP.txt` sudah dibuat dan bisa dimainkan dari menu sampai kredit.

| Bagian | Status |
|---|---|
| Fondasi (gerak, kamera, senter, kilat, penjaga, simpan, menu, tombol sentuh) | selesai |
| Prolog, Bab 1 sampai Bab 6 | selesai |
| Penutup, adegan tambahan 12 bukti, kredit | selesai |
| Paket Windows (.exe) dan Android (.apk) | bisa dibuat dengan `alat/ekspor_paket.sh` |

## Hasil uji otomatis (di server, robot pemain)
- Menu sampai kredit tanpa tertangkap: tamat, 12 dari 12 bukti.
- Menu sampai kredit, sengaja tertangkap di Bab 1 sampai 6, dan simpan lalu lanjut di tiap bab: tamat, 12 bukti.
- Bab 2 dan Bab 5 tamat dengan kontrol sentuh.
- Impor pertama dari salinan bersih: tanpa galat skrip. (Pesan `Parameter "t" is null` berasal dari mode tanpa layar di server.)
- Foto tiap bagian ada di `bukti/`.

## Beban mesin (angka tertinggi yang tercatat)
| Bagian | Draw call | Segitiga | Memori gambar | Memori proses di server |
|---|---|---|---|---|
| Prolog | 33 | 44 ribu | 57 MB | 439 MB |
| Bab 1 | 145 | 73 ribu | 66 MB | 489 MB |
| Bab 2 | 80 | 65 ribu | 52 MB | 480 MB |
| Bab 3 | 134 | 109 ribu | 58 MB | 546 MB |
| Bab 4 | 141 | 104 ribu | 65 MB | 494 MB |
| Bab 5 | 130 | 150 ribu | 58 MB | 506 MB |
| Bab 6 | 76 | 42 ribu | 58 MB | 532 MB |

Memori proses di server ikut menghitung kartu grafis tiruan. Data game sendiri sekitar 50 MB. Batas 500 MB belum terbukti di laptop pemain.
fps di server TIDAK mewakili laptop pemain, karena server tidak punya kartu grafis.

## Belum dipastikan
- Kelancaran (30 fps) di laptop Ryzen 3 3250U dan di HP Android sungguhan.
- Lama bermain. Robot yang tahu jalan perlu sekitar 20 menit; pemain baru lebih lama, tetapi mungkin kurang dari 50 menit.
- 40 kalimat belum bersuara, daftarnya di `SUARA_KURANG.md`.

## Cara menguji lagi (Linux)
`alat/impor.sh`, lalu `alat/uji_bagian.sh <bab> "0 1 2" batas=150`, atau seluruh game: `alat/uji.sh kepala batas=300`.
Pilihan: `tangkap`, `simpan`, `penuh` (mulai dengan 12 bukti), `sentuh`, `cepat`.
