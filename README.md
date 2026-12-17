<img src="icons/Icon-192.png" width="60" alt="MathHUB">

# MathHUB

**Matematik KSSM · Tingkatan 2 · Bab 13**

[Buka MathHUB](https://undead41.github.io/MathHUB/) · [Muat turun APK Android](https://github.com/unDead41/MathHUB/releases/latest)

Untuk Android 8.0 ke atas, pilih fail **.apk** di bahagian **Assets** dan buka pada telefon. Aplikasi menggunakan Android WebView. Permainan solo dan chat luar talian boleh digunakan tanpa internet. Kemajuan tetamu dalam pelayar dan aplikasi disimpan berasingan.

Teroka kebarangkalian mudah dalam Bahasa Melayu atau Inggeris. Mulakan dengan empat modul berpandu, uji ramalan melalui simulasi, kemudian semak pemahaman dengan kuiz.

- [Simulasi syiling dan dadu](https://undead41.github.io/MathHUB/#/lab)
- [Bank 24 soalan dengan petunjuk](https://undead41.github.io/MathHUB/#/bank)
- [Lawan AI](https://undead41.github.io/MathHUB/#/duel) — pilih aras dan 3, 5 atau 10 soalan. Semak jalan kerja selepas menjawab dan [lihat rekod perlawanan](https://undead41.github.io/MathHUB/#/progress?section=duel).
- [Zon Peluang Royale](https://undead41.github.io/MathHUB/#/royale) — main solo dengan AI atau kongsi kod bilik untuk bermain bersama rakan.
- [Kuiz Bab 13](https://undead41.github.io/MathHUB/#/quiz)

Mod tetamu menyimpan kemajuan dalam pelayar semasa. Gunakan pelayar yang menyokong WebGL 2 untuk paparan 3D.

## Mula dengan ChatGPT

1. **[Muat turun ZIP projek Flutter](https://github.com/unDead41/MathHUB/archive/refs/heads/source.zip)** dan ekstrak. Cari `CHATGPT.txt` di sebelah `pubspec.yaml`. Butang **Code** pada cabang `main` memberi fail laman web.
2. Lampirkan ZIP projek dalam ChatGPT jika disokong, atau buka folder projek dalam Codex. Salin mesej ini.

```text
Baca CHATGPT.txt, README.md dan docs/SETUP.md dalam projek MathHUB ini.
Bantu saya jalankan kod sedia ada dalam Chrome sebagai tetamu.
Terangkan dalam BM langkah demi langkah mengikut sistem operasi saya.
Jika anda tidak boleh membaca ZIP, minta fail yang diperlukan.
```

3. Jika ZIP tidak dapat dibaca, salin [arahan penuh untuk ChatGPT](https://raw.githubusercontent.com/unDead41/MathHUB/source/CHATGPT.txt) dan lampirkan [panduan setup](https://github.com/unDead41/MathHUB/blob/source/docs/SETUP.md) dan [pubspec.yaml](https://github.com/unDead41/MathHUB/blob/source/pubspec.yaml) daripada folder tadi. Simpan kata laluan, kunci dan maklumat murid di luar chat.

## Pembangunan

Cabang [source](https://github.com/unDead41/MathHUB/tree/source) mengandungi [kod aplikasi](https://github.com/unDead41/MathHUB/tree/source/lib), [migrasi SQL dan fungsi pelayan](https://github.com/unDead41/MathHUB/tree/source/supabase), [binaan Android](https://github.com/unDead41/MathHUB/tree/source/tool/android), [ujian](https://github.com/unDead41/MathHUB/tree/source/test) dan [skill Codex](https://github.com/unDead41/MathHUB/blob/source/.agents/skills/mathhub/SKILL.md). Cabang `main` digunakan untuk GitHub Pages.

**[Panduan setup kod, pangkalan data, pelayan dan APK](https://github.com/unDead41/MathHUB/blob/source/docs/SETUP.md)** · [Muat turun kod sumber ZIP](https://github.com/unDead41/MathHUB/archive/refs/heads/source.zip)

```powershell
git clone --branch source https://github.com/unDead41/MathHUB.git
cd MathHUB
```
