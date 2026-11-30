# GNU Octave Hızlı Başvuru

Bu belge Octave'ı **hiç kullanmamış** biri için hazırlandı; sonunda bu projeyi
tek başına çalıştırıp doğrulayabilecek kadar bilgi verir.
(Octave = MATLAB ile aynı dili konuşan, ücretsiz ve açık kaynak program.)

Bu belgenin **PDF sürümü** de depoda: `docs/octave-hizli-basvuru.pdf`
(5 sayfa, A4 — çift tıklayıp açabilirsiniz). `.md` dosyasını açan bir
görüntüleyici kayıtlı değilse `xdg-open` onu düz metin olarak açabilir;
o durumda PDF'i ya da GitHub'daki biçimli sayfayı kullanın.

---

## 1. Octave'ı çalıştırmanın üç yolu

### a) Tek satır komut (en pratik, oturum açmaz)

```bash
octave --no-gui --quiet --eval "2+3"
```

```
ans = 5
```

- `--no-gui` → pencere açma, terminalde çalış
- `--quiet` → açılış banner'ını basma
- `--eval "KOD"` → kodu çalıştır ve **çık** (kabuk komutlarına dönersin)

### b) Betik dosyası çalıştırma

```bash
octave --no-gui src/main.m              # betik bitince Octave kapanır
octave --no-gui --persist src/main.m    # betik bitince oturum AÇIK kalır
```

### c) Etkileşimli oturum (REPL / hesap makinesi modu)

```bash
octave --no-gui
```

```
octave:1> 2+3
ans = 5
octave:2> x = 10;
octave:3> x^2
ans = 100
octave:4> exit
```

- İstem `octave:1>`, `octave:2>`… diye numaralanır.
- Çıkmak için: `exit` (veya `quit`, veya `Ctrl-D`).

### d) Grafik arayüz (masaüstünde — MATLAB'a en çok benzeyen yol)

```bash
bash arayuz.sh      # proje kökünde: arayüzü doğrudan proje klasöründe açar
octave --gui        # herhangi bir klasörde: sadece arayüzü açar
```

Açılan pencerede beş bölme vardır:

| Bölme | Ne işe yarar |
|---|---|
| **Command Window** | Komut yazdığın yer — `octave:1>` isteminin pencere hâli |
| **Workspace** | Değişkenler (`a`, `N`, `x`, `y`…) değerleriyle listelenir |
| **File Browser** | Dosya gezgini; `.m` dosyasına çift tıkla → **Editör**'de açılır |
| **Editor** | `.m` dosyalarını renklendirir; `F5` ile çalıştırır, satır başına kesme noktası koyabilirsin |
| **Command History** | Önceki komutlar; çift tıkla → tekrar çalışır |

Projeyi **arayüzden** çalıştırmak için Command Window'a tek satır yaz:

```matlab
run('src/main.m')       % tüm analiz çalışır, figürler ayrı pencerelerde açılır
```

Figür penceresinin araç çubuğundan yakınlaştırma, kaydırma, veri ipucu (data
cursor) ve "Save as" yapabilirsin — PNG'ler ayrıca `outputs/` klasörüne zaten
kaydedilir. Masaüstüne **çift tıklanabilir kısayol** koymak için (bir kez):

```bash
bash arayuz.sh --kisayol
```

> Bu pencere de bir Octave oturumudur: `run(...)`, `2+3`, `exit` çalışır; ama
> `bash run.sh` gibi **kabuk komutları çalışmaz**. Kabuk komutu gerekiyorsa
> başına `!` koy: `!ls outputs` — ya da normal bir terminal penceresi aç.

---

## 2. Hangi istemdesin? (en sık karışan nokta)

| Ekranda gördüğün | Neredesin | Ne yazılır |
|---|---|---|
| `debian@debian:~/proje$` | **bash** (kabuk) | `octave ...`, `ls`, `cd`, `bash run.sh` |
| `octave:3>` | **Octave** | sadece Octave kodu: `2+3`, `exit` |

Karışırsan hata mesajından anla:

| Hata | Anlamı | Çözüm |
|---|---|---|
| `error: 'octave' undefined near line 1` | Octave'ın içindesin, kabuk komutu yazdın | `exit` yaz, sonra komutu bash'te çalıştır |
| `bash: octave: command not found` | Octave kurulu değil | `sudo apt install octave octave-signal` |
| `error: 'kontrol_elle' undefined` | dosya arama yolunda yok | önce `addpath('tools')` |
| `parse error: syntax error` | tırnak/parantez eşleşmiyor | `"` `'` `(` `)` sayısını kontrol et |
| `warning: addpath: ... yok` | yanlış dizindesin | `disp(pwd)` ile bak, `cd` ile proje köküne gel |

> Kural: `octave --...` ile başlayan satırlar **bash**'e, geri kalanı **Octave**'a.

---

## 3. Octave içinde temel komutlar

| Komut | Ne yapar |
|---|---|
| `pwd` | bulunduğun dizin (`ans = /yol` biçiminde basar; sade hâli: `disp(pwd)`) |
| `cd('..')`, `cd('/yol')` | dizin değiştir (bash'teki `cd` gibi ama **parantezli ve tırnaklı**) |
| `ls`, `dir` | dizin içeriğini listele |
| `what` | mevcut dizindeki `.m` dosyalarını listele |
| `help plot` | fonksiyonun kısa yardımı |
| `doc plot` | ayrıntılı yardım (yalnızca `--gui`) |
| `who` / `whos` | tanımlı değişkenler / boyutlarıyla birlikte |
| `clear` | tüm değişkenleri sil |
| `clc` | ekranı temizle |
| `format short` / `format long` | sayı gösterim biçimi |
| `pkg list`, `pkg load signal` | yüklü paketler / paket yükle |
| `addpath('src')` | `src/` klasörünü arama yoluna ekle |
| `path` | arama yolunu göster |
| `exit` / `quit` | çık |
| `Ctrl-C` | çalışan hesabı iptal et |
| `Ctrl-D` | çıkış (EOF) |

---

## 4. Dilin 10 temel kuralı (MATLAB ile aynı)

```matlab
% yorum satırı (yüzde işareti)

a = 5            % noktalı virgül YOK -> sonuç ekrana basılır:  a = 5
b = 5;           % noktalı virgül VAR -> sessizce atanır
c = a + b        % c = 10

v = [1 2 3]              % satır vektörü
m = [1 2; 3 4]           % 2x2 matris (';' satır ayırır)
v(2)                     % 2. eleman -> 2   (indeksler 1'den başlar!)
v(end)                   % son eleman -> 3
w = v .* 2               % eleman bazlı çarpma -> [2 4 6]
t = 0:0.1:1              % 0'dan 1'e 0.1 adımlı vektör (11 eleman)
A = ones(2,3); B = zeros(3,1); C = rand(2,2);   % hazır matrisler

fprintf('a = %d, c = %d\n', a, c);   % biçimli yazdırma
x = [1 2 3]';
y = filter(1, [1 0 0 -0.6], x);      % FIR/IIR filtre (bu projenin kalbi)
```

- Uzun satırı bölmek için `...` kullanılır:
  ```matlab
  y = filter(1, [1, zeros(1, 3999), -0.6], ...
             x);
  ```
- Fonksiyon yazmak istersen (bu projede `src/dsp_echo_loop.m` böyle):
  ```matlab
  function y = iki_kat(x)
      y = 2 * x;
  end
  ```
  Dosya adı **fonksiyon adıyla aynı** olmalı: `iki_kat.m`.

---

## 5. Bu proje için hazır komutlar

```bash
# 0) proje köküne git (boşluklu yolu elle yazmamak için joker)
cd ~/Masaüstü/Sinyaller*

# 1) her şeyi çalıştır: 3 WAV + 3 PNG üretir, doğrular, istatistik basar
bash run.sh                 # bitince Octave oturumu açık kalır -> exit ile dön

# 2) 8 otomatik test (T1-T8)
octave --no-gui --quiet --eval "addpath('tests'); run_tests"

# 3) testlerden bağımsız 5 elle kontrol (C1-C5)
octave --no-gui --quiet --eval "addpath('tools'); kontrol_elle"

# 4) üretilenleri gözle / sesle incele
xdg-open outputs/stability_map.png
aplay outputs/echo_stable_a0.6.wav
```

Tek bir parametreyi değiştirmek: `src/dsp_default_config.m` içindeki değeri
(yankı süresi, `a` kazançları) düzenle, sonra 1. adımı tekrar çalıştır.

---

## 6. 5 dakikalık mini alıştırma

Octave'ı aç (`octave --no-gui`) ve sırayla yaz:

```matlab
2 + 3 * 4            % 14
x = 1:10;            % 1'den 10'a vektör
sum(x)               % 55
y = x.^2;            % her elemanın karesi
[y(1) y(end)]        % 1 100

% 440 Hz'lik 1 saniyelik sinüs ve onun 250 ms'lik yankısı
fs = 16000;                                    % örnekleme frekansı
t  = (0:fs-1)' / fs;                           % zaman vektörü (sütun)
s  = sin(2*pi*440*t);
e  = filter(1, [1, zeros(1,3999), -0.6], s);   % N = 4000 örnek = 250 ms
max(abs(s)), max(abs(e))                       % 1.0000   2.1760
exit
```

Doğrulama: `max(abs(e))` çıktısı 1'den büyük olmalı; çünkü `a = 0.6` ile
yankılar %60 kazançla üst üste biner: `1 + 0.6 + 0.36 + 0.216 = 2.176`.

---

## 7. Sık yapılan hatalar

1. **Octave istemine bash komutu yazmak** → `error: 'octave' undefined`. → `exit`.
2. **Octave'da `cd /yol` yazmak**: `cd` bir fonksiyondur, `cd('/yol')` gerekir
   (bash'te ise parantezsiz). Aynı şekilde `ls` yerine `dir` de çalışır.
3. **Windows'tan kopyalanmış `\` yolları**: Octave'da `/` kullan
   (`audio/clean_input.wav`).
4. **Noktalı virgülü unutmak**: her satırda çıktı basılır, ekran kirlenir.
5. **`addpath` yapmadan fonksiyon çağırmak** → `'fonksiyon' undefined`.
6. **`--persist` ile açık kalan oturumu unutmak**: yazdığın komutlar bash'e
   değil Octave'a gider (bu projede `run.sh` bu yüzden ipucu basar).

