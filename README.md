# Dungeon RPG

> 3D ARPG dönüşümü `prototype/3d-mmorpg-foundation` dalında geliştiriliyor. `main` dalındaki eski 2D prototip bu çalışma sırasında korunur.

## 3D prototipi çalıştırma

1. Depoyu klonla ve `prototype/3d-mmorpg-foundation` dalına geç.
2. Godot **4.4.1** ile projeyi aç.
3. Ana sahne artık `res://scenes/3d/main_3d.tscn` olarak ayarlı.
4. Masaüstünde WASD ile hareket et, Space ile saldır; sağ fare tuşunu basılı tutup fareyi hareket ettirerek kamerayı döndür.
5. Android APK ve doğrulama günlükleri, bu dalın GitHub Actions çalıştırmasındaki Artifacts bölümünde üretilir.

Teknik kurulum, collision mask matrisi ve test listesi: [`docs/3d-core-architecture.md`](docs/3d-core-architecture.md) ve [`docs/3d-integration-checklist.md`](docs/3d-integration-checklist.md).

Karanlık atmosferli, tepeden görünümlü 2D zindan aksiyon oyunu.

## Android'e indirip kurma

1. Bu GitHub deposunda **Releases** bölümünü aç.
2. En üstteki en güncel sürümü seç.
3. **Assets** bölümündeki `DungeonRPG.apk` dosyasına dokunarak indir.
4. İndirme tamamlanınca APK dosyasını aç.
5. Android kurulum ekranında **Yükle** seçeneğine dokun.
6. Kurulum bitince oyunu aç.

Android, tarayıcıdan indirilen uygulamaların kurulumu için izin isterse ekrandaki yönlendirmeyi izleyerek yalnızca kullandığın tarayıcıya izin ver.

## Sürüm bulunmuyorsa

Henüz yayınlanmış bir sürüm yoksa Releases sayfasında APK görünmez. Yeni sürüm yayınlandığında indirme dosyası burada listelenir.
