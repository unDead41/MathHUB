# MathHUB

[Buka MathHUB](https://undead41.github.io/MathHUB/) · [APK Android](https://github.com/unDead41/MathHUB/releases/latest) · [Panduan setup lengkap](docs/SETUP.md) · [Skill Codex MathHUB](.agents/skills/mathhub/SKILL.md)

Aplikasi pembelajaran Matematik KSSM untuk web. Kandungan semasa meliputi Tingkatan 2, Bab 13, Kebarangkalian Mudah. Label antara muka dan bahan pembelajaran tersedia dalam Bahasa Melayu dan Inggeris.

**Nak guna untuk belajar?** Buka [MathHUB](https://undead41.github.io/MathHUB/) sebagai tetamu. Pada Android 8.0 ke atas, anda juga boleh pasang fail `.apk` daripada [Releases](https://github.com/unDead41/MathHUB/releases/latest). Kemajuan tetamu dalam pelayar dan APK disimpan berasingan.

## Mula dengan ChatGPT

1. [Muat turun ZIP kod sumber](https://github.com/unDead41/MathHUB/archive/refs/heads/source.zip) dan ekstrak. Buka folder yang mengandungi `pubspec.yaml`, `lib` dan [CHATGPT.txt](CHATGPT.txt). ZIP automatik dalam keluaran APK v1.04.5 mengandungi binaan web.
2. **ChatGPT** — lampirkan ZIP kod jika disokong. **Codex** — buka folder yang diekstrak. Salin arahan di bawah dan ubah baris terakhir jika perlu.

```text
Baca CHATGPT.txt, README.md dan docs/SETUP.md dalam projek MathHUB ini.
Bantu saya jalankan kod sedia ada dalam Chrome sebagai tetamu.
Ikut sistem operasi saya. Terangkan dalam BM dan semak hasil setiap langkah.
Jika fail tidak boleh dibaca, beritahu fail tepat yang perlu saya lampirkan.
Selepas berjaya, tunjukkan di mana saya boleh mengubah kandungan kuiz.
```

3. Jika ZIP tidak boleh dibuka dalam chat, tampal [teks arahan penuh](https://raw.githubusercontent.com/unDead41/MathHUB/source/CHATGPT.txt) dan lampirkan [panduan setup](docs/SETUP.md) serta [pubspec.yaml](pubspec.yaml). Kongsi fail kod berkaitan apabila diperlukan. Jangan sertakan data murid atau kunci rahsia.

**Tanda berjaya** — halaman utama dibuka, anda boleh jawab satu soalan di Bank Soalan dan semak jalan kerja. Untuk ujian pertama, pilih **Luar talian** dalam Tanya AI. Anda tidak perlu menyediakan kunci OpenAI untuk langkah ini.

Untuk [pangkalan data sendiri](docs/SETUP.md#pangkalan-data), [Emberlyn dalam talian](docs/SETUP.md#pelayan-emberlyn), [Royale](docs/SETUP.md#pelayan-royale) atau [binaan APK](docs/SETUP.md#apk-android), ikut bahagian yang berkaitan. Salinan kod asal menunjuk ke perkhidmatan MathHUB. Tukar sambungan kepada projek ujian sendiri sebelum menguji akaun atau operasi pelayan.

## Kandungan dan sumber

Bahan dibina berpandukan buku teks Matematik Tingkatan 2 KSSM dan Mathematics Form 2 KSSM, halaman 276–293, serta DSKP Matematik Tingkatan 2, halaman 81–84. Soalan latihan dan contoh diolah untuk aplikasi.

| Modul | Standard | Aktiviti |
|---|---|---|
| 13.1 | 13.1.1 dan 13.1.2 | Simulasi syiling dan dadu, nisbah, graf dan kesan saiz sampel |
| 13.2 | 13.2.1 hingga 13.2.3 | Ruang sampel, gambar rajah pokok dua lambungan serta peristiwa |
| 13.3 | 13.3.1 dan 13.3.2 | Pemilihan unsur pelengkap dan pengiraan kebarangkalian |
| 13.4 | 13.4.1 | Penyelesaian masalah harian |

Setiap modul mengandungi konsep, contoh interaktif, aktiviti dan semakan. Anggaran masa modul ialah panduan. Bank soalan mengandungi 24 latihan tambahan. Kuiz 8 soalan direkodkan secara berasingan. Setiap soalan dalam bank, semakan modul, kuiz dan perlawanan mempunyai petunjuk pilihan dalam kedua-dua bahasa. Petunjuk menerangkan strategi sebelum murid membuat pilihan. Jalan kerja lengkap hanya dipaparkan selepas murid menjawab.

| Aras | Latihan | Lawan AI | Cubaan AI setiap pusingan |
|---|---|---|---|
| Asas | 8 soalan konsep asas | Bilang kesudahan | 12 |
| Sederhana | 8 soalan aplikasi konsep | Gunakan pelengkap dan tapis kesudahan | 100 |
| Lanjutan | 8 soalan penaakulan | Gabungkan dua syarat | 1 200 |

Setiap aras menyediakan dua soalan bagi setiap modul. Luncurkan bar tab modul untuk melihat semua pilihan. Leret senarai soalan untuk menukar modul sambil mengekalkan aras. Lawan AI menganggarkan kebarangkalian menggunakan simulasi Monte Carlo dalam Supabase atau pada peranti jika sambungan gagal dan memilih pecahan terdekat sebelum pengguna menjawab. Keputusan AI boleh berbeza antara perlawanan. Tiada panggilan kepada Emberlyn atau model bahasa.

## Emberlyn (AI Assistant MathHUB)

Buka **Tanya AI** di web. Cuba “hi boleh tolong saya x”, kemudian “nak tips belajar matematik” dan “beri satu lagi”. Mod **GPT** menggunakan GPT-6 Luna untuk setiap mesej yang dibenarkan, termasuk sapaan, soalan susulan dan latihan. Pilih **Guna GPT** semasa permintaan pertama dalam tab atau pilih **Luar talian** untuk menjawab pada peranti. Tekan butang mod untuk menukarnya.

Untuk melatih semula model, kemas kini contoh dalam `tool/emberlyn_ai/topics.tsv`, pasang NumPy dan SciPy, kemudian jalankan `python tool/emberlyn_ai/train.py`. Skrip menjana `lib/study_ai_weights.g.dart` daripada contoh dan katalog. Ia tidak menggunakan perbualan murid.

Selepas persetujuan, fungsi Supabase `emberlyn-luna` menerima bahasa, teks mesej semasa, sehingga dua pasangan mesej dan jawapan GPT terkini daripada perbualan yang sama, serta bahan latihan atau hasil pengiraan yang berkaitan. Pelayan menggunakan OpenAI Responses dengan `store: false`. Permintaan tidak menyertakan profil, ID akaun atau teks mesej luar talian. Elakkan butiran peribadi. Muat semula tab untuk mengosongkan sejarah setempat. Penghantaran yang telah berlaku tidak boleh ditarik balik dengan memuat semula tab.

Pelayan menapis input dan output. Carian web hanya dibenarkan pada domain pendidikan yang diluluskan dan memerlukan pautan rujukan. Perbualan biasa boleh dijawab tanpa carian. Setiap mesej GPT menggunakan kredit API. Semak jawapan bersama guru kerana model boleh tersilap. Tapisan BM dan BI boleh terlepas variasi ejaan. Mod luar talian menyokong pengiraan, latihan, tip serta 90 topik BM dan BI. Jika kuota habis atau sambungan gagal, aplikasi melabelkan jawapan sandaran yang tersedia pada peranti. Pelayan masih menerima permintaan kata kunci daripada versi terdahulu.

Simpan `MATHHUB_OPENAI_API_KEY` dalam Supabase Edge Function Secrets sahaja. Gunakan projek API dengan akses kepada Responses, carian web dan Moderations. Carian menggunakan kredit API. Tetapkan `MATHHUB_LUNA_DAILY_LIMIT` kepada 0 untuk menghentikan carian atau 1 hingga 500 untuk mengawal bilangan percubaan sehari mengikut UTC. Lalainya 40 sehari dan maksimum 8 seminit untuk semua pelawat. Ia mengehadkan percubaan, bukan amaun bil. Hanya pelayan boleh menulis pembilang melalui `mathhub_reserve_luna`. Kunci awam aplikasi dan CORS mengehadkan laluan biasa pelayar tetapi tidak mengesahkan identiti individu. Fungsi membenarkan tetamu melalui semakan kunci awam sendiri, dengan `verify_jwt=false`. Jangan terbitkan rahsia dalam Flutter, Git atau Pages.

Selepas menyunting katalog, domain atau `tool/emberlyn_ai/luna_terms.txt`, jalankan `node tool/emberlyn_ai/bundle.mjs`. Uji dengan `node tool/test_luna.mjs`, `node tool/test_luna_budget.mjs` dan `flutter test test/luna_test.dart`. Kemas kini fungsi bersama `topics.mjs` dan bina semula aplikasi. Ujian pelayan tersebut menggunakan respons simulasi dan PGlite.

Untuk mengemas kini rujukan, semak kandungan dan pautan asal, kemas kini padanan BM dan BI dalam `lib/study_topics.dart` dan sediakan edisi baharu `web/assets/emberlyn-study-v1.json`. Selaraskan nama aset dan SHA-256 di `lib/study_references.dart` serta ujian. Jalankan `flutter test test/study_references_test.dart test/emberlyn_chat_test.dart`. Uji pratonton dalam WebKit dengan `node tool/test_emberlyn_webkit.mjs http://127.0.0.1:53213/` selepas memasang WebKit untuk Playwright. Ujian ini menyemak fokus dan perubahan ruang paparan. Kemunculan papan kekunci sistem perlu disahkan pada peranti fizikal.

## Interaksi dan paparan

Pada telefon, empat pintasan bulat membuka pembelajaran, nota, bank soalan dan simulasi. Pada desktop, gerakkan penuding ke atas kad atau gunakan kekunci Tab untuk melihat fokus kawalan. Bar nipis di atas kandungan menunjukkan kedudukan skrol.

Three.js menggunakan satu konteks WebGL 2 untuk roda, diagram modul, contoh, model AI, alat bantu dan simulasi. Model boleh diseret pada skrin contoh dan simulasi. Pergerakan latar dihentikan apabila model terkeluar daripada paparan, tab pelayar tersembunyi atau tetapan kurang gerakan diaktifkan. Jika WebGL 2 tidak tersedia untuk model, ilustrasi utama menggunakan pelukis Flutter. Data, formula dan hasil simulasi disediakan berasingan daripada model.

## Menjalankan pratonton

Gunakan Flutter SDK 3.47.9 atau versi serasi. Jalankan arahan di direktori projek.

```powershell
flutter pub get
flutter build web --wasm --no-web-resources-cdn
python -m http.server 53213 --bind 127.0.0.1 --directory build/web
```

Buka [MathHUB tempatan](http://127.0.0.1:53213/). Flutter memilih WebAssembly pada pelayar yang serasi dan menggunakan JavaScript sebagai pilihan sandaran. Semasa menyemak binaan, pastikan fail `main.dart.mjs`, `main.dart.wasm`, `main.dart.js` dan direktori `canvaskit/` disertakan.

Gunakan pelayar yang menyokong WebGL 2 untuk paparan 3D. Pengiraan simulasi dibuat dalam Dart dan dipaparkan oleh Three.js. Formula LaTeX dirender secara tempatan dengan flutter_math_fork. Kod sumber model terdapat di `tool/model.js` dan `tool/diagrams.js`. Binaan terbundel berada di `web/model.js`.

## GitHub Pages

Satu repositori [MathHUB](https://github.com/unDead41/MathHUB) menyimpan kod di cabang [source](https://github.com/unDead41/MathHUB/tree/source) dan binaan GitHub Pages di `main`. Gunakan PowerShell 7.3 atau lebih baharu untuk menjalankan `./tool/publish-pages.ps1` bagi menyediakan pratonton. Ikut [panduan penerbitan](docs/SETUP.md#penerbitan) untuk menguji dan menerbitkan binaan.

## Data dan Supabase

### Bank soalan dan Lawan AI

- Apabila Bank soalan dibuka, `LearningStore.loadBank` mendapatkan 24 soalan yang diterbitkan dalam `mathhub_questions`. Soalan, petunjuk, pilihan, langkah BM/BI dan LaTeX ialah bahan latihan awam. Versi terakhir yang lengkap disimpan dalam pelayar. Soalan yang sedang dijawab kekal sama sepanjang sesi itu.
- Versi kandungan 2 (`content_revision`) memperkenalkan istilah penuh sebelum simbol dalam soalan dan jalan kerja. Jika salinan pelayar atau pelayan masih menggunakan versi lama, aplikasi menggunakan katalog terkini yang sah dalam pelayar atau salinan terbina dalam aplikasi.
- Untuk menyunting kandungan, tambah migrasi baharu. Kekalkan ID, kedudukan pilihan dan indeks jawapan bagi kursus `f2-c13-v1`. Pastikan salinan luar talian dalam `lib/bank.dart` dan ujian katalog sepadan dengan terbitan terbaru. Gunakan versi kursus baharu jika maksud indeks berubah.
- `mathhub_simulate_duel` menerima aras 0 hingga 2 dan 3, 5 atau 10 pusingan. Permintaan hanya mengandungi bilangan kesudahan, indeks peristiwa dan pengangka pilihan. Bot memilih pecahan terdekat sebelum murid menjawab. Jika respons tidak sah atau melebihi empat saat, aplikasi menggunakan simulasi pada peranti bagi seluruh perlawanan.
- Tetamu menyimpan sejarah pada peranti. Bagi akaun, `mathhub_duels` menyimpan satu rekod setiap perlawanan lengkap. Pangkalan data mengira skor daripada pilihan dan kunci yang dihantar. Rekod ini untuk latihan individu kerana perlawanan luar talian juga diterima. RLS mengehadkan bacaan dan penambahan kepada pemilik. Penghantaran semula menggunakan ID perlawanan yang sama.

### Profil dan analisis pembelajaran

- `LearningStore.profile` mengembalikan `StudentProfile?`. Gunakan `c.state.profile?.displayName` untuk nama paparan pilihan. Nilai `schoolForm` ialah 1 hingga 5 dan `avatar` ialah 0 hingga 5. Apabila profil belum dibuat, gunakan sapaan neutral.
- Widget `StudentAvatar(avatar: index, size: 48)` menerima indeks avatar. Gunakan `c.state.profile?.avatar ?? 0` untuk pilihan lalai.
- `StudyReport(c.state.activity, bank)` mengira ketepatan per modul menggunakan kuiz lengkap dan setiap jawapan bank yang dihantar, termasuk cubaan semula. Jawapan kuiz separa, semakan modul dan perlawanan AI dikecualikan. Tiada markah diberikan kepada modul yang belum dicuba.
- Data tetamu dan akaun disimpan berasingan. Pilihan tingkatan ialah maklumat profil. Kandungan aktif kekal pada Tingkatan 2, Bab 13.

MathHUB membuka halaman belajar terus untuk tetamu. Ikon akaun memberi pilihan untuk log masuk, mendaftar, menghantar semula pengesahan dan meminta pautan pemulihan. Pengguna yang sudah log masuk boleh menukar kata laluan atau log keluar. Buka pautan terkini dalam pelayar dan profil asal supaya Supabase boleh menyemak kod PKCE. Jika pautan sudah luput, minta pautan baharu.

Project1 menggunakan `https://undead41.github.io/MathHUB/` untuk URL laman dan pautan kembali. Perkhidmatan e-mel lalai Supabase mengehadkan pengesahan dan pemulihan kepada ahli pasukan projek. Murid boleh menggunakan semua aktiviti sebagai tetamu. Selepas [SMTP tersendiri](https://supabase.com/docs/guides/auth/auth-smtp) dikonfigurasi dan diuji, gunakan `./tool/publish-pages.ps1 -PublicSignup -Publish` untuk menyembunyikan makluman had e-mel pasukan. Pilihan ini hanya mengubah teks antara muka.

Konfigurasi pelanggan awam dalam `lib/identity.dart` merujuk kepada projek codeRed / Project1. Jangan letakkan kunci pentadbir dalam aplikasi. Mod tetamu menyimpan kemajuan pada pelayar bagi alamat dan port yang sama. Rekod tetamu tidak dipindahkan ke akaun secara automatik. Kuiz yang belum dihantar, bahasa, tema dan kiraan perlawanan versi lama kekal tempatan. Cubaan bank soalan direkodkan secara individu dalam profil aktif. Pilihan jawapan pada skrin latihan dikosongkan apabila sesi latihan tamat.

Untuk projek baharu, jalankan semua migrasi dalam `supabase/migrations/` mengikut turutan cap masa. Jadual `mathhub_profiles` memegang profil yang boleh disunting oleh pemilik. Jadual `mathhub_practice` menyimpan ID cubaan, indeks soalan dan pilihan jawapan. Profil dikongsi antara kursus untuk akaun yang sama. Indeks untuk analisis terikat pada versi kursus. Data latihan terdahulu yang tidak pernah direkodkan tidak boleh dipulihkan.

Uji akses dengan `supabase/verify.sql`, `supabase/test_rls.sql`, `supabase/test_learner_data.sql` dan `supabase/test_games.sql`. Skrip ujian menggunakan transaksi sementara. Dalam Authentication → URL Configuration, benarkan `https://undead41.github.io/MathHUB/`.

Rekod modul yang selesai dan jawapan kuiz lengkap untuk pengguna berdaftar disegerakkan menggunakan Supabase Auth dan PostgreSQL dengan RLS. Markah dikira dalam pangkalan data. Rekod hanya boleh dibaca dan ditambah oleh pemilik. Jika penghantaran gagal, data menunggu dalam cache akaun berkaitan dan dicuba semula. Kunci versi bahan ialah `f2-c13-v1`. Ubah versi jika susunan soalan atau skema jawapan berubah. Ujian simulasi tidak mengesahkan pangkalan data hos.

## Semakan pembangunan

```powershell
flutter analyze
flutter test
npm.cmd ci --prefix tool
npm.cmd test --prefix tool
npm.cmd run build --prefix tool
```

Ujian Dart meliputi modul, matematik, responsif, navigasi, latihan, kuiz, perlawanan dan klien Supabase dengan respons HTTP simulasi. Ujian PGlite menggunakan PostgreSQL dalam memori dengan peranan ujian. Arahan npm terakhir hanya diperlukan apabila kod Three.js berubah. Bina semula web selepas perubahan.

Jalankan `supabase/test_rls.sql` sebagai satu pertanyaan untuk menguji dua pengguna sementara, markah, penghantaran berulang dan pengasingan rekod. Blok ujian membatalkan perubahan dan memastikan tiada data ujian yang kekal. Semak pencetus khusus sebelum menjalankannya pada projek lain.

