# Rapor — Ayrık Zamanlı IIR Yankı Sistemi ve Z-Düzlemi Kararlılık Analizi

> Bu dosya projenin **tek başına okunabilir teslim raporudur**. Kurulum, parametre
> ve test ayrıntıları `README.md` içindedir. Rapordaki bütün sayılar depodaki
> kodun ürettiği gerçek çıktılardan alınmıştır (Octave 9.4.0, `signal` 1.4.6).
> Kaynak kod, commit geçmişi ve CI sonuçları:
> <https://github.com/kurtulusutkucenik/iir-echo-zplane-stability>

---

## 1. Amaç ve kapsam

Geri beslemeli bir yankı (echo) sistemi kurulur, bu sistemin **Z-düzlemindeki
kutup-sıfır yapısı** çıkarılır ve **kararlılık koşulu** hem analitik hem sayısal
olarak gösterilir. Amaçlanan kazanımlar:

1. Fark denkleminin transfer fonksiyonuna dönüştürülmesi,
2. kutupların konumundan kararlılık kararının verilmesi,
3. teori ile simülasyonun sayısal olarak karşılaştırılması,
4. kararlı/kararsız davranışın ses ve grafik çıktısıyla görselleştirilmesi.

---

## 2. Sistem modeli

### 2.1 Fark denklemi

$$y[n] = x[n] + a \cdot y[n-N]$$

$x[n]$: giriş, $y[n]$: çıkış, $a$: geri besleme kazancı, $N$: yankının örnek
cinsinden gecikmesi. Denklem, çıkışın kendi gecikmiş hâliyle toplandığı bir
**IIR (sonsuz dürtü yanıtlı)** sistemdir.

### 2.2 Transfer fonksiyonu ve dürtü yanıtı

Z-dönüşümü alınıp $Y(z)$ yalnız bırakılırsa

$$H(z) = \frac{Y(z)}{X(z)} = \frac{1}{1 - a\,z^{-N}}$$

ve seri açılımı

$$H(z) = \sum_{m=0}^{\infty} a^{m} z^{-mN}
\quad\Longrightarrow\quad
h[n] = a^{m}\,\delta[n-mN],\;\; m = 0,1,2,\dots$$

Dürtü yanıtı, aralarında $N$ örnek (bu projede 250 ms) bulunan ve her adımda
$a$ oranında zayıflayan/büyüyen bir **delta dizisidir**. Bu yüzden sistem hem
zaman domeninde "yankı üreteci", hem frekans domeninde **tarak (comb) filtre**
olarak davranır.

### 2.3 Kutuplar

$1 - a z^{-N} = 0$ denkleminin kökleri ($z = a^{1/N} e^{\,j2\pi k/N}$ biçiminde)

$$z_k = |a|^{1/N}\, e^{\,j(\angle a + 2\pi k)/N},
\qquad k = 0,1,\dots,N-1$$

elde edilir. Yani $N$ adet kutup, yarıçapı $r = \lvert a \rvert^{1/N}$ olan bir daire
üzerine eşit açı aralıklarıyla dizilir; $z = 0$'da $N-1$ katlı bir sıfır vardır.

### 2.4 Kararlılık koşulu

Nedensel bir sistemin **BIBO kararlı** olması için bütün kutupların birim
çemberin kesinlikle içinde olması gerekir:

$$r = |a|^{1/N} < 1 \iff |a| < 1$$

| Durum | Kutup yarıçapı | Davranış |
|---|---|---|
| $\vert a \vert < 1$ | $r < 1$ | Her yankı $\vert a \vert$ kat zayıflar → çıkış sönümlenir, **kararlı** |
| $\vert a \vert = 1$ | $r = 1$ | Yankılar aynı genlikte sürer; basamak girişte çıkış birikir, **marjinal / BIBO değil** |
| $\vert a \vert > 1$ | $r > 1$ | Yankılar her turda büyür → **kararsız**, çıkış taşar |

**Ölçek sezgisi:** gerçek gecikmede $N = 4000$ olduğundan kutup yarıçapı bire
çok yakındır ve aradaki fark ppm mertebesindedir:

| $a$ | $r = \vert a \vert^{1/N}$, $N = 4000$ | Birim çembere sapma | $N = 12$ (temsili, görsel) |
|---|---|---|---|
| $0.6$ | $0.999872$ | $-127.7$ ppm | $0.9583$ |
| $1.1$ | $1.000024$ | $+23.8$ ppm  | $1.0080$ |

Bu yüzden kutup-sıfır diyagramında kutuplar üst üste binip tek bir halka gibi
görünür; kutupların **tek tek ayrık** görülebilmesi için figürlerde temsili
$N_{\mathrm{vis}} = 12$ kullanılmış ve başlıkta belirtilmiştir. $a = 1$ sınırının kendisi
`outputs/stability_map.png` içinde ppm ekseninde kesin olarak görülür.

---

## 3. Frekans cevabı ve tarak etkisi

Birim çember üzerinde $z = e^{\,j\omega}$ yazılırsa

$$H(e^{j\omega}) = \frac{1}{1 - a e^{-j\omega N}},
\qquad
|H(e^{j\omega})| = \frac{1}{\sqrt{1 - 2a\cos(\omega N) + a^{2}}}$$

- $\omega N = 2\pi m$ (yani $f = m f_s/N$) noktalarında **tepe**, arada **çukur** oluşur.
- Diş aralığı $\Delta f = f_s/N = 16000/4000 = 4$ Hz'dir.
- $0 < a < 1$ için tepe/çukur oranı $(1+a)/(1-a)$; $a = 0.6$ için $1.6/0.4 = 4$.
- $a > 1$ durumunda tepe yönü tersine döner: $\lvert H(0) \rvert = 1/\lvert 1-a \rvert = 10$ ($a = 1.1$).

Giriş sinyali 2 s (32000 örnek) olduğu için spektral çözünürlük $f_s/L = 0.5$ Hz,
tarak aralığı ise 4 Hz'dir; dişler tüm bantta seçilemediğinden `outputs/stability_comparison_2d.png`
içinde girişin en güçlü bileşeni etrafında $\pm 50$ Hz'lik normalize bir yakınlaştırma
penceresi verilmiştir.

---

## 4. Sayısal doğrulama

Açık `for` döngüsüyle yazılan `dsp_echo_loop()` ile MATLAB/Octave yerleşik
`filter()` fonksiyonu, aynı katsayı vektörü $b = 1$, $a_{\mathrm{vec}} = [1,\,0,\dots,0,\,-a]$
kullanılarak karşılaştırılmıştır (2 s, $f_s = 16$ kHz, $N = 4000$, giriş tepe
değeri $0.850$):

| Ölçüm | Sonuç |
|---|---|
| $\max \lvert y_{\mathrm{loop}} - y_{\mathrm{filter}} \rvert$, $a = 0.6$ | `0.000e+00` |
| $\max \lvert y_{\mathrm{loop}} - y_{\mathrm{filter}} \rvert$, $a = 1.1$ | `0.000e+00` |
| $a = 0.6$ çıkış tepe / RMS | $0.850$ / $0.157$ (ölçekleme gerekmedi) |
| $a = 1.1$ çıkış tepe | $1.506$ |
| $a = 1.1$ kırpılan örnek oranı | $5.27\ \%$ |

$a = 1.1$ için en büyük tepe **6. yankıda** oluşur ve teoriyle birebir uyuşur:
$0.850 \times 1.1^{6} = 1.506$. 7. yankı $1.75\ \mathrm{s} + 0.30\ \mathrm{s} > 2\ \mathrm{s}$ olduğu için
pencere dışına taşar; bu nedenle $a^{7} = 1.949$ değeri ölçülen tepeye değil,
teorik büyüme eğilimine karşılık gelir.

Kararsız çıkış iki biçimde dinlenebilir hâle getirilir: **kırpılmış** (taşan
örnekler $\pm 1$'e sabitlenir, bozulma duyulur) ve **normalize edilmiş** (genlik
$\max \lvert y \rvert$'ye bölünür, büyüme duyulur ama taşma olmaz).

---

## 5. Figürler

### 5.1 Kutup-sıfır, zaman domeni ve FFT — 3×2 karşılaştırma

- **Kutup-sıfır:** $a = 0.6$ kutupları birim çemberin içinde, $a = 1.1$
  kutupları dışında; başlıkta temsili gecikme ve yarıçap yazılıdır
  ($N = 12$, $r = 0.9583$ / $1.0080$).
- **Zaman domeni:** 250 ms arayla beliren yankı kopyaları; $a = 0.6$'da
  sönümlenir, $a = 1.1$'de büyür.
- **FFT:** 4 Hz aralıklı tarak dişleri + en güçlü bileşen etrafında $\pm 50$ Hz
  normalize yakınlaştırma.

![3×2 karşılaştırma: kutup-sıfır diyagramı, zaman domeni ve FFT spektrumu](../outputs/stability_comparison_2d.png)

### 5.2 Kompleks Z-düzleminde $\lvert H(z) \rvert$ yüzeyi

$N_{\mathrm{vis}} = 10$, ızgara $[-1.35,\,1.35]^{2}$. Kutuplardaki sonsuz zirveler
$\lvert H \rvert \le 8$ ile sınırlandırılmıştır. Birim çember üzerindeki $\lvert H(e^{\,j\omega}) \rvert$
eğrisi kalın turuncu çizgi olarak yüzeye oturtulmuştur: $a = 1.1$ durumunda
rezonans tepeleri birim çemberin **dışında** kalan kutup halkasına denk gelir —
kararsızlığın görsel kanıtı.

![Z-düzleminde $\lvert H(z) \rvert$ yüzeyi ($a = 0.6$ ve $a = 1.1$)](../outputs/hz_surface_3d.png)

### 5.3 Kararlılık haritası ($\lvert a \rvert$ taraması)

- **Sol panel:** $\lvert a \rvert$ 0.05–1.30 arasında 250 noktada taranır; $\lvert a \rvert^{1/N} - 1$
  sapması ppm cinsinden çizilir. Eğri **$a = 1$'de sıfırı geçer**: kutuplar tam
  bu değerde birim çembere girer/çıkar, yani kararlılık sınırı $a = 1$'dir.
- **Orta panel:** $a^{n}$ yankı genliği (log ölçek) — sönümlü / marjinal / büyüyen.
- **Sağ panel:** temsili $N = 12$ için kutup halkaları ve $r = 0.9583$ / $1.0000$ /
  $1.0080$ farkını gösteren yakınlaştırma penceresi.

![$\lvert a \rvert$ taramasıyla kararlılık haritası](../outputs/stability_map.png)

---

## 6. Parametreler ve yeniden üretim

Bütün ayarlar tek dosyada, `src/dsp_default_config.m` içindedir:

| Alan | Varsayılan | Anlamı |
|---|---|---|
| `cfg.delay_sec` | $0.25$ | Yankı gecikmesi [s]; $N = \mathrm{round}(0.25\,f_s)$ |
| `cfg.a_stable` | $0.6$ | Kararlı örnek kazanç ($\lvert a \rvert < 1$) |
| `cfg.a_unstable` | $1.1$ | Kararsız örnek kazanç ($\lvert a \rvert \ge 1$) |
| `cfg.peak_limit` | $0.99$ | WAV'a yazmadan önce uygulanan tepe sınırı |
| `cfg.fs_expected` | $16000$ | Beklenen örnekleme frekansı [Hz] |

Gecikmeyi 125 ms yapmak için tek satır yeterlidir ($N$ otomatik $2000$ olur,
WAV adları $a$ değerinden türetildiği için kendiliğinden güncellenir):

```matlab
cfg.delay_sec = 0.125;   % N = round(0.125 * 16000) = 2000
```

Çalıştırma:

```bash
bash run.sh                       # herhangi bir dizinden
bash arayuz.sh                    # grafik arayüz (MATLAB benzeri pencereler)
octave --eval "addpath('src','tests'); run_tests"
```

```matlab
% Windows + MATLAB: kurulum ve toolbox gerekmez
run('src/main.m')          % WAV + 3 figür + doğrulama
run('tests/run_tests.m')   % T1–T8
```

`main.m` yolunu `mfilename('fullpath')` ile bulup `src/` ve `tools/` klasörlerini
kendisi `addpath` eder; elle path eklemek gerekmez. `run.sh` ve `arayuz.sh`
yalnızca Linux/bash içindir, Windows'ta gerekmez.

---

## 7. Otomatik testler (T1–T8)

`tests/run_tests.m` — son çalıştırmada `8/8` geçti:

| Test | Ne doğrular | Ölçülen sonuç |
|---|---|---|
| T1 | `dsp_echo_loop()` = `filter()` | `0.000e+00` |
| T2 | $N = 1$ özel durumu | `0.000e+00` |
| T3 | kutup yarıçapı $= \lvert a \rvert^{1/N}$ | hata `~2.7e-15` (CI'de `1.8e-15`) |
| T4 | $a < 1$ kararlı, $a > 1$ kararsız | $\lvert p \rvert$: `0.9583` / `1.0080` |
| T5 | hatalı girişlerin reddi | `4/4` |
| T6 | 3 WAV çıktısı (16 kHz, 2 s) | tamam |
| T7 | 3 PNG figürü (> 30 KB) | tamam |
| T8 | parametre dosyası tutarlılığı | $N = 4000$, $a = 0.6$ / $1.1$ |

Aynı testler her `push` ve `pull_request` olayında **GitHub Actions** üzerinde
(Ubuntu + Octave, `.github/workflows/tests.yml`) yeniden koşar: iş önce
`src/main.m`'i çalıştırıp WAV/PNG dosyalarını üretir, ardından T1–T8'i koşar.
Bir test kalırsa `exit(1)` ile iş başarısız olur, rozet kırmızıya döner; test
özeti job summary'ye, üretilen dosyalar artifact olarak 14 gün saklanır.

Test dosyasından **bağımsız** ikinci bir doğrulama daha vardır:
`tools/kontrol_elle.m` fark denklemini `filter`, kutupları `roots`, frekans
yanıtını `freqz` ile yeniden hesaplar ve C1–C5 kontrollerini raporlar
(`addpath('tools'); kontrol_elle` → `5/5 ELLE KONTROL GECTI`).

---

## 8. Sonuç

- Sistemin kararlılığı **yalnızca $a$'ya** bağlıdır: $\lvert a \rvert < 1$ kararlı,
  $\lvert a \rvert = 1$ marjinal, $\lvert a \rvert > 1$ kararsız. $N$ yalnızca kutup sayısını ve
  yarıçapın bire ne kadar yakın olduğunu değiştirir, kararlılık sınırını
  değiştirmez.
- Açık `for` döngüsü ile `filter()` **birebir** aynı sonucu verir
  (`0.000e+00`), yani teorik model ile kod tutarlıdır.
- Kararsız durumda büyüme $a^{m}$ ile üstel, kararlı durumda ise aynı oranla
  sönümlüdür; ölçümler teoriyle uyuşur ($0.850 \times 1.1^{6} = 1.506$).
- Frekans domeninde sistem 4 Hz aralıklı tarak filtre gibi davranır; $a$
  büyüdükçe tepe/çukur oranı $(1+a)/(1-a)$ ile artar.

## 9. Varsayımlar ve sınırlar

- Kod **Octave 9.4.0 + signal 1.4.6** ile test edilmiştir; **Windows + MATLAB** için
  ayrı sürüm ya da zorunlu toolbox gerekmez: Octave'e özel satırlar `OCTAVE_VERSION`
  kontrolüyle atlanır (`parula` yerine `viridis`, yoksa `jet`), `filter`, `roots`,
  `audioread`, `audiowrite` her iki ortamda da çekirdektedir, `freqz` yoksa değer
  tanımdan hesaplanır.
- Kutup-sıfır ve 3B figürlerde kutupların ayrık görülebilmesi için **temsili**
  $N_{\mathrm{vis}}$ kullanılmıştır; gerçek sistem $N = 4000$'dir ve bu, metinde ayrıca
  belirtilmiştir.
- $a = 1$ marjinal durumu ölçümle değil, analitik olarak değerlendirilmiştir
  (basamak girişte çıkış $y[n] = y[n-N] + 1$ ile doğrusal büyür).
- Giriş sinyali `audio/clean_input.wav` (16 kHz, mono, 2 s); yoksa
  `tools/dsp_generate_demo_audio.m` deterministik chirp üretir.

---

## 10. Dosya haritası

```
src/dsp_default_config.m   parametreler (tek ayar noktası)
src/dsp_echo_loop.m        y[n] = x[n] + a*y[n-N]  (açık for döngüsü)
src/plot_2d_analysis.m     3x2 figür: kutup-sıfır / zaman / FFT
src/plot_3d_surface.m      |H(z)| yüzeyi + birim çember kesişimi
src/plot_stability_map.m   |a| taraması: kararlılık sınırı
src/main.m                 ana betik (uçtan uca akış)
tools/dsp_generate_demo_audio.m  demo chirp giriş sinyali
tools/kontrol_elle.m       C1–C5: testlerden bağımsız elle teori doğrulaması
tests/run_tests.m          T1–T8 otomatik testler
tools/build_pdf.sh         docs/*.md -> docs/*.pdf (pandoc + chromium)
outputs/                   3 WAV + 3 PNG
run.sh                     dizinden bağımsız çalıştırıcı
arayuz.sh                  Octave grafik arayüzünü (MATLAB benzeri) açar
.github/workflows/tests.yml  CI: her push'ta main.m + T1–T8
docs/rapor.md              bu rapor
docs/rapor.pdf             bu raporun PDF sürümü (7 sayfa, A4)
docs/octave-hizli-basvuru.md  Octave kullanım kılavuzu (yeni başlayanlar)
docs/octave-hizli-basvuru.pdf aynı kılavuzun PDF sürümü (5 sayfa, A4)
```

