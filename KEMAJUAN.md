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
- Semua bab tamat dengan kontrol sentuh.
- Impor pertama dari salinan bersih: tanpa galat skrip. (Pesan `Parameter "t" is null` berasal dari mode tanpa layar di server.)
- Foto tiap bagian ada di `bukti/`.

## Versi 1.1 (perbaikan dari video pemain)
- Jalan tersendat dan kaki meloncat: gerak kini dihitung tiap bingkai layar, langkah dihitung ulang. Terukur pada 60 fps: naik-turun laju 100% menjadi 2%, kaki meloncat 4526 kali menjadi 1-2 kali, telapak meluncur 12,9 menjadi 0,5 meter per detik.
- Ujung gang buntu (Bab 1): gapura dan tiga pagar bolong, mana pun yang dicapai, langsung melanjutkan cerita. Urutan titik wajib dihapus. Keempatnya diuji. Bab 4 memakai gapura dan dua pagar bolong.
- Bab 3, 4, 5: titik jalan yang terlewat tidak lagi menahan cerita.
- Penunjuk arah kecil berwarna kuning, bisa dimatikan.
- Gambar 3D dibatasi 518 titik tinggi (Rendah, bawaan di HP) atau 720 (Sedang) supaya HP lebih ringan.

## Beban mesin (angka tertinggi yang tercatat)
| Bagian | Draw call | Segitiga | Memori gambar | Memori proses di server |
|---|---|---|---|---|
| Prolog | 33 | 44 ribu | 57 MB | 439 MB |
| Bab 1 | 148 | 75 ribu | 66 MB | 489 MB |
| Bab 2 | 80 | 65 ribu | 52 MB | 480 MB |
| Bab 3 | 134 | 109 ribu | 58 MB | 546 MB |
| Bab 4 | 141 | 145 ribu | 65 MB | 494 MB |
| Bab 5 | 130 | 150 ribu | 58 MB | 506 MB |
| Bab 6 | 76 | 42 ribu | 58 MB | 532 MB |

Memori proses di server ikut menghitung kartu grafis tiruan. Data game sendiri sekitar 50 MB. Saat tiga bab dimainkan berurutan, angka di server naik sampai 670 MB. Batas 500 MB belum terbukti di laptop pemain.
fps di server TIDAK mewakili laptop pemain, karena server tidak punya kartu grafis.

## Belum dipastikan
- Kelancaran (30 fps) di laptop Ryzen 3 3250U dan di HP Android sungguhan.
- Lama bermain. Robot yang tahu jalan perlu sekitar 20 menit; pemain baru lebih lama, tetapi mungkin kurang dari 50 menit.
- 42 kalimat belum bersuara, daftarnya di `SUARA_KURANG.md`.

## Cara menguji lagi (Linux)
`alat/impor.sh`, lalu `alat/uji_bagian.sh <bab> "0 1 2" batas=150`, atau seluruh game: `alat/uji.sh kepala batas=300`.
Pilihan: `tangkap`, `simpan`, `penuh` (mulai dengan 12 bukti), `sentuh`, `cepat`.
