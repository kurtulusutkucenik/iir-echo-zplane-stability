# Ayrık Zamanlı IIR Yankı Sistemi ve Z-Düzlemi Kararlılık Analizi

[![testler](https://github.com/kurtulusutkucenik/iir-echo-zplane-stability/actions/workflows/tests.yml/badge.svg)](https://github.com/kurtulusutkucenik/iir-echo-zplane-stability/actions/workflows/tests.yml)

**Ortam:** GNU Octave 9.4.0'da test edildi; **MATLAB** için ayrı sürüm/toolbox gerekmez (aynı kod)

Bir ses sinyaline geri beslemeli (IIR) yankı uygulayan `y[n] = x[n] + a·y[n-N]`
sisteminin **Z-düzlemi kutup-sıfır analizi**, **kararlı / kararsız** davranışı ve
**3B |H(z)| yüzeyi** bu projede birlikte incelenir.

**Teslim raporu:** [`docs/rapor.md`](docs/rapor.md) — denklemler, ölçümler ve
figürler tek dosyada. **PDF:** [`docs/rapor.pdf`](docs/rapor.pdf) (7 sayfa, A4)
**Octave'a yeni misiniz?** [`docs/octave-hizli-basvuru.md`](docs/octave-hizli-basvuru.md)
— istem karışıklığı (`octave:1>` vs `$`), temel komutlar, mini alıştırma.
**PDF:** [`docs/octave-hizli-basvuru.pdf`](docs/octave-hizli-basvuru.pdf) (5 sayfa, A4)

> **`.md` dosyaları nasıl okunur?** Masaüstünde markdown için kayıtlı bir
> görüntüleyici yoksa `xdg-open` dosyayı LibreOffice Writer'da açabilir (düz metin
> gibi görünür). En rahatı: **PDF'leri çift tıklayarak** açmak
> (`xdg-open docs/rapor.pdf`) ya da GitHub'da ilgili sayfayı tarayıcıda okumak —
> markdown orada biçimli görüntülenir. VS Code varsa
> `code docs/rapor.md` + `Ctrl+Shift+V` de markdown önizlemesi verir.

![2D karşılaştırma](outputs/stability_comparison_2d.png)

![3D |H(z)| yüzeyi](outputs/hz_surface_3d.png)

![Kararlılık haritası](outputs/stability_map.png)

---

## 1. Dosya Yapısı

```
.
├── README.md
├── LICENSE
├── run.sh                                  # Hangi dizinden olursa olsun projeyi çalıştırır
├── arayuz.sh                               # Octave'ın grafik arayüzünü (MATLAB benzeri) proje kökünde açar
├── .github/
│   └── workflows/
│       └── tests.yml                       # GitHub Actions: her push'ta main.m + T1–T8
├── docs/
│   ├── rapor.md                            # Teslim raporu (tek dosya, okunur özet)
│   ├── rapor.pdf                           # Aynı raporun PDF sürümü (7 sayfa, A4)
│   ├── ek-kod.md                           # Ek: tam kaynak kod, çalıştırma ve test çıktıları
│   ├── ek-kod.pdf                          # Aynı ekin PDF sürümü (17 sayfa, A4)
│   ├── octave-hizli-basvuru.md             # Octave'a yeni başlayanlar için kılavuz
│   └── octave-hizli-basvuru.pdf            # Kılavuzun PDF sürümü (5 sayfa, A4)
├── audio/
│   └── clean_input.wav                     # 16 kHz, mono, 2 s giriş sinyali
├── src/
│   ├── main.m                              # Ana betik (ses üretir, doğrular, grafikleri kaydeder)
│   ├── dsp_default_config.m                # Tüm parametreler (tek ayar noktası)
│   ├── dsp_echo_loop.m                     # Fark denklemi – açık for döngüsü
│   ├── plot_2d_analysis.m                  # 3x2 karşılaştırma figürü (kutup-sıfır / zaman / FFT)
│   ├── plot_3d_surface.m                   # Kompleks Z-düzleminde |H(z)| yüzeyi + birim çember
│   └── plot_stability_map.m                # |a| taraması: kararlılık sınırı (a = 1)
├── tools/
│   ├── dsp_generate_demo_audio.m           # clean_input.wav yoksa deterministik demo sinyali üretir
│   ├── kontrol_elle.m                      # Testlerden bağımsız 5 elle teori kontrolü (C1–C5)
│   └── build_pdf.sh                        # docs/*.md -> docs/*.pdf (pandoc + chromium)
├── tests/
│   └── run_tests.m                         # 8 otomatik doğrulama testi (T1–T8)
└── outputs/
    ├── echo_stable_a0.6.wav
    ├── echo_unstable_a1.1_clipped.wav
    ├── echo_unstable_a1.1_normalized.wav
    ├── stability_comparison_2d.png
    ├── hz_surface_3d.png
    └── stability_map.png
```

---

## 2. Matematiksel Çıkarım

### 2.1 Fark denklemi ve transfer fonksiyonu

Sistem, girişe gecikmiş ve `a` katsayısıyla zayıflatılmış (veya kuvvetlendirilmiş)
çıkışını ekler:

$$
y[n] = x[n] + a \cdot y[n - N]
$$

İki tarafın Z-dönüşümü alınır (başlangıç koşulları sıfır):

$$
Y(z) = X(z) + a\,z^{-N} Y(z)
$$

$$
Y(z)\left(1 - a z^{-N}\right) = X(z)
\quad\Longrightarrow\quad
H(z) = \frac{Y(z)}{X(z)} = \frac{1}{1 - a\,z^{-N}}
$$

Payı ve paydayı `z^N` ile çarparak kutup-sıfır biçimi elde edilir:

$$
H(z) = \frac{z^{N}}{z^{N} - a}
$$

### 2.2 Kutuplar, sıfırlar ve kararlılık kriteri

- **Sıfırlar:** `z^{N} = 0` → orijinde **N katlı sıfır** (`z = 0`).
- **Kutuplar:** `z^{N} - a = 0` →

$$
z_k = |a|^{1/N}\,e^{\,j\frac{2\pi k}{N}},
\qquad k = 0, 1, \dots, N-1
$$

Bütün kutuplar aynı yarıçap üzerindedir:

$$
|z_k| = |a|^{1/N}
$$

Ayrık zamanlı bir sistem **BIBO kararlıdır** ancak ve ancak **tüm kutupları
birim çemberin kesinlikle içinde** ise (`|z_k| < 1`):

$$
|a|^{1/N} < 1 \iff |a| < 1
$$

| Durum | Katsayı | Kutup yarıçapı (`N = 12`) | Davranış |
|---|---|---|---|
| Kararlı | `a = 0.6` | `0.6^{1/12} = 0.9583` | Yankılar her turda `0.6` ile söner |
| Kararsız | `a = 1.1` | `1.1^{1/12} = 1.0080` | Kutuplar birim çemberin **dışında**, yankılar üstel büyür |

İmpuls yanıtı sonsuz uzunluktadır (IIR):

$$
h[n] = \sum_{k=0}^{\infty} a^{k}\,\delta[n - kN]
$$

`|a| > 1` için `h[n]` sınırlanmaz → sistem kararsızdır. Bu projede `a = 1.1`,
`N = 4000` örnek (250 ms) ile 2 s'lik pencerede ~7 yankı tamamlanır; beklenen
tepe büyümesi `a^{7} = 1.949` mertebesindedir.

### 2.3 Tarak (comb) filtre etkisi

Birim çember üzerinde `z = e^{jω}`, `ω = 2πf/fs`:

$$
\left|H(e^{j\omega})\right| = \frac{1}{\left|1 - a\,e^{-j\omega N}\right|}
$$

`a > 0` için:

- **Tepe noktaları** (`e^{-jωN} = 1`): `f = k·fs/N = k·4 Hz` → `|H| = 1/(1-a)`
- **Çukurlar** (`e^{-jωN} = -1`): `f = (2k+1)·fs/(2N) = 2 + 4k Hz` → `|H| = 1/(1+a)`

Yani 250 ms'lik yankı, frekans ekseninde **4 Hz aralıklı bir tarak** oluşturur
(`a = 0.6` için tepe/çukur oranı `1.6/0.4 = 4`). Bu yapı, `outputs/stability_comparison_2d.png`
içindeki alt sıradaki yakınlaştırma (inset) penceresinde net biçimde görülür.

---

## 3. Kurulum ve Çalıştırma

### GNU Octave

```bash
# signal paketi (yalnızca bir kez)
octave --eval "pkg install -forge signal"

# projeyi çalıştır (çalışma dizininden bağımsız)
octave --persist src/main.m

# ya da kolaylaştırıcı betikle (hangi dizinden çağırırsanız çağırın)
bash run.sh
```

> `run.sh` betiği bitirdikten sonra Octave oturumu **açık kalır** (`--persist`);
> kabuk komutlarına dönmek için `exit` yazın.
> Octave'ı ilk kez kullanıyorsanız: [`docs/octave-hizli-basvuru.md`](docs/octave-hizli-basvuru.md).

### Grafik arayüz (MATLAB benzeri pencere)

Terminal hiç istemiyorsanız Octave'ın **kendi grafik arayüzü** var (Command
Window + Workspace + File Browser + Editor + Command History):

```bash
bash arayuz.sh            # proje kökünde arayüz açılır
# veya herhangi bir klasörde:
octave --gui
```

Arayüz açıldığında **Command Window**'a şunu yazın:

```matlab
run('src/main.m')
```

Figürler ayrı pencerelerde açılır (yakınlaştırma / veri ipucu / Save as).
Masaüstüne çift tıklanabilir kısayol koymak için bir kez: `bash arayuz.sh --kisayol`.

### MATLAB

```matlab
% proje kökünde:
run('src/main.m')
```

> `src/main.m` en başında `if exist('OCTAVE_VERSION','builtin'); pkg load signal; end`
> bloğu bulunur; aynı dosya MATLAB'de bu blok atlanarak çalışır.
> Grafikler `print(fig, 'dosya.png', '-dpng', '-r300')` ile kaydedilir (iki ortamda da aynı).

**Windows'ta hiçbir kurulum gerekmez:** MATLAB'de proje klasörünü *Current Folder*
yapın, `src/main.m` dosyasını açıp **Run (F5)** deyin. `main.m` kendi yolunu
`mfilename('fullpath')` ile bulup `src/` ve `tools/` klasörlerini kendisi `addpath`
eder, yani elle path eklemek gerekmez. **Zorunlu toolbox yoktur**
(`filter`, `roots`, `audioread`, `audiowrite` MATLAB çekirdeğindedir);
Signal Processing Toolbox kurulu değilse `tools/kontrol_elle.m` içindeki `freqz`
çağrısı otomatik olarak tanımdan hesaplamaya düşer.

```matlab
% testler (main.m bir kez çalıştıktan sonra)
run('tests/run_tests.m')

% elle teori kontrolü (isteğe bağlı)
run('tools/kontrol_elle.m')
```

> `run.sh` ve `arayuz.sh` yalnızca Linux/bash içindir; Windows + MATLAB'de
> bunlara gerek yoktur. Tüm `.m` dosyaları saf ASCII ve LF satır sonludur,
> yani Windows'ta kodlama/satır sonu sorunu çıkmaz.

**MATLAB uyumluluğu nasıl doğrulandı?** (gerçek MATLAB lisansı olmadan)

1. Tüm `.m` dosyaları bağımsız bir MATLAB ayrıştırıcısı olan **MISS_HIT** ile
   *MATLAB 2017b / 2020b / 2021a / 2022a* dilbilgisi modunda denetlendi:
   `9 file(s) analysed, everything seems fine` (hata/uyarı yok).
2. Octave'da `OCTAVE_VERSION` blokları devre dışı bırakılıp `viridis` ve `freqz`
   "kurulu değil" gibi davrandırılarak **MATLAB'in toolbox'sız hâli taklit
   edildi**: `main.m` altı çıktıyı da üretti (renk haritası `jet`'e düştü,
   C4 kontrolü `freqz` yerine tanımdan hesapladı), T1–T8 **8/8** ve C1–C5
   **5/5** geçti.
3. MATLAB'de yalnızca **figürlerin piksel görünümü** (yazı tipi/çizim motoru)
   küçük farklar gösterebilir; eksenler, başlıklar, renk çubuğu ve tüm sayısal
   sonuçlar aynıdır.

### Parametreleri değiştirme

Tüm ayarlar tek dosyada toplanmıştır: **`src/dsp_default_config.m`**. Örneğin yankı
gecikmesini 125 ms yapmak için sadece şu satır değiştirilir:

```matlab
cfg.delay_sec = 0.125;   % N = round(0.125 * 16000) = 2000 ornek
```

`cfg.a_stable` / `cfg.a_unstable` değiştiğinde WAV dosya adları da otomatik
güncellenir (`echo_stable_a0.5.wav` gibi); grafik başlıkları ve konsol özeti aynı
değerleri kullanır. `cfg.peak_limit` (varsayılan `0.99`) WAV'a yazmadan önce
uygulanan güvenli tepe sınırıdır. Giriş dosyasının örnekleme frekansı
`cfg.fs_expected`'tan farklıysa `main.m` uyarı basar ama çalışmaya devam eder.

| Alan | Varsayılan | Anlamı |
|---|---|---|
| `cfg.delay_sec` | `0.25` | Yankı gecikmesi [s] (`N = round(delay_sec*fs)`) |
| `cfg.a_stable` | `0.6` | Kararlı örnek kazanç (`|a| < 1`) |
| `cfg.a_unstable` | `1.1` | Kararsız örnek kazanç (`|a| ≥ 1`) |
| `cfg.peak_limit` | `0.99` | WAV tepe sınırı |
| `cfg.fs_expected` | `16000` | Beklenen örnekleme frekansı [Hz] |

### Testler

`tests/run_tests.m` sekiz otomatik kontrol yapar (T1–T8): açık döngü çıkışının
`filter()` ile eşitliği, `N = 1` özel durumu, kutup yarıçapının `|a|^(1/N)` olması,
kararlılık sınırı, hatalı girişlerin yakalanması, üretilen WAV/PNG dosyalarının
geçerliliği ve parametre dosyasının tutarlılığı.

```bash
# proje kökünde
octave --eval "addpath('tests'); run_tests"

# herhangi bir dizinden
octave --eval "run('/tam/yol/tests/run_tests.m')"
```

Beklenen çıktı:

```
=== IIR Yanki Sistemi - Testler ===
[GECTI] T1  dsp_echo_loop == filter            max fark = 0.000e+00
[GECTI] T2  N = 1 (tek ornek gecikme)          max fark = 0.000e+00
[GECTI] T3  kutup yaricapi = |a|^(1/N)         max hata = 2.665e-15
[GECTI] T4  a<1 kararli / a>1 kararsiz         max|p|: 0.9583 / 1.0080
[GECTI] T5  hatali girisler hata veriyor       4/4 durum yakalandi
[GECTI] T6  3 WAV ciktisi (16 kHz, 2 s)        tamam
[GECTI] T7  3 PNG figuru (> 30 KB)             tamam
[GECTI] T8  dsp_default_config tutarli         N = 4000, a = 0.6 / 1.1
----------------------------------
Gecen: 8  |  Kalan: 0
SONUC: TUM TESTLER GECTI
```

> T6 ve T7, `outputs/` klasöründeki dosyaları denetler; testlerden önce `main.m`
> en az bir kez çalıştırılmış olmalıdır.
> T3'teki hata değeri kayan nokta ayrıntısıdır; Octave/MATLAB sürümüne göre
> değişir (ör. GitHub CI'de `1.776e-15`), `1e-12`'nin altında olması yeterlidir.

**Otomatik doğrulama (CI):** `.github/workflows/tests.yml`, her `push` ve
`pull_request` olayında Ubuntu + Octave ortamında `src/main.m`'i çalıştırır,
ardından T1–T8 testlerini koşar. Testlerden biri kalırsa iş kırmızı olur; test
özeti **Actions → testler → Summary** sekmesine yazılır, üretilen WAV/PNG
dosyaları ise artifact olarak saklanır (14 gün).

### Elle kontrol (testlerden bağımsız)

`tests/run_tests.m` projenin kendi iç tutarlılığını denetler. Teoriyi bir de
**başka fonksiyonlarla** (`filter`, `roots`, `freqz`) doğrulamak için:

```bash
# proje kökünde
octave --no-gui --quiet --eval "addpath('tools'); kontrol_elle"
```

Beklenen çıktı:

```
=== Elle Kontrol (test dosyasindan bagimsiz) ===
[GECTI] C1  dongu == filter()            max fark = 0.000e+00
[GECTI] C2  max|p| == |a|^(1/N)          max|p| = 0.999350, |a|^(1/N) = 0.999350
[GECTI] C3  h[mN] == a^m                 h[mN] = [1 0.85 0.7225 0.6141 0.522]
[GECTI] C4  |H(0)|, |H(fs/2N)| teori     6.667 / 0.541  (teori 6.667 / 0.541)
[GECTI] C5  a=1 -> y[100] = 10           y[100] = 10.0
----------------------------------
Gecen: 5  |  Kalan: 0
SONUC: 5/5 ELLE KONTROL GECTI
```

| Kontrol | Ne kanıtlar |
|---|---|
| C1 | `y[n] = x[n] + a·y[n-N]` fark denklemi, `filter(1, [1 0…0 -a], x)` ile birebir aynı sonucu verir |
| C2 | kutupların yarıçapı tam olarak `\|a\|^{1/N}`; kararlılık sınırı `\|a\| = 1` |
| C3 | dürtü yanıtı yalnızca `N`'nin katlarında (`mN`) sıfırdan farklı, genliği `a^m` |
| C4 | tarak filtresi: DC'de `1/(1-a)` kazanç, `f_s/(2N)`'de `1/(1+a)` çukur |
| C5 | `a = 1` marjinal durum: basamak girişte `y[n] = ⌊n/N⌋ + 1`, yani sınırlı değil, doğrusal büyür |

### Belgeleri PDF'e çevirme

`docs/*.md` dosyalarının okunur PDF sürümleri depoda hazır
(`docs/rapor.pdf` — 7 sayfa, `docs/ek-kod.pdf` — 17 sayfa,
`docs/octave-hizli-basvuru.pdf` — 5 sayfa, A4).
Markdown'ı güncelledikten sonra yeniden üretmek için:

```bash
bash tools/build_pdf.sh        # pandoc + chromium (headless), denklemler MathML
```

Betik ayrıca **`docs/teslim-tek-dosya.pdf`** üretir: rapor (7 sayfa) + ek
(tam kaynak kod, 17 sayfa) tek PDF'te birleşir. Teslim sistemi yalnızca
`.pdf` kabul ediyorsa (`zip`, `m` vb. reddediliyorsa) bu dosya gönderilir —
rapor ve kod tek dosyada, 24 sayfa.

> Figürler PDF'e **gömülü** gelir (`--embed-resources`), yani `docs/*.pdf` tek
> başına taşınabilir; `outputs/*.png` yanında olmasa da resimler görünür.

> `.md` dosyalarını doğrudan açan bir görüntüleyici kayıtlı değilse `xdg-open`
> bunları LibreOffice Writer'da düz metin olarak açar. PDF'ler çift tıklamayla
> açılır; VS Code kullanıyorsanız `Ctrl+Shift+V` markdown önizlemesi verir.

### Giriş sinyali hakkında

`audio/clean_input.wav` mevcut değilse `main.m`, `tools/dsp_generate_demo_audio.m`
ile deterministik bir test sinyali üretir: 150 → 3000 Hz **Gauss zarflı lineer
chirp darbesi** (0.15 s'de başlar, 0.30 s sürer). Bu sinyal bilinçli seçilmiştir:

- zaman domeninde 250 ms arayla beliren **yankı kopyaları tek tek seçilebilir**,
- spektrumu düz olduğu için **tarak dişleri** frekans domeninde bozulmadan görünür.

Kendi ses dosyanızı kullanmak için aynı adla `audio/clean_input.wav` koymanız
yeterlidir (16 kHz / mono önerilir; stereo okunursa otomatik mono'ya indirilir).

---

## 4. Doğrulama: `dsp_echo_loop()` vs. `filter()`

Açık `for` döngüsü ile yazılan fark denklemi, yerleşik
`filter(1, [1, zeros(1, N-1), -a], x)` çağrısıyla karşılaştırılır:

| `a` | `max(abs(y_loop - y_filter))` |
|---|---|
| 0.6 | `0.000e+00` |
| 1.1 | `0.000e+00` |

İki yöntem **birebir aynı** sonucu verir.

### Örnek konsol çıktısı

```
Giris dosyasi : .../audio/clean_input.wav
fs = 16000 Hz, sure = 2.000 s, ornek sayisi = 32000, tepe = 0.850

Gecikme = 0.250 s -> N = 4000 ornek
a_stable = 0.6,  a_unstable = 1.1

--- Dogrulama: dsp_echo_loop() vs. filter() ---
a = 0.6 : max|y_loop - y_filter| = 0.000e+00
a = 1.1 : max|y_loop - y_filter| = 0.000e+00
Sonuclar birbirini tutuyor mu? EVET (fark yuvarlama hatasi mertebesinde)

--- Cikis istatistikleri ---
a = 0.6 : tepe = 0.850  (olcekleme: 1.000), RMS = 0.157
a = 1.1 : tepe = 1.506, beklenen buyume ~ a^n = 1.949 (n = 7 yanki)
a = 1.1 : kirpilan ornek orani = 5.27 %
```

---

## 5. Üretilen Çıktılar

| Dosya | Açıklama |
|---|---|
| `outputs/echo_stable_a0.6.wav` | Kararlı sistem çıkışı; tepe 1.0'ı aşarsa güvenli ölçeklenir |
| `outputs/echo_unstable_a1.1_clipped.wav` | Kararsız çıkışın `max(min(y,1),-1)` ile kırpılmış ham hâli |
| `outputs/echo_unstable_a1.1_normalized.wav` | `y / max(abs(y))`; büyümeyi duyulabilir kılan sürüm |
| `outputs/stability_comparison_2d.png` | 3×2 figür: kutup-sıfır, zaman domeni, FFT + tarak detayı |
| `outputs/hz_surface_3d.png` | Kompleks Z-düzleminde `|H(z)|` yüzeyi ve birim çember kesişimi |
| `outputs/stability_map.png` | `|a|` taraması: kutup yarıçapı sapması (ppm), `a^n` büyümesi, kutup halkaları |

### Görsel notlar

- **Kutup-sıfır diyagramı:** Gerçek gecikmede (`N = 4000`) kutuplar birim çember
  üzerinde üst üste binip düz bir halka oluşturur. Bu yüzden kutupların **tek tek
  ayrık** görülebilmesi için **temsili `N_vis = 12`** kullanılmış ve başlıkta
  `(N = 12, r = 0.9583)` biçiminde belirtilmiştir (yarıçap `r = |a|^{1/N}`).
- **3B yüzey:** `N_vis = 10`, ızgara `[-1.35, 1.35]²`, `Z = X + jY`.
  Kutuplardaki sonsuz zirveler `H_mag > 8 → 8` ile sınırlandırılmış; birim çember
  üzerindeki `|H(e^{jω})|` eğrisi kalın turuncu çizgi olarak yüzeyin üzerine
  oturtulmuştur. `a = 1.1` durumunda rezonans tepeleri birim çemberin **dışındaki**
  kutup halkasına denk gelir; bu, kararsızlığın görsel kanıtıdır.
- **FFT satırı:** 0–4000 Hz arası tek taraflı genlik spektrumu çizilir. 250 ms'lik
  gecikmede tarak aralığı 4 Hz olduğundan (frekans çözünürlüğü `fs/L = 0.5 Hz`)
  dişler tüm bantta seçilemez; bu nedenle girişin en güçlü bileşeni etrafında
  ±50 Hz'lik, **yerel maksimuma göre normalize edilmiş** bir yakınlaştırma
  penceresi (inset) eklenmiştir.
> Kutupların birim çembere uzaklığı `|a|^{1/N}` ile belirlenir; `N = 4000` için bu fark
> 1'e çok yakın olduğundan (ppm mertebesinde) ayrı bir çizimde gösterilir.
- **Kararlılık haritası:** `|a|` 0.05–1.30 arasında 250 noktada taranır. Sol panel
  `|a|^{1/N} - 1` sapmasını ppm cinsinden çizer ve eğri **`a = 1`'de sıfırı geçer**
  (kutuplar birim çembere girer/çıkar). Orta panel `a^n` büyümesini (sönümlü / marjinal /
  büyüyen) log ölçekte verir. Sağ panel temsili `N = 12` için kutup halkalarını ve
  %1'lik farkı gösteren yakınlaştırma penceresini içerir.

---

## 6. Lisans

MIT — ayrıntılar için [LICENSE](LICENSE).
