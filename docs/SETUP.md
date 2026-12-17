# Setup MathHUB

[Web](https://undead41.github.io/MathHUB/) · [APK](https://github.com/unDead41/MathHUB/releases/latest) · [Kod sumber](https://github.com/unDead41/MathHUB/tree/source) · [Muat turun ZIP kod](https://github.com/unDead41/MathHUB/archive/refs/heads/source.zip)

**Pertama kali guna ChatGPT untuk setup?** Buka [arahan yang boleh disalin](../CHATGPT.txt). Jika sudah memuat turun ZIP kod, ekstrak dan buka terminal dalam folder yang mengandungi `pubspec.yaml`. Langkau `git clone` dan `Set-Location MathHUB` di bawah. Mulakan dengan `flutter doctor`.

Satu repositori mempunyai dua cabang. Buat perubahan di `source`. GitHub Pages membaca fail web di akar `main`. Kedua-dua cabang mempunyai sejarah berasingan. ZIP automatik dalam keluaran Android v1.04.5 menggunakan commit laman web. Gunakan pautan ZIP kod di atas untuk mendapatkan projek Flutter.

## Mula di komputer baharu

Contoh menggunakan Windows, [PowerShell 7.3+](https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-windows), [Git](https://git-scm.com/downloads), [Flutter 3.47.9](https://docs.flutter.dev/install) dengan Dart 3.13.2 atau lebih baharu, [Node.js 24 bersama npm](https://nodejs.org/en/download) dan Chrome. [Python 3](https://www.python.org/downloads/) digunakan untuk pratonton HTTP di bawah. Jalankan arahan dari akar projek. Di macOS atau Linux gunakan `npm` untuk arahan npm individu.

```powershell
git clone --branch source https://github.com/unDead41/MathHUB.git
Set-Location MathHUB
flutter doctor
flutter pub get --enforce-lockfile
npm.cmd ci --prefix tool
flutter run -d chrome --web-port 53213
```

Biarkan terminal itu terbuka. Di Chrome, pilih **Bank Soalan**, jawab satu soalan dan semak jalan kerja. Cuba **Tanya AI → Luar talian**. Tekan `q` dalam terminal untuk menamatkan sesi Flutter. Jika port digunakan, pilih port kosong dan ikut URL yang dipaparkan Flutter.

| Jika ini berlaku | Tindakan |
| --- | --- |
| Terminal tidak mengenali `flutter` | Pastikan folder `bin` SDK Flutter ada dalam PATH. Buka terminal baharu dan cuba `flutter --version`. |
| `pubspec.yaml` atau `packages/emberlyn_core` hilang | Semak folder selepas ekstrak. Muat turun ZIP cabang `source` yang lengkap. |
| `flutter pub get --enforce-lockfile` gagal | Semak versi Dart dan Flutter serta mesej rangkaian. Kekalkan `pubspec.lock` semasa menyiasat. |
| Chrome tidak muncul dalam `flutter devices` | Semak pemasangan Chrome. Cuba `flutter run -d web-server --web-hostname 127.0.0.1 --web-port 53213` dan buka URL dalam pelayar. |
| Skrip PowerShell memerlukan versi 7.3 | Buka `pwsh` dan semak `$PSVersionTable.PSVersion`. Arahan Flutter individu juga boleh dijalankan terus. |

Untuk pratonton melalui pelayan HTTP tempatan yang hanya boleh dicapai dari komputer sendiri, hentikan proses sebelumnya dengan Ctrl+C dan jalankan arahan berikut.

```powershell
flutter build web --wasm --no-web-resources-cdn
python -m http.server 53213 --bind 127.0.0.1 --directory build/web
```

Buka [127.0.0.1:53213](http://127.0.0.1:53213/). Uji roda, semakan modul, kuiz dan chat luar talian. Fail `lib/identity.dart` merujuk projek Supabase MathHUB yang sedang digunakan. Gunakan mod tetamu untuk pratonton. Pilih projek ujian sendiri sebelum mencipta pengguna, menjalankan migrasi atau menguji penulisan data. Pelayan GPT produksi menerima permintaan daripada asal web yang diluluskan sahaja.

## Peta kod

| Tugas | Fail utama |
| --- | --- |
| Laluan, navigasi, tema, bahasa | `lib/main.dart`, `lib/workspace.dart`, `lib/settings.dart` |
| Pelajaran, bank, kuiz, kemajuan | `lib/content.dart`, `lib/bank.dart`, `lib/assessment.dart`, `lib/records.dart`, `lib/learning.dart` |
| Lawan AI | `lib/duel.dart`, `lib/duel_arena.dart`, `lib/duel_service.dart` |
| Emberlyn dan chat | `packages/emberlyn_core/`, `lib/emberlyn*.dart`, `lib/chat_tutor.dart`, `lib/luna.dart` |
| Pangkalan data, kuota dan GPT | `supabase/migrations/`, `supabase/functions/emberlyn-luna/` |
| Model 3D, Royale, QR | `tool/model.js`, `tool/royale/`, `lib/royale*.dart`, `assets/art/` |
| Android | `tool/android/` membungkus fail web dalam Android WebView |

Selepas mengubah sumber, jalankan arahan untuk bahagian yang berubah. Sertakan hasil yang dijana dalam commit bersama kod asal.

```powershell
npm.cmd --prefix tool run build
npm.cmd --prefix tool run build:royale
npm.cmd --prefix tool run build:scanner
node tool/emberlyn_ai/bundle.mjs
```

Arahan terakhir mengesahkan SHA-256 katalog yang disemak dan menjana bahan peranti serta kosa kata pelayan. Lihat [README](../README.md) untuk latihan semula model peranti pilihan.

## Pangkalan data

### Semakan tanpa pelayan

```powershell
npm.cmd --prefix tool test
node tool/test_luna_budget.mjs
```

Ujian ini menggunakan PostgreSQL dalam memori melalui PGlite. Semak keputusan PASS bagi pengasingan dua murid, pemarkahan, cubaan berulang, katalog dan had penggunaan.

### Projek ujian sendiri

Gunakan [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started) versi 3.6.0 untuk contoh ini. Fail `supabase/config.jsonc` sudah disediakan. Untuk menjalankan Postgres, Auth dan Realtime secara tempatan, mulakan Docker, kemudian jalankan `npx.cmd supabase@3.6.0 start`. Semak `npx.cmd supabase@3.6.0 status` di terminal peribadi. Jangan salin output kunci ke Git. Untuk tamatkan persekitaran tempatan, jalankan `npx.cmd supabase@3.6.0 stop`.

Untuk projek hos baharu, cipta projek kosong dan gunakan rujukan projek sendiri. Semak [panduan migrasi](https://supabase.com/docs/guides/deployment/database-migrations) dan [arahan db push](https://supabase.com/docs/reference/cli/supabase-db-push). CLI 3 menggunakan `--remote` untuk sasaran hos.

```powershell
$ref = Read-Host 'Project ref Supabase untuk ujian'
npx.cmd supabase@3.6.0 login
npx.cmd supabase@3.6.0 link --project-ref $ref
npx.cmd supabase@3.6.0 migration list --remote
npx.cmd supabase@3.6.0 db push --remote --dry-run
```

Pastikan sasaran betul dan semak apa yang menunggu. Jika sejarah bercanggah, bandingkan SQL dan cap masa dahulu. Selepas semakan, jalankan `npx.cmd supabase@3.6.0 db push --remote` untuk memasang migrasi yang belum wujud.

| Urutan fail | Fungsi |
| --- | --- |
| `20261216160456_mathhub_progress.sql` | Keputusan modul dan kuiz |
| `20261216162157_mathhub_learner_data.sql` | Profil dan cubaan latihan |
| `20261216164056_mathhub_games.sql` | Katalog soalan, simulasi AI dan rekod perlawanan |
| `20261216165556_mathhub_bank_terms.sql` | Edisi kedua bagi 24 soalan dan 138 langkah |
| `20261216212845_mathhub_luna_limits.sql` | Had permintaan AI melalui fungsi pelayan |

Semak `supabase/verify.sql` di SQL Editor dan jalankan ujian transaksi `test_rls.sql`, `test_learner_data.sql` dan `test_games.sql` pada projek ujian. Pastikan jadual kemajuan mempunyai RLS dan setiap pengguna hanya boleh membaca rekod sendiri. Kekalkan ID soalan dan versi kursus `f2-c13-v1` untuk mengekalkan padanan sejarah.

Tetapkan `projectUrl` dan `publishableKey` dalam `lib/identity.dart` kepada nilai **awam** projek ujian. Dalam Authentication → URL Configuration, masukkan URL laman serta URL kembali yang tepat termasuk garis miring akhir. Pautan PKCE mesti dibuka dalam profil pelayar asal. Konfigurasikan [SMTP](https://supabase.com/docs/guides/auth/auth-smtp) untuk e-mel pengguna luar pasukan. Pilihan `-PublicSignup` hanya mengubah mesej pada skrin.

## Pelayan Emberlyn

Aplikasi memanggil fungsi `emberlyn-luna`. Fungsi memeriksa asal laman, kunci awam projek, kandungan dan baki kuota sebelum menghubungi OpenAI. Mod tetamu menggunakan `verify_jwt=false` untuk fungsi ini sahaja. Kekalkan pemeriksaan dalam `luna.mjs`. Rujuk [konfigurasi fungsi](https://supabase.com/docs/guides/functions/function-configuration) dan [pengurusan rahsia](https://supabase.com/docs/guides/functions/secrets).

1. Dalam projek ujian, buka Edge Functions → Secrets. Simpan `MATHHUB_OPENAI_API_KEY` di situ. Tetapkan `MATHHUB_LUNA_DAILY_LIMIT` kepada `0` semasa persediaan untuk mengelakkan caj. Selepas bersedia, pilih had 1 hingga 500 permintaan sehari. Lalai ialah 40 sehari dan had tambahan 8 seminit untuk keseluruhan projek.
2. Pastikan fungsi menerima `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEYS` dan `SUPABASE_SECRET_KEYS` atau `SUPABASE_SERVICE_ROLE_KEY` daripada pelayan. Pastikan projek API boleh menggunakan model yang dinamakan dalam `luna.mjs`, moderasi dan carian jika diperlukan. Kunci rahsia tidak boleh dimasukkan ke dalam Flutter, WebView atau repositori.
3. Untuk laman sendiri, sesuaikan `origin` dalam `luna.mjs` dengan protokol dan hos tanpa laluan. Gunakan asal tempatan hanya pada fungsi ujian. Untuk domain berbeza, selaraskan juga `HOST` dan `BASE` di `tool/android/MainActivity.java` dan laluan binaan web.
4. Uji respons simulasi dan kuota. Apabila bersedia menerbitkan pelayan, jalankan arahan deploy terhadap projek ujian yang betul.

```powershell
node tool/test_luna.mjs
node tool/test_luna_budget.mjs
npx.cmd supabase@3.6.0 functions deploy emberlyn-luna --remote=$ref --use-api
npx.cmd supabase@3.6.0 functions list --remote=$ref
```

Semak status fungsi aktif. HTTP 403 biasanya menunjukkan asal laman tidak sepadan. Untuk 401 semak kunci awam, untuk 429 semak kuota dan untuk 503 semak konfigurasi rahsia atau fungsi had bajet. Pilih **Luar talian** bagi ujian tanpa penggunaan kredit.

## Pelayan Royale

Supabase Realtime mengurus penyertaan bilik dan jemputan QR. WebRTC membawa trafik perlawanan. Uji dalam dua sesi pelayar berasingan dengan satu bilik ujian sendiri.

```powershell
npm.cmd --prefix tool exec -- playwright install chromium webkit
npm.cmd --prefix tool run test:royale:rtc
npm.cmd --prefix tool run test:royale:qr -- http://127.0.0.1:53213/ --start --scanner
npm.cmd --prefix tool run test:royale:room -- --url http://127.0.0.1:53213/
node tool/test_emberlyn_webkit.mjs http://127.0.0.1:53213/
```

Untuk menguji TURN dan WebSocket pada Windows, gunakan binaan pratonton berasingan. Arahan ini membaca kunci secara tersembunyi dan membuang pemboleh ubah sesi selepas pelayan dihentikan.

```powershell
flutter build web --wasm --no-web-resources-cdn --output build/royale-local
$env:TURN_KEY_ID = Read-Host 'ID kunci TURN'
$env:TURN_KEY_API_TOKEN = Read-Host 'Token TURN' -MaskInput
try {
    node tool/royale_turn_server.mjs build/royale-local
} finally {
    $env:TURN_KEY_ID = $null
    $env:TURN_KEY_API_TOKEN = $null
}
```

Buka [pratonton Royale](http://127.0.0.1:54125/#/royale). Port 54130 menyediakan akses sementara dan sambungan sandaran tempatan. Laluan `--relay` boleh menggunakan kuota sebenar. Lihat [ujian bilik](../tool/royale/ROOM_TESTS.md). Jangan terbitkan binaan pratonton ini. Pages menggunakan WebRTC secara terus dan tidak menjalankan pelayan Node.

## Ujian dan skill Codex

```powershell
./tool/check-project.ps1 -Install
```

Pilihan `-Install` memasang kebergantungan terkunci dan menggantikan `tool/node_modules`. Untuk semakan seterusnya gunakan `./tool/check-project.ps1`. Tambah `-Browser` selepas memasang Chromium bagi ujian 20 pemain. Semak juga navigasi BM/BI, simpanan selepas muat semula, mod gelap, paparan telefon dan desktop.

Buka akar projek dalam Codex. [Skill MathHUB](../.agents/skills/mathhub/SKILL.md) disimpan dalam `.agents/skills/mathhub/`. Contoh arahan ialah “Gunakan $mathhub untuk semak perubahan Royale dan uji bilik sebelum penerbitan.” Skill ini boleh digunakan bersama panduan Flutter dan Supabase yang tersedia di mesin masing-masing.

## Penerbitan

Push perubahan kod ke `source`. Semak `git remote -v` dan nama cabang sebelum push. Dalam salinan yang diklon mengikut panduan ini, gunakan `git push origin source`. Jangan gabungkan `source` ke `main` kerana `main` ialah akar laman awam.

```powershell
./tool/publish-pages.ps1
```

Skrip menyediakan direktori `build/release-...` dengan asas `/MathHUB/` dan Git berasingan untuk fail awam. Semak `git -C $site diff --cached --name-status` selepas menetapkan `$site` kepada direktori itu. Untuk pratonton, salin kandungannya tanpa `.git` ke `build/preview/MathHUB/` dan hidangkan `build/preview` melalui Python. Setelah disahkan, pemilik boleh melakukan commit dan push `main` dari direktori keluaran yang diuji. Pilihan `-Publish` membina semula dan terus menerbitkan versi baharu.

### APK Android

Gunakan Windows, JDK 21 dengan `JAVA_HOME`, Android SDK Platform 36 dan Build Tools 36.0.0. Skrip membaca SDK daripada `%LOCALAPPDATA%\Android\sdk` atau parameter `-Sdk`. Pilih direktori keluaran Pages yang telah diuji.

```powershell
$site = Read-Host 'Laluan penuh direktori binaan Pages'
./tool/android/build-apk.ps1 -Site $site
$version = (Get-Content -Raw -LiteralPath (Join-Path $site 'version.json') | ConvertFrom-Json).version
$apk = "output/MathHUB-v$version.apk"
Get-FileHash -LiteralPath $apk -Algorithm SHA256
adb install -r $apk
```

Skrip membuat kunci pada binaan pertama di `%LOCALAPPDATA%\MathHUB\android-signing` dan menggunakan DPAPI untuk kata laluan. Simpan sandaran kunci dan kata laluan secara selamat. DPAPI bergantung pada akaun Windows asal. Pemasangan di atas APK rasmi memerlukan kunci asal. Pembangun lain boleh menggunakan ID aplikasi sendiri untuk ujian supaya aplikasi pengguna kekal terpasang.

Uji pelancaran tanpa internet, papan kekunci, Royale dan navigasi kembali pada peranti ujian. Naikkan versi dan nombor binaan di `pubspec.yaml` untuk keluaran seterusnya. Selepas kelulusan pemilik, muat naik APK bertandatangan ke [GitHub Releases](https://github.com/unDead41/MathHUB/releases) pada tag baharu. Muat turun semula dan bandingkan SHA-256. Jangan muat naik kunci tandatangan, token, fail .env, salinan data pengguna atau log.
