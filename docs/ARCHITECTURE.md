# Dungeon RPG — Sistem Mimarisi ve Denetim

## Denetlenen mevcut proje

Denetim, `architecture/rank-dungeon-foundation` dalındaki kaynak ağacına göre yapıldı.

- `project.godot`: Godot 4 projesi; ana sahne `res://scenes/main.tscn`, 960×540 canvas-items, Android uyumlu GL Compatibility renderer. Autoload tanımı yok.
- `scenes/main.tscn`: Tek sahne; `scripts/main.gd` ve hata durumunda gösterilmek üzere `BootFallback` CanvasLayer.
- `scripts/main.gd`: Menü, karakter seçimi, mobil dokunmatik input, hareket, saldırı, özel yetenek, düşman güncellemesi, oda geçişi, ödül ekranı, çizim ve sentezlenmiş ses tek script içinde.
- `scripts/game/progression.gd`: Seviye/XP/altın/HP/temel hasar.
- `scripts/game/pixel_art.gd`: Kodla çizilen piksel karakter/düşman görselleri.
- `export_presets.cfg`: Tek Android preset; arm64-v8a etkin, diğer ABI'ler kapalı, paket kimliği `com.dungeonrpg.game`, sürüm 0.1.2 / versionCode 3, debug anahtar yolu.
- `.github/workflows/*.yml`: Godot headless kontrolü ve Android APK üretimi.

Dosya ağacında bu denetim anında ayrı `.tres`, `.shader` veya ek `.tscn` oyun varlığı bulunmuyor. Bu nedenle ayrı shader materyali, sahne tabanlı oda kataloğu veya Resource tabanlı içerik verisi mevcutmuş gibi gösterilmemelidir.

## Yeni modüller

| Dosya | Sorumluluk |
|---|---|
| `scripts/data/rank_catalog.gd` | Beş sınıfa özel kaynak, saldırı, dodge, kombo, dallar, kartlar ve ULTRA imzaları |
| `scripts/systems/rank_system.gd` | E→D→C→B→A→S→SS→ULTRA→APEX rank XP, dal/kart seçimi |
| `scripts/systems/mood_engine.gd` | Ruh hâline göre animasyon, iptal penceresi, i-frame, aggro ve nadir kart ağırlığı profili |
| `scripts/systems/dungeon_graph.gd` | Deterministik çok rotalı zindan, biyom profilleri, tehlike kuralları, anahtarlı kısa yol ve erişilebilirlik doğrulaması |
| `scripts/systems/enemy_brain.gd` | Tank/menzilli/destek/flanker rolleri için AI durum seçimi |
| `scripts/systems/boss_director.gd` | Üç faz, arena paterni, telegraph zamanlayıcısı ve stagger modeli |
| `scripts/systems/relic_engine.gd` | Relic/curse tetikleyici çözümleme |
| `scripts/systems/light_economy.gd` | Meşale yakıtı, görüş yarıçapı ve yakıt harcama |
| `scripts/systems/combat_feedback.gd` | Saldırı input buffer, hit feedback zamanlayıcısı ve mikro sarsıntı |
| `scripts/systems/object_pool.gd` | Yeniden kullanılabilir Node havuzu |
| `scripts/systems/save_service.gd` | Şema sürümlü JSON profil kaydı ve yedek dosyadan kurtarma |
| `scripts/systems/run_ledger.gd` | Koşu içi istatistik ve JSON dönüşümü |
| `tests/headless_suite.gd` | Karakter, rank, 300 seed, AI, boss, relic, ışık, save/load ve dosya yükleme testleri |

## Çalışan sahneye bağlanan parçalar

- Rank XP düşman öldürme ve oda temizleme ödüllerinden beslenir.
- Rank atlamasında ilk evrim dalı, sonraki yükselişlerde sınıfa ait mutasyon kartları üç seçenekli oyun içi ekranda seçilir.
- Rank seviyesi saldırı hasarını etkiler.
- Mood profili saldırı animasyon/soğuma hızına ve sınıf dodge mesafesi/süresine, dodge i-frame'ine bağlanır.
- Saldırı input buffer ve mikro hit feedback ana savaş scriptine bağlandı.

## Sistem diyagramı

```text
Düşman öldürme / Oda temizleme
          |
          v
   Progression XP + Rank XP
          |
          v
  RankSystem + RankCatalog
          |
    Dal / Mutasyon seçimi
          |
          v
  Saldırı hasarı + Combat profile
          ^
          |
 MoodEngine <--- hasar / dodge / oda olayı

Seed ---> DungeonGraph ---> oda türü / biyom / anahtar / risk
Boss hasarı ---> BossDirector ---> faz / arena / stagger
Olay ---> RelicEngine ---> tetikleyici etkisi
Zaman ---> LightEconomy ---> yakıt / görüş
Run data ---> SaveService + RunLedger
```

## Önemli sınırlar / doğrulanmamış entegrasyon

Aşağıdaki sınıflar bağımsız ve headless test edilebilir modüllerdir; henüz canlı savaş/oda akışına tam bağlanmış değildir:

- `DungeonGraph` artık canlı oda akışını yönetiyor: koşu seed’i ile grafik oluşturuluyor; oyuncu girişten başlıyor; oda temizliği sonrası dallı rota seçiyor; hazine odası ritüel anahtarını veriyor ve anahtarlı kısa yol boss hazırlık odasına açılıyor. Oda tipine göre düşman yoğunluğu ve boss odası spawn’ı değişiyor. Oda sahneleri hâlâ tek ana sahnenin kodla çizim sistemi içinde üretiliyor.
- `EnemyBrain` canlı düşman döngüsüne bağlı: bruiser yaklaşır/saldırır; flanker yan açıdan dolaşır; ranged hedefe mesafesini koruyup menzilli telegraph yapar; support yaralı müttefiki iyileştirir; tank ağır saldırı telegraph'ı açar. Her rolün rengi ve saldırı uyarısı savaş alanında çizilir.
- `BossDirector` artık canlı boss hasarına bağlı: HP eşiklerinde üç faza geçiyor, faza göre halka/çapraz hat/çekirdek saldırısı telegraph ediyor, saldırı öncesi alanı çiziyor ve yeterli stagger yükünde telegraph iptal edilerek kısa sersemletme penceresi açılıyor.
- `RelicEngine` artık hazine odasından alınan `echo_step`, `glass_fang`, `golden_heart` kalıntılarını ve ritüel odasından alınan `black_bargain` lanetini dodge/crit/low-HP/room-clear/gold-spend olaylarına bağlıyor. `LightEconomy` koşu yakıtını tutuyor; karanlık kuralındaki odalarda yakıt tüketiyor ve HUD üzerinde ışık yüzdesini gösteriyor. Karanlık odalarda oyuncunun meşale yarıçapına göre zemin karartması artık canlı çiziliyor; yakıt azaldıkça görünür alan daralıyor. Bu, shader yerine döşeme bazlı hafif bir maske yaklaşımıdır.
- `ObjectPool` altyapısı mevcut hit-effect dizisi ve düşman spawn'larında henüz kullanılmıyor.
- `RunLedger` artık her vuruşu, öldürmeyi, alınan hasarı ve temizlenen odayı kaydeder. Zafer/yenilgi anında `SaveService` ile son koşu ve toplam koşu/zafer/öldürme/en iyi kombo/en yüksek rank ustalık verileri yedekli profile yazılır. Fiziksel cihazda kapanma/bozulma testi ayrıca gerekir.
- ULTRA için katalog imzası var; ayrı shader, animasyon, partikül ve ses varlıkları yok.
- Safe-area/notch ölçümü, haptic cihaz testi, FPS profili ve gerçek cihaz ses dengesi bu headless ortamda kanıtlanamaz.
- Android preset debug keystore ile imzalanıyor; mağaza/dağıtım için üretim imza anahtarı yapılandırılmış değil.

## Güvenli dağıtım

Yeni mimari değişiklikler ayrı geliştirme dalında ve PR içinde tutulur. Android APK yayın adımı yalnızca main push/tag olayında çalışır; PR doğrulaması Release yayınlamaz. Workflow Godot import, sahne açılışı, regresyon testi, APK export, APK imza doğrulaması ve log artifact adımlarını içerir.


## Canlı zindan rota akışı ve savaş AI (son entegrasyon)

```text
Giriş
  |
Ana Muharebe
  |
Kavşak ----- Ana Yol --------------------.
  |                                      |
  +-- Hazine -- Ritüel ----------------> Elit Muharebe
  |       \-- (Ritüel Anahtarı) -- Kısa Yol -> Boss Hazırlık
  |
  +-- Tuzak Salonu --------------------> Elit Muharebe
                                         |
                                  Boss Hazırlık
                                         |
                                    Fazlı Boss
```

- Her koşu seed'i saklanır ve grafik aynı seed ile deterministik üretilir.
- Kavşakta ana yol, hazine/ritüel rotası veya tuzak salonu seçilebilir.
- Hazine odasına girildiğinde ritüel anahtarı alınır; bu anahtar boss hazırlık odasına kestirme geçişi açar.
- Her oda temizliğinden sonra önce gelişim ödülü, ardından geçerli komşu rotalar sunulur.
- Headless regresyon testi dört rota türünü 80 seed üzerinde (320 rota denemesi) boss'a kadar yürütür.


## Koşu kaydı ve kalıcı ustalık (son entegrasyon)

- Her koşuda RunLedger başlatılır; seçilen kahraman, seed ve başlangıç zamanı tutulur.
- Vuruşlar kombo/hasar toplamını, düşman ölümleri kill sayısını, oyuncuya gelen hasar kombo sıfırlamasını ve oda temizliği oda sayısını günceller.
- Zafer veya yenilgi ekranına geçerken kayıt tek kez tamamlanır.
- SaveService üzerinden son koşu ve toplam koşu, zafer, öldürme, en iyi kombo ve ulaşılan en yüksek rank profile yazılır; mevcut dosya bir sonraki kayıt öncesinde yedeklenir.
- Oyun sonu ekranında son koşunun oda, düşman ve rank özeti gösterilir.

## Android build verification

The development branch uses `.github/workflows/android-apk-ci.yml` to validate the Godot project and export a debug-signed Android APK. The APK is published as a workflow artifact only after export and signature verification succeed. The production Release workflow remains restricted to `main` and version tags.
