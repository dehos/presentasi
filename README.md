# Presentasi Dhouse

Editor slide laporan penjualan. Satu slide untuk satu sales, dengan nama bulan, produk, angka, dan target yang bisa diedit langsung. Dibuat dengan React dan Tailwind CSS (dimuat dari CDN, tanpa bundler). `app.jsx` dikompilasi ke `app.js` dengan esbuild, lihat "Catatan performa".

## Fitur

- Tampilan kaca dan 3D (latar gradasi, bola 3D, panel berkaca); dropdown bulan kustom, bukan bawaan browser
- Slide sampul, satu slide per sales, dan slide penutup
- Rentang bulan dipilih lewat selector (maksimal 6 bulan)
- Form Isi data per bulan: pilih bulan, lalu isi total penjualan dan target tiap brand
- Slide otomatis menghitung persentase capaian terhadap target tiap brand per bulan, serta kenaikan atau penurunan dibanding bulan sebelumnya
- Klik elemen mana pun di slide sales (nama, brand, bulan, catatan) untuk langsung menuju kolom yang sesuai di form Isi data
- Catatan di slide tampil sebagai: Catatan dari <nama sales>: “isi catatan”
- Perubahan di form tersimpan otomatis ke database; tombol Simpan menyimpan seketika dan menampilkan toast
- Konfirmasi sebelum menghapus brand, slide, atau mengosongkan data
- Tambah, hapus, dan urutkan slide sales; tambah atau hapus brand per sales
- Mode presentasi layar penuh (panah atau spasi untuk pindah slide, Esc untuk keluar)
- Transisi Morph seperti PowerPoint di mode presentasi: judul, header, kartu brand, dan catatan berpindah posisi, ukuran, dan warna dari slide ke slide (elemen ber-nama sama ditandai `data-m` di `app.jsx`); menghormati pengaturan "kurangi gerakan" di perangkat
- Angka diketik biasa, tampil sebagai Rp dengan titik ribuan
- Pemilih tema slide (tiga tema: Glass bawaan, Skeuomorph, dan Kain Sage; nama tema lama otomatis menjadi Glass)
- Slide otomatis beralih ke tampilan padat bila brand banyak (5 ke atas); sampai sekitar 24 brand tetap terbaca. Di tampilan paling padat, tiap bulan hanya menampilkan persen capaian dan naik/turun
- Data dan tema tersimpan otomatis di database Supabase (tabel `lp_deck`); admin memakai cadangan di browser (localStorage)
- Slide **Catatan dari Sales** (sebelum penutup): semua sales dan admin bisa menulis catatan anonim (maks. 300 karakter, 6 per halaman). Disimpan di tabel `lp_notes` tanpa nama penulis; sales hanya bisa menghapus catatan yang ditulis dari perangkatnya, admin bisa menghapus semuanya.
- Menu admin **Peringatan dan rangkuman**: rangkuman teks (bisa disalin), progres pengisian per sales, dan daftar temuan input: total belum diisi (bulan yang sudah lewat), target masih kosong, dan target berbeda antarbulan. Badge merah/oranye muncul di thumbnail slide sales yang bermasalah; temuan bisa ditandai wajar (tersimpan di `deck.dismissed`).
- Di tabel angka tiap brand, bulan terbaru berada di baris paling atas (bar grafik tetap urut dari bulan awal ke akhir)
- Admin: tombol Menu → **Rentang bulan** mengubah rentang yang langsung dipakai semua slide sales, ringkasan, dan export
- Login admin memakai username (**Toni**), bukan email; Toni tidak muncul di daftar login sales
- Tombol **Download** (PPTX) hanya untuk admin; tombol **Lihat Presentasi** untuk semua
- Tema slide ada 3 model: **Glass** (bawaan: latar hijau gelap ke hitam, aksen oranye, kartu kaca blur, bola 3D di latar, font Manrope tipis, mengikuti template "Glass Morph Pitch Deck"), **Skeuomorph** (kertas linen krem, header kulit cokelat dengan jahitan putus-putus, kartu timbul bertepi bevel, gelas berisi kuningan, font Georgia untuk judul), dan **Kain Sage** (kertas krem, header hijau sage dengan jahitan putus-putus, kartu bertepi garis putus-putus, font Georgia untuk judul). Nama tema lama otomatis menjadi Glass
- Login: satu daftar nama. **Toni (Admin)** (merah) di paling atas, lalu semua sales; password dicek sesuai pilihan
- **Canvasing**: satu atau beberapa slide otomatis sebelum Penutup (4 kartu per halaman). Sales dan admin mengisi form (nama kontraktor/konsumen, produk yang ditawarkan, catatan maks. 250 karakter, foto). Foto diperkecil otomatis. Sales hanya bisa mengubah/menghapus entri sendiri, admin semuanya. Data di tabel `lp_canvas` (fungsi `lp_canvas_list/save/delete` untuk sales)

## Export PPTX

Tombol **Export PPTX** di header membuat file `.pptx` berisi semua slide (sampul, tiap sales, penutup) sebagai **objek asli PowerPoint**: teks, kotak kartu, bar grafik, garis target, label persen, bola 3D (bentuk bergradasi) dan logo, semuanya bisa diedit. Posisi dan gaya dibaca dari hasil render web (`pptx-export.js`), jadi tampilannya mengikuti web. Font Inter dan Space Grotesk perlu terpasang di komputer agar tampilan identik.

Setiap objek bernama sama antar slide dengan awalan `!!` (`!!title`, `!!sub`, `!!logo`, `!!card-0`, `!!card-0.3`, `!!orb0`, ...). Transisi **Morph** tidak dipasang otomatis: di PowerPoint pilih semua slide → tab Transitions → Morph; objek ber-awalan `!!` yang sama akan berpindah/berubah mulus. Isi tiap slide juga ada di catatan pembicara. Pustaka (`pptxgenjs`, `jszip`) dimuat dari CDN hanya saat tombol ditekan.

## Logo, urutan, dan fokus sales

- Logo perusahaan (`logo.png`) tampil di login, header web, sampul, penutup, dan header tiap slide sales; ikut berpindah posisi saat transisi Morph.
- Slide sales: maksimal 5 brand per slide, sejajar dalam satu baris (kelebihannya di slide berikutnya), semua brand tampil dengan grafik batang + target. Setelah slide brand terakhir tiap sales ada slide **Kesimpulan** (kalau sales hanya punya 1–2 brand, kesimpulan digabung di slide yang sama) (total semua brand per bulan, capaian, tren, brand tertinggi dan perlu perhatian; hanya membandingkan brand di dalam satu sales)
- Grafik bulanan bergaya kaca: tabung transparan = 100% target, cairan = omzet (tanpa angka di dalam gelas), nama bulan di bawah gelas. Di bawahnya satu baris per bulan: nominal Rp utuh dan panah naik/turun (bulan pertama tanpa panah). Brand lebih dari 5 dibagi rata ke beberapa slide (6 = 3 + 3, 10 = 5 + 5)
- Download PPTX menyematkan font (Inter, Manrope, Montserrat, Space Grotesk dari folder `fonts/`) supaya tampilan di PowerPoint sama dengan web; kalau PowerPoint (mis. versi Mac) tidak memakai font sematan, instal font tersebut
- Bola 3D di latar slide acak per slide (di-seed dari id slide, jadi tetap sama di editor, presentasi, dan export).
- Admin: tombol Menu → **Atur urutan sales** (seret baris atau tombol panah).
- Sales: saat masuk langsung membuka slide miliknya (ditandai "Saya"), presentasi dimulai dari slide itu, dan tombol "Slide saya" kembali ke sana.

## Login dan hak akses

- **Admin**: login Supabase Auth (email + password). Hanya email yang terdaftar di tabel `lp_admin` yang boleh membaca dan menulis tabel `lp_deck`. Admin bisa mengubah semuanya.
- **Sales**: pilih nama dari dropdown (diambil dari nama di slide), password = nama huruf kecil tanpa spasi + `123` (contoh: `toni123`). Sales bisa melihat semua slide dan presentasi, tetapi hanya bisa mengubah slide miliknya sendiri (nama, rentang bulan, tema, dan slide sales lain terkunci).
- **Riwayat dan progres** (tombol Menu, khusus admin): siapa yang masuk atau keluar, apa yang diedit (nilai lama → baru) beserta jamnya, dan progres pengisian omzet dan target tiap sales per bulan. Edit beruntun dalam 5 menit digabung jadi satu entri. Disimpan di tabel `lp_activity`.
- Keluar akun memakai dialog konfirmasi; masuk, keluar, dan gagal masuk menampilkan toast. Bila simpan gagal, aplikasi mencoba lagi otomatis tiap 6 detik.
- **Tampilan publik**: pengunjung tanpa login langsung melihat slide (sampul, semua sales, penutup) dan bisa memutar mode presentasi, hanya baca. Di bawah slide ada tombol **Login** ("Ingin mengubah data? Login di sini."). Slide Canvasing dan Catatan sales tidak ditampilkan. Data diambil lewat fungsi database `lp_deck_publik` (SQL di `sql/tampilan-publik.sql`); tabel tetap hanya bisa dibuka admin. Tabel angka omzet dan target terlihat oleh siapa saja yang tahu alamat webnya. Alamat berakhiran `#login` membuka layar login langsung, dan sesi admin/sales yang sudah tersimpan tetap langsung masuk ke editor. `index.html` memakai `noindex` agar tidak muncul di mesin pencari.
- **Akses sales** (tombol Menu, khusus admin): admin bisa menghentikan akses masuk tiap sales dan mengaktifkannya kembali. Sales yang dihentikan tidak bisa masuk (layar login menampilkan "Akses kamu dihentikan oleh admin"), dan yang sedang masuk keluar otomatis dalam sekitar 30 detik atau saat aplikasi dibuka kembali. Data slide tetap tersimpan. Daftar blokir ada di tabel `lp_sales_blokir` (berdasarkan nama, jadi mengganti nama sales melepas blokirnya) dan dicek di fungsi `lp_sales_ok`, yang dipakai semua fungsi sales. SQL-nya ada di `sql/akses-sales.sql`.
- Aturan ini ditegakkan di database (fungsi `lp_sales_login`, `lp_sales_save`, `lp_sales_names`, dan RLS), bukan hanya di tampilan.
- Menambah admin: tambahkan emailnya ke tabel `lp_admin` (akun harus sudah ada di Supabase Auth).

## Menjalankan

Buka `index.html` lewat server statis apa pun, misalnya:

```bash
python3 -m http.server 8000
```

lalu buka http://localhost:8000. Jangan membuka file langsung dengan `file://`; gunakan server statis.

React, Tailwind, dan font Google dimuat dari internet, jadi perlu koneksi internet.

## Struktur

| File | Isi |
| --- | --- |
| `index.html` | Halaman dan pemuatan pustaka |
| `app.jsx` | Sumber seluruh komponen React |
| `app.js` | Hasil kompilasi `app.jsx` yang dimuat `index.html` (buat ulang setelah mengubah `app.jsx`) |
| `pptx-export.js` | Export PPTX |
| `styles.css` | Tema aplikasi dan gaya dasar |
| `fonts/` | Font yang disematkan ke file PPTX |
| `logos/` | Logo brand (varian terang `-d` dan gelap `-l`) |
| `photos/` | Foto sales |
| `logo.png`, `login-bg.jpg`, `favicon.png` | Logo perusahaan, latar login, ikon |

## Menambah tema slide

Tambahkan satu entri di `SLIDE_THEMES` pada `app.jsx` dengan kunci warna yang sama seperti tema lain (`paper`, `header`, `bars`, `target`, dan seterusnya). Tema otomatis muncul di pemilih, tetapi daftarkan juga kuncinya di fungsi `themeKey` (sekarang hanya mengenali `skeuo` dan `sage`; kunci lain dianggap Glass). Setelah itu buat ulang `app.js`.

## Database

Isi deck disimpan sebagai satu baris JSON di tabel `public.lp_deck` (id `utama`) pada Supabase. Aplikasi membaca saat dibuka dan menyimpan otomatis sekitar 1 detik setelah perubahan. Tabel hanya bisa diakses admin yang login; sales lewat fungsi database yang memeriksa password. Jika koneksi gagal, aplikasi menampilkan peringatan dan tidak menimpa data di database.

## Catatan performa

Halaman memuat `app.js` (hasil kompilasi `app.jsx`, sudah diperkecil) sehingga tidak perlu Babel di browser.
`app.jsx` tetap menjadi sumber; setelah mengubahnya, buat ulang `app.js` dengan esbuild
(`esbuild app.jsx --outfile=app.js --minify --target=es2019 --format=iife --loader:.jsx=jsx`).

## Warna persen
Persentase capaian (0–100%) diwarnai gradasi merah, oranye, hijau; tiap besaran persen punya warna sendiri (fungsi `pcol` di `app.jsx`). Di atas 100% tetap hijau penuh.

## Aturan target
Target sebuah brand pada satu bulan hanya dihitung dan ditampilkan jika omzet bulan itu sudah diisi. Omzet kosong berarti perhitungan belum selesai (target diabaikan, meski terisi). Omzet yang diisi 0 tetap dihitung (capaian 0%).

## Logo brand
Logo brand ada di folder `logos/` dan dipetakan per nama brand (tanpa spasi/huruf besar-kecil) lewat `BRAND_LOGOS` di `app.jsx`. Logo tampil di kiri atas kartu brand (tinggi maks 40px, lebar maks 45%), nama brand tetap rata kanan. Brand tanpa logo tampil seperti biasa. Saat ini: DEKKSON, BELLEZZA, SOLID, HEMMEN, SMCO, RINOKS. Setelah mengubah `app.jsx`, buat ulang `app.js`.

### Menu admin: Logo brand
Menu > Logo brand: pilih nama brand (diambil dari semua slide sales), upload gambar (dipangkas dari ruang putih dan diperkecil otomatis di browser), lalu disimpan di data deck (`logos`). Logo kustom menggantikan logo bawaan di folder `logos/`; "Hapus logo" menghapus yang kustom. Saklar "Tampilkan logo" berlaku untuk semua kartu: brand yang punya logo menampilkan logo saja di tengah kartu (nama disembunyikan), brand tanpa logo menampilkan nama.

Semua logo tampil tanpa latar dan tanpa warna asli (siluet): putih di tema gelap, hitam di tema terang. Setiap logo punya dua varian (`logos/<nama>-d.png` untuk terang, `-l.png` untuk gelap); logo yang diupload lewat menu dibuat otomatis di browser.

### Menu admin: Foto sales
Klik foto sales langsung di slide (mode edit, admin) untuk membuka menu Foto sales, atau lewat Menu > Foto sales: pilih sales, upload foto. Tombol "Balik (mirror)" membalik arah foto. Latar dihapus otomatis di browser (hasil terbaik dari latar polos/gradasi atau PNG transparan), dipangkas, tepi bawah dipudarkan dan disimpan di data deck (`photos`). Foto tampil di kiri atas slide sales dan slide kesimpulannya, menggantikan logo perusahaan. Tidak ada foto default: foto tiap sales disimpan di data deck (`photos[idSales]`). Foto 11 sales (Toni, Indah, Rifa, Yeni, Waida, Tita, Ardi, Tyas, Yoga, Fuad, Mas R) sudah diisikan ke database sebagai alamat file di folder `photos/`; "Hapus foto" benar-benar menghapusnya dan slide kembali memakai logo perusahaan, sedangkan upload menimpa foto lama. Saklar "Tampilkan foto" berlaku untuk semua slide.
