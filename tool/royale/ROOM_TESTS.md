# Ujian bilik Zon Peluang Royale

Gunakan Node.js 22 atau lebih baharu. Dari direktori projek, pasang kebergantungan dan pelayar sekali.

```powershell
npm.cmd ci --prefix tool
npm.cmd --prefix tool exec -- playwright install chromium
```

## Jalankan ujian

Ujian enjin menggunakan saluran tempatan dan jam simulasi. Ujian WebRTC menggunakan 20 sesi permainan dalam satu halaman Chromium, 19 sambungan WebRTC sebenar dan penghantaran tawaran serta jawapan secara tempatan. Kedua-duanya boleh dijalankan tanpa bilik dalam talian.

```powershell
npm.cmd --prefix tool run test:royale
npm.cmd --prefix tool run test:royale:rtc
npm.cmd --prefix tool run test:royale:turn
```

Ujian E2E membuka dua sesi Chromium berasingan dan menggunakan sambungan Supabase Realtime aplikasi. Hos menggunakan BM pada desktop 1280 × 960. Tetamu menggunakan BI dan kawalan sentuh pada paparan 390 × 844. Kedua-duanya menggunakan profil sementara. Tiada akaun atau kunci pentadbir diperlukan.

Pilih sama ada binaan tempatan yang sedang berjalan atau laman GitHub Pages. Skrip membuka laluan `#/royale` sendiri. Binaan tempatan juga perlu dapat mencapai Realtime melalui internet.

```powershell
npm.cmd --prefix tool run test:royale:room -- --url http://127.0.0.1:53213/
npm.cmd --prefix tool run test:royale:room -- --url http://127.0.0.1:53213/ --capacity
npm.cmd --prefix tool run test:royale:room -- --url http://127.0.0.1:53213/ --play20
```

- `--live` membuka [MathHUB](https://undead41.github.io/MathHUB/#/royale) dan mencipta bilik sementara untuk ujian itu sahaja.
- `--capacity` menambah 18 tetamu satu demi satu. Semua 20 pemain menggunakan perisai dan menunggu hingga masa tamat, kemudian skrip menyemak kedudukan pada setiap skrin.
- `--play20` menambah 18 tetamu satu demi satu. Skrip mengawal kesemua 20 pemain untuk menyeberangi jambatan, memilih zon dan bermain hingga keputusan akhir. Ujian `test:royale:rtc` menguji kemasukan 19 tetamu serentak tanpa melalui borang Flutter.
- Kedua-dua pilihan memeriksa 19 sambungan hos, penolakan pemain ke-21, tiada permintaan isyarat tambahan semasa permainan dan kemas kini lobi selepas 18 tetamu keluar. Dua pemain meneruskan ujian biasa. Sesi tambahan cuba masuk selepas perlawanan bermula.
- `--video` merakam paparan hos dan tetamu utama. Rakaman mentah boleh memaparkan kod bilik sementara.
- `--headed` memaparkan tetingkap pelayar semasa ujian.

## Ujian TURN dan sambungan sandaran pada Windows

Pratonton khas ini hanya menerima sambungan daripada komputer sendiri. Akaun Windows yang membuat ujian menyimpan kunci TURN Cloudflare dalam `%LOCALAPPDATA%\MathHUB\royale-turn.dpapi`. Kunci asal tidak diperlukan dalam binaan Flutter atau dalam Git. Jika binaan belum ada, jalankan dua arahan pertama. Jika sudah ada, mulakan pratonton sahaja.

```powershell
npm.cmd --prefix tool run build:royale
flutter build web --wasm --no-web-resources-cdn --output build/impl5-rtc-web
./tool/start_royale_turn.ps1
```

Buka [bilik ujian tempatan](http://127.0.0.1:54125/#/royale). Perkhidmatan pada port 54130 mengeluarkan akses Cloudflare sementara untuk satu jam dan menerima sambungan WebSocket sandaran. Hanya salinan `index.html` di dalam folder binaan tempatan mendapat alamat ini. Jangan terbitkan salinan ujian ini.

Jalankan ujian daripada terminal kedua. Pilihan `--relay` menggunakan kuota TURN sebenar. Ujian `--switch` menggunakan sambungan biasa sebelum memutuskan satu saluran semasa permainan.

```powershell
npm.cmd --prefix tool run test:royale:rtc -- --turn-offline
npm.cmd --prefix tool run test:royale:rtc -- --relay
npm.cmd --prefix tool run test:royale:rtc -- --socket
npm.cmd --prefix tool run test:royale:rtc -- --switch
npm.cmd --prefix tool run test:royale:room -- --url http://127.0.0.1:54125/ --play20 --relay
npm.cmd --prefix tool run test:royale:room -- --url http://127.0.0.1:54125/ --play20 --socket
```

- `--turn-offline` memutuskan permintaan akses TURN dan mengesahkan 20 pemain melalui sambungan terus.
- `--relay` menyekat sambungan terus dan sandaran WebSocket. Ujian bilik menyemak jenis sambungan terpilih dan bilangan bait dua hala sebelum serta selepas perlawanan.
- `--socket` mematikan WebRTC supaya semua 19 sambungan tetamu menggunakan WebSocket tempatan.
- `--switch` menyemak bahawa pemain kekal di tempat yang sama apabila saluran WebRTC beralih kepada WebSocket.

## Semakan dan bukti

Hos mengurus simulasi. Supabase Realtime menemukan hos dan tetamu melalui kod bilik serta membawa tawaran dan jawapan WebRTC. Setiap tetamu menghantar kawalan terus kepada hos. Hos memampatkan keadaan permainan sekali bagi setiap kemas kini dan menghantarnya kepada semua tetamu yang menyokong penyahmampatan. Permainan tidak menulis pergerakan ke pangkalan data.

Ujian pelayar pada satu komputer tidak mengukur rangkaian sekolah atau keupayaan telefon hos melayan 19 tetamu. Hos perlu kekal dalam permainan. WebRTC memilih laluan terus atau TURN yang tersedia. Jika akses sementara gagal, sambungan terus masih dicuba. WebSocket tempatan membantu apabila kedua-dua laluan gagal. Supabase masih diperlukan untuk mencari bilik dan memulakan sambungan. Laman awam tidak mendapat akses kepada perkhidmatan tempatan ini.

Harness menguji pengesahan kod, nama 10 aksara, profil dan kawalan berasingan, jeda hos, ketiga-tiga pusingan, podium, 20 kedudukan dan bilangan mahkota pada setiap skrin. Selepas keputusan, hos memulakan perlawanan baharu dalam bilik sama dan menutup bilik. Tetamu cuba menyertai semula dengan kod lama.

Harness membaca keadaan permainan untuk menunggu perubahan dan menyemak hasil. Ia menggunakan input pelayar untuk bermain. Masa, kebarangkalian dan markah ditentukan oleh aplikasi. Jika kedua-dua pemain tersingkir awal, harness menyemak keputusan dan mencuba lagi dalam bilik sama sehingga tiga perlawanan. Ia melaporkan kegagalan jika pusingan ketiga masih belum dimainkan. Kegagalan semakan lain terus menghentikan ujian.

Setiap larian menulis `report.json`, tangkapan skrin dan rakaman pilihan dalam `output/playwright/royale-room/<masa-UTC>/`. Laporan merangkumi semakan, keputusan, ralat dan bilangan bingkai WebSocket yang dihantar dan diterima. Kod keluar selain sifar menandakan ujian gagal. Buka imej `failure-*.png` dan semak medan `failure` jika tersedia.
