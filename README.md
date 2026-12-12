# OneCity

Simulasi kota anime, offline, untuk Android. Dibuat dengan Godot 4.3.

## Struktur
- `scripts/game_state.gd`  : status kota, simulasi, reaksi warga, level (autoload)
- `scripts/city_grid.gd`   : grid kota 12x12, tap untuk bangun
- `scripts/phone_ui.gd`    : HP dengan 7 aplikasi (Tugas, Warga, Kabinet, Build, Pesan, Info, Setting)
- `scripts/tutorial.gd`    : tutorial pertama kali main
- `scripts/planet_select.gd`: pilih planet (Bumi, Mars, Bulan)
- `scripts/anime_avatar.gd`: karakter placeholder anime (akan diganti VRM)
- `.github/workflows/build-android.yml`: build APK otomatis

## Cara build
Push ke `main` lalu buka tab Actions, unduh artifact `OneCity-apk`.
Catatan: keystore di workflow hanya untuk uji coba.

## Rencana berikutnya
- Ganti placeholder dengan model VRM (addon godot-vrm)
- Aset ikon dan UI anime final
- Planet lain dan sistem perang dengan kota AI

## Versi 0.2.0
- Ikon aplikasi anime (`icon.png`) dan ikon peluncur Android
- Kota AI: Kota Sekutu (dagang), Kota Netral, Kota Agresor (bisa menyerang) di `scripts/rival_city.gd`
- Perbaikan variabel bentrok di `phone_ui.gd`

## Perbaikan 0.2.1
- Workflow tidak lagi memakai `setup-android@v3` (gagal karena sdkmanager bawaan runner). Sekarang memakai Android SDK bawaan runner.
