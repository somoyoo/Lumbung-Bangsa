# Game "Lumbung Bangsa" (Godot 4.4.1)

Horor mengendap-endap orang ketiga, karakter manusia 3D. Cerita fiksi. Bicara dengan pemilik proyek dalam Bahasa Indonesia yang sederhana; dia bukan pemrogram. Semua teks di game juga Bahasa Indonesia.

## Tugas: satu bagian UTUH, bisa dimainkan dari awal sampai akhir
Buat seluruh isi `acuan/SKRIP.txt` sebagai satu game lengkap: menu -> Prolog -> Bab 1 sampai Bab 6 -> Penutup -> adegan tambahan bila 12 bukti terkumpul -> kredit -> menu. Sekitar 50-60 menit bermain. Jangan membuat cerita lanjutan sesudah skrip ini.

Pemilik meminta paket lengkap, bukan contoh satu ruangan. Catatan "Urutan pembuatan" dan "uji coba" di akhir skrip sudah TIDAK berlaku.

Cara kerja:
1. Fondasi dulu: karakter + gerak, kamera, senter, kilat, bukti, dialog, penjaga (patroli, lihat, dengar, kejar), simpan otomatis tiap bagian, layar muat
2. Lalu bab sesuai urutan cerita: Prolog, 1, 2, 3, 4, 5, 6, Penutup. Tiap bab selesai = alur dari menu sampai bab itu tetap bisa dimainkan, lalu commit dan push
3. Terakhir: uji seluruh game dari menu sampai kredit, lalu perbaiki
Tulis status tiap bab di `KEMAJUAN.md`, supaya sesi berikutnya bisa melanjutkan kalau sesi ini terputus. Jangan menyebut bab selesai kalau masih memakai kotak pengganti.

Tiap bab satu scene terpisah; bab lama dibuang dari memori sebelum bab baru dimuat. Cerita Bab 2 punya gambar contoh 01-09, Prolog punya gambar prolog_*.
Darah: ditahan, lebih banyak disiratkan (bayangan, suara, noda), simpan sebagai satu setelan supaya mudah diubah.

## Kontrol (sudah diputuskan, jangan ditambah)
- WASD gerak, mouse kamera, tahan Shift lari (berisik), E periksa/ambil, F kilat kamera (3x per bab), Esc jeda
- Jalan pelan = aman. Lari = penjaga dengar. Jongkok otomatis dekat benda sembunyi
- Ikon mata: kosong aman, kuning dicurigai, merah ketahuan
- TIDAK ADA meter bunyi, mode dengar, atau lempar benda: pemilik menilai itu ribet
- Bara tidak bisa membunuh. Tertangkap = mulai lagi dari bagian terakhir, cepat, tanpa menu

## Batas mesin (wajib, laptop pemain lemah)
AMD Ryzen 3 3250U (2 inti), RAM 4 GB, Radeon bawaan, layar 1366x768.
- Renderer **Compatibility**, 1280x720, target 30 fps stabil, memori game di bawah 500 MB
- Maksimal 1 lampu berbayang (senter pemain), cahaya lain tanpa bayangan atau di-bake
- Di bawah +-150 draw call dan +-150 ribu segitiga di layar. Gunungan sepatu = MultiMesh
- Tekstur maksimal 1024, tanpa SDFGI/SSR/volumetrik; kabut biasa saja
- Sediakan setelan grafis Rendah/Sedang

## Tampilan
Contoh yang sudah disetujui ada di `acuan/gambar/` (01-09 = gudang, prolog_* = suasana rumah). Tiru: manusia low-poly bergaya, wajah terbaca, gelap tetapi jalur terlihat, aksen merah dan kuning.
`acuan/kode/orang.js` membangun manusia prosedural (Bara parka hijau, Lintang seragam SMA, Garuda Hitam bertopeng tengkorak garuda) memakai three.js, termasuk `sepatu()`. `gudang.js` = tata letak gudang, `ilus.js` = pose jalan/lari/jaga. Pindahkan geometrinya ke Godot (mis. jalankan di Node lalu ekspor GLB dengan rangka), bukan menggambar ulang dengan kapsul.
Gerak: langkah tidak meluncur, lutut dan siku menekuk, napas saat diam, tubuh tidak menembus benda.

## Suara
Dialog siap pakai ada di `game/suara/`; daftar berkas, tokoh, dan teksnya di `daftar_suara.tsv` (ep01-ep15 dari serial, prolog_* khusus game). Potongan otomatis: cocokkan teksnya, dan pakai hanya kalimat yang sesuai skrip game. Kalimat skrip yang belum bersuara tampil sebagai teks saja; kumpulkan daftarnya di `SUARA_KURANG.md`, jangan diganti suara robot.
Efek dan musik (langkah, hujan, pintu, jantung, dering HP, siulan Sangkala, drone) buat sendiri secara sintetis. Jangan mengambil aset berhak cipta.

## Sebelum bilang selesai
1. Buka proyek lewat Godot 4.4.1 tanpa galat skrip, termasuk impor pertama dari folder bersih
2. Uji otomatis seluruh alur menu -> kredit, jalur tertangkap -> ulang di tiap bab, dan simpan -> lanjut
3. Ambil tangkapan layar tiap bagian (Xvfb + OpenGL perangkat lunak), LIHAT sendiri, perbaiki, simpan di `bukti/`
4. Catat jumlah draw call, segitiga, dan memori. fps di server tidak mewakili laptop pemain: katakan begitu
5. Tulis `CARA_MAIN.txt` singkat

Proyek Godot ada di `game/` (`game/project.godot`). Pemilik punya Godot 4.4.1 di Windows, jadi proyek harus bisa langsung dibuka di sana. Jangan simpan `.godot/` atau berkas mesin Godot di repo. Simpan kemajuan (commit) berkala di cabang kerja.

## Lingkungan server
Unduh Godot 4.4.1 Linux dari halaman rilis GitHub `godotengine/godot` (situs godotengine.org mungkin diblokir). Kalau unduhan gagal, laporkan; jangan mengaku sudah menguji. Server tidak punya GPU. Hanya yang sudah di-push yang selamat bila server dimatikan, jadi push tiap bagian selesai.
