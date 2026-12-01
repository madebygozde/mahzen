# Mahzen

Among Us tarzı, üstten görünüşlü 2D bir Godot 4 oyunu: Karakterin mahzende dolaşır,
her odada görev tamamlar ve tüm görevler bitince son odadaki hazineyi açar.
Kamera karakteri yakın plandan yumuşak biçimde takip eder.

## Gereksinimler

- [Godot 4.3+](https://godotengine.org/download) (GL Compatibility renderer kullanır, düşük donanımda da çalışır)

## Çalıştırma

1. Godot'u aç ve **Import** ile bu klasördeki `project.godot` dosyasını seç.
2. F5 (veya ▶) ile projeyi çalıştır.

## Kontroller

| Tuş | Eylem |
| --- | --- |
| WASD / Ok tuşları | Hareket |
| E | Görev başlat / hazineyi al |

## Oynanış

- 8 oda ve onları bağlayan bir koridor var.
- 7 odada birer görev istasyonu bulunur; yanına yaklaşıp **E**'ye bas, ilerleme dolana kadar alan içinde kal.
- Tüm görevler bitince **Hazine Odası**'ndaki sandık açılır — oraya git ve **E** ile al.

## Haritayı Düzenleme

Harita `scripts/main.gd` içindeki verilerden kod ile üretilir:

- `ROOMS`: Oda listesi (ad, dikdörtgen `Rect2i`, görev adı, görev hücresi, zemin rengi).
- `CORRIDOR`: Koridorun kapladığı alan.
- `DOORS`: Kapı boşluklarını oluşturan hücreler.
- `TILE`: Hücre boyutu (piksel).
- `TREASURE_CELL` / `PLAYER_START_CELL`: Hazine ve başlangıç konumları.

Duvarlar, zeminler ve çarpışmalar bu verilerden otomatik oluşur; yeni oda eklemek
için `ROOMS` listesine yeni bir kayıt eklemen yeterli.

## Varlıklar

`assets/` altındaki SVG'ler (karakter, görev istasyonu, sandık) yer tutucudur;
kendi piksel art'larınla değiştirebilirsin.
