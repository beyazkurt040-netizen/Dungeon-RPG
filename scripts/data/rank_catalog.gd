extends RefCounted
class_name RankCatalog

const RANKS: Array[String] = ["E", "D", "C", "B", "A", "S", "SS", "ULTRA", "APEX"]

# Character identities are deliberately asymmetric: each class owns its own
# resource, combat profile, evolution branches, mutation pool and Ultra signature.
const CHARACTERS := {
	0: {
		"id": "kara", "name": "Kara", "archetype": "Gölge/Kan Kesicisi",
		"resource": "Kan İzi", "resource_max": 100,
		"core": "Yakın dövüşte tempo biriktirir; arkadan vuruşlar infaz izini büyütür.",
		"trial": {"id":"blood_execution", "stat":"back_hits", "required":5},
		"attack": {"style": "arc_slash", "range": 82.0, "scale": 1.0, "backstab": 1.65},
		"dodge": {"distance": 150.0, "duration": 0.24, "cancel_window": 0.16},
		"combo": ["iz_birak", "golge_kesisi", "infaz_penceresi"],
		"mood": {"OFKELI": "kan bedeliyle tempo kazanır", "HUZUNLU": "gölge izi daha uzun kalır", "MUTLU": "infaz sonrası kan yeniler", "KARARLI": "zincir bozulma süresi azalır"},
		"branches": [
			{"id":"blood_oath","name":"Kan Yemini","tradeoff":"Can harcayarak yüksek infaz hasarı; iyileşme azalır."},
			{"id":"deep_shadow","name":"Derin Gölge","tradeoff":"Arka saldırı ve gölge izi artar; önden hasar düşer."},
			{"id":"executioner","name":"Sessiz İnfazcı","tradeoff":"Düşük canlı hedeflere güçlü; kombo kaçırınca tempo kaybı."}
		],
		"mutations": [
			{"id":"red_trail","name":"Kızıl İz","effect":"Dodge sonrası kısa gölge izi hasar verir.","mood":"OFKELI","rare":false},
			{"id":"vein_return","name":"Damarın Dönüşü","effect":"İnfaz vuruşu az miktarda can yeniler; azami can düşer.","mood":"HUZUNLU","rare":true},
			{"id":"blind_angle","name":"Kör Açı","effect":"Arkadan vuruş çarpanı artar; önden saldırı zayıflar.","mood":"KARARLI","rare":false},
			{"id":"last_breath","name":"Son Nefes","effect":"Düşük canla kombo hızı artar; alınan hasar yükselir.","mood":"OFKELI","rare":true}
		],
		"ultra": {"palette":"kızıl-siyah titreşim", "particle":"gölge yarıkları", "sound":"ters yankılı kesiş", "behavior":"arka saldırı gölge yankısı üretir"}
	},
	1: {
		"id": "sera", "name": "Sera", "archetype": "Menzilli Ritim Nişancısı",
		"resource": "Odak", "resource_max": 100,
		"core": "Zamanlamalı atışlar ritim zinciri kurar; isabetli seri atış alanı kontrol eder.",
		"trial": {"id":"perfect_rhythm", "stat":"critical_chain", "required":3},
		"attack": {"style": "precision_projectile", "range": 280.0, "scale": 0.82, "critical_chain": 3},
		"dodge": {"distance": 125.0, "duration": 0.19, "cancel_window": 0.22},
		"combo": ["isaretle", "ritimli_atis", "delici_sonuc"],
		"mood": {"OFKELI": "atış aralığı kısalır, yayılım büyür", "HUZUNLU": "odak daha yavaş tüketilir", "MUTLU": "isabet serisi odak üretir", "KARARLI": "kritik zamanlama penceresi genişler"},
		"branches": [
			{"id":"deadeye","name":"Keskin Nişan","tradeoff":"Kritik ve menzil artar; hareket hâlinde isabet düşer."},
			{"id":"storm_pattern","name":"Fırtına Geometrisi","tradeoff":"Çoklu mermi ve alan kontrolü; tek hedef hasarı azalır."},
			{"id":"tempo_archer","name":"Ritim Ustası","tradeoff":"Seri atış ödülü büyür; ritim bozulunca yeniden kurulum gerekir."}
		],
		"mutations": [
			{"id":"piercing_line","name":"Delici Hat","effect":"Her üçüncü atış hedefleri deler.","mood":"KARARLI","rare":false},
			{"id":"echo_bolt","name":"Yankı Oku","effect":"Tam zamanlı atış ikinci zayıf mermi çıkarır.","mood":"MUTLU","rare":true},
			{"id":"frost_fan","name":"Ayaz Yelpazesi","effect":"Yelpaze atışı düşmanları yavaşlatır; menzil azalır.","mood":"HUZUNLU","rare":false},
			{"id":"still_focus","name":"Sarsılmaz Odak","effect":"Hareketsizken kritik zincir daha hızlı dolar.","mood":"KARARLI","rare":true}
		],
		"ultra": {"palette":"soğuk gümüş-mavi", "particle":"kristal nişan çizgileri", "sound":"üç katmanlı yay tınısı", "behavior":"tam zamanlı atış kısa alan mühürler"}
	},
	2: {
		"id": "orin", "name": "Orin", "archetype": "Zırhlı Sarsıntı Muhafızı",
		"resource": "Darbe Yükü", "resource_max": 120,
		"core": "Emilen darbeler yük biriktirir; zamanında karşılık alan kontrolü kurar.",
		"trial": {"id":"hold_the_line", "stat":"blocked_damage", "required":100},
		"attack": {"style": "guard_counter", "range": 96.0, "scale": 1.0, "absorb": 0.35},
		"dodge": {"distance": 92.0, "duration": 0.28, "cancel_window": 0.10},
		"combo": ["siper_al", "darbe_em", "sarsinti_karsiligi"],
		"mood": {"OFKELI": "karşı saldırı şoku artar", "HUZUNLU": "darbe emilimi artar", "MUTLU": "siper müttefik alanını güçlendirir", "KARARLI": "ağır saldırı toparlanması kısalır"},
		"branches": [
			{"id":"iron_bastion","name":"Demir Burç","tradeoff":"Emilim ve direnç artar; hareket hızı düşer."},
			{"id":"shock_reactor","name":"Şok Reaktörü","tradeoff":"Karşı saldırı alanı büyür; yük boşaltılana kadar savunma azalır."},
			{"id":"siege_anchor","name":"Kuşatma Çapası","tradeoff":"Alan daraltma ve sersemletme artar; kaçınma mesafesi kısalır."}
		],
		"mutations": [
			{"id":"stone_skin","name":"Taş Deri","effect":"Siper sırasında alınan ilk darbe yük üretir.","mood":"HUZUNLU","rare":false},
			{"id":"returning_thunder","name":"Dönen Gök Gürültüsü","effect":"Tam dolu yük karşı saldırı dalgası çıkarır.","mood":"OFKELI","rare":true},
			{"id":"anchor_field","name":"Çapa Alanı","effect":"Yakındaki düşmanları yavaşlatır; hareket hızını azaltır.","mood":"KARARLI","rare":false},
			{"id":"shared_cover","name":"Paylaşılan Siper","effect":"Siper patlaması alan içindeki müttefikleri korur.","mood":"MUTLU","rare":true}
		],
		"ultra": {"palette":"eski altın-taş", "particle":"rune çatlakları", "sound":"derin metalik darbe", "behavior":"yük boşaltımı kısa süreli güvenli siper alanı açar"}
	},
	3: {
		"id": "bor", "name": "Bor", "archetype": "Momentum Yıkıcısı",
		"resource": "Öfke İvmesi", "resource_max": 100,
		"core": "Kesintisiz saldırı ivme üretir; ağır darbeler zırhı ve çevresel engelleri parçalar.",
		"trial": {"id":"unstoppable_chain", "stat":"best_combo", "required":8},
		"attack": {"style": "heavy_cleave", "range": 104.0, "scale": 1.35, "armor_break": 0.25},
		"dodge": {"distance": 118.0, "duration": 0.22, "cancel_window": 0.12},
		"combo": ["agir_adim", "ivmeli_yarma", "yer_yikan_darbe"],
		"mood": {"OFKELI": "ivme kaybı azalır", "HUZUNLU": "kontrol direnci artar", "MUTLU": "öldürme ivme zincirini uzatır", "KARARLI": "ağır saldırı hedeflemesi hassaslaşır"},
		"branches": [
			{"id":"rampage","name":"Durdurulamaz","tradeoff":"Kombo ivmesi ve hasar artar; kaçırılan saldırı daha çok tempo kaybettirir."},
			{"id":"breaker","name":"Zırh Kıran","tradeoff":"Zırh parçalama yükselir; hafif hedeflere hasar azalır."},
			{"id":"quakeborn","name":"Yer Sarsan","tradeoff":"Çevresel yıkım ve alan hasarı artar; saldırı hazırlığı uzar."}
		],
		"mutations": [
			{"id":"momentum_core","name":"İvme Çekirdeği","effect":"Ardışık isabetler sonraki ağır darbeyi güçlendirir.","mood":"OFKELI","rare":false},
			{"id":"shatter_plate","name":"Parçalanan Zırh","effect":"Ağır vuruş hedefin savunmasını geçici düşürür.","mood":"KARARLI","rare":true},
			{"id":"quake_step","name":"Sarsıntı Adımı","effect":"Dodge bitişinde küçük yer sarsıntısı üretir.","mood":"MUTLU","rare":false},
			{"id":"unyielding","name":"Eğilmeyen","effect":"Sersemletmeye direnç verir; saldırı hızı düşer.","mood":"HUZUNLU","rare":true}
		],
		"ultra": {"palette":"kor turuncusu-kömür", "particle":"zemin çatlakları", "sound":"katmanlı bas darbesi", "behavior":"tam ivmeli ağır saldırı şok halkası üretir"}
	},
	4: {
		"id": "lyra", "name": "Lyra", "archetype": "Akış Mistiği / Hibrit Büyücü",
		"resource": "Ruh Akışı", "resource_max": 110,
		"core": "Büyü ve temel saldırı kaynakları birbirine dönüşür; bölgeler sinerji alanı oluşturur.",
		"trial": {"id":"resonance_weave", "stat":"reactions", "required":4},
		"attack": {"style": "arcane_chain", "range": 235.0, "scale": 0.9, "reaction_chains": 2},
		"dodge": {"distance": 142.0, "duration": 0.20, "cancel_window": 0.20},
		"combo": ["ruh_isareti", "element_akisi", "zincirleme_reaksiyon"],
		"mood": {"OFKELI": "aşırı yükleme gücü artar, geri tepme riski büyür", "HUZUNLU": "kaynak dönüşümü daha verimli olur", "MUTLU": "destek alanı genişler", "KARARLI": "reaksiyon zinciri kararlı kalır"},
		"branches": [
			{"id":"conduit","name":"Yaşayan İletken","tradeoff":"Kaynak dönüşümü ve zincirleme reaksiyon artar; doğrudan hasar düşer."},
			{"id":"sanctum","name":"Ruh Mabedi","tradeoff":"Buff/debuff alanları güçlenir; kurulum süresi uzar."},
			{"id":"overload","name":"Aşırı Yükleme","tradeoff":"Çok yüksek patlama hasarı; kaynak taşması kısa süreli zayıflık verir."}
		],
		"mutations": [
			{"id":"soul_return","name":"Ruh İadesi","effect":"Zincir reaksiyonu kaynak geri kazandırır.","mood":"HUZUNLU","rare":false},
			{"id":"confluence","name":"Kavşak","effect":"İki alan etkisi birleşince ek reaksiyon doğar.","mood":"MUTLU","rare":true},
			{"id":"overload_valve","name":"Taşma Valfi","effect":"Aşırı yükleme patlaması büyür; sonrasında kısa yavaşlama olur.","mood":"OFKELI","rare":false},
			{"id":"stable_rune","name":"Durağan Rün","effect":"Ruh alanı içindeki müttefikler daha az hasar alır.","mood":"KARARLI","rare":true}
		],
		"ultra": {"palette":"menekşe-buz mavisi", "particle":"dönen rün halkaları", "sound":"katmanlı kristal rezonansı", "behavior":"alanlar birbirine bağlanıp zincirleme reaksiyon oluşturur"}
	}
}
