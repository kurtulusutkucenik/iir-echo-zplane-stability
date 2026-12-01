# Ek — Kaynak Kod, Çalıştırma Adımları ve Test Çıktıları

```{=html}
<style>
/* Uzun kod blokları sayfa sonunda bölünebilsin (rapor CSS'i avoid kullanıyor) */
pre { break-inside: auto !important; page-break-inside: auto !important;
      font-size: 8.2pt; line-height: 1.25; }
h3 { margin-top: 10px; }
</style>
```

> Bu ek, teslim raporunun devamıdır. Raporda anlatılan IIR yankı sisteminin
> **tamamlanmış kaynak kodu**, çalıştırma adımları ve gerçek konsol çıktıları
> burada birebir yer alır. Kod dosyaları depoda `src/`, `tests/`, `tools/`
> klasörlerindedir; bu ekte okunabilirlik için tek belgeye toplanmıştır.

---

## E.1 Dosya yapısı

| Yol | Görev |
|---|---|
| `src/dsp_default_config.m` | Tüm parametrelerin tek ayar noktası (gecikme, kazançlar, tepe sınırı). |
| `src/dsp_echo_loop.m` | Fark denkleminin açık `for` döngüsüyle gerçeklenmesi. |
| `src/main.m` | Ana betik: sesi okur, üç çıkışı üretir, `filter()` ile doğrular, figürleri kaydeder. |
| `src/plot_2d_analysis.m` | 3x2 karşılaştırma figürü: kutup-sıfır, zaman domeni, tek taraflı spektrum. |
| `src/plot_3d_surface.m` | Kompleks Z-düzleminde \|H(z)\| yüzeyi ve birim çember. |
| `src/plot_stability_map.m` | \|a\| taraması: kutup yarıçapı sapması, yankı büyümesi, kutup halkaları. |
| `tests/run_tests.m` | Sekiz otomatik doğrulama testi (T1–T8). |
| `tools/kontrol_elle.m` | Testlerden bağımsız beş elle teori kontrolü (C1–C5). |
| `tools/dsp_generate_demo_audio.m` | Giriş dosyası yoksa deterministik demo sinyali üretir. |
| `run.sh` | Hangi dizinden çağrılırsa çağrılsın projeyi çalıştırır (Linux). |
| `arayuz.sh` | Octave grafik arayüzünü proje kökünde açar (Linux). |
| `.github/workflows/tests.yml` | GitHub Actions: her push'ta `main.m` + T1–T8 koşar. |
| `audio/clean_input.wav` | 16 kHz, mono, 2 s giriş sinyali |
| `outputs/` | Üretilen 3 WAV + 3 PNG |
| `docs/rapor.pdf` | Teslim raporu (bu belgenin ilk 7 sayfası) |

---

## E.2 Çalıştırma

**MATLAB (Windows) — kurulum ve toolbox gerekmez:**

1. Proje klasörünü MATLAB'de *Current Folder* yapın.
2. `src/main.m` dosyasını açıp **Run (F5)** deyin (veya Command Window'a `run('src/main.m')` yazın).
3. `outputs/` klasöründe 3 WAV + 3 PNG oluşur.

**GNU Octave (Linux):**

```bash
octave --persist src/main.m      # ya da: bash run.sh
```

**Testler ve elle kontrol:**

```matlab
run('tests/run_tests.m')     % T1-T8
run('tools/kontrol_elle.m')  % C1-C5
```

---

## E.3 Kaynak kod

### E.3.1 `src/dsp_default_config.m`

Tüm parametrelerin tek ayar noktası (gecikme, kazançlar, tepe sınırı).

```matlab
function cfg = dsp_default_config()

  cfg.delay_sec   = 0.25;
  cfg.a_stable    = 0.6;
  cfg.a_unstable  = 1.1;
  cfg.peak_limit  = 0.99;
  cfg.fs_expected = 16000;
end
```

### E.3.2 `src/dsp_echo_loop.m`

Fark denkleminin açık `for` döngüsüyle gerçeklenmesi.

```matlab
function y = dsp_echo_loop(x, a, N)

  if nargin < 3
    error('dsp_echo_loop: x, a ve N olmak uzere 3 giris argumani gerekli.');
  end
  if ~isvector(x) || ~isscalar(a) || ~isreal(a)
    error('dsp_echo_loop: x vektor, a gercek skaler olmali.');
  end
  if ~isscalar(N) || N < 1 || fix(N) ~= N
    error('dsp_echo_loop: N pozitif tam sayi olmali.');
  end

  x = x(:);
  L = numel(x);
  y = zeros(L, 1);

  for n = 1:L
    if n > N
      y(n) = x(n) + a * y(n - N);
    else
      y(n) = x(n);
    end
  end
end
```

### E.3.3 `src/main.m`

Ana betik: sesi okur, üç çıkışı üretir, `filter()` ile doğrular, figürleri kaydeder.

```matlab
if exist('OCTAVE_VERSION', 'builtin')
    pkg load signal;
end
clear; close all; clc;

src_dir  = fileparts(mfilename('fullpath'));
root_dir = fileparts(src_dir);
addpath(src_dir);
addpath(fullfile(root_dir, 'tools'));

audio_file = fullfile(root_dir, 'audio', 'clean_input.wav');
out_dir    = fullfile(root_dir, 'outputs');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end

if ~exist(audio_file, 'file')
    fprintf('[BILGI] %s bulunamadi -> demo sinyal uretiliyor.\n', audio_file);
    dsp_generate_demo_audio(audio_file);
end

[x, fs] = audioread(audio_file);
if size(x, 2) > 1
    x = mean(x, 2);
end
x = x(:);

fprintf('Giris dosyasi : %s\n', audio_file);
fprintf('fs = %d Hz, sure = %.3f s, ornek sayisi = %d, tepe = %.3f\n\n', ...
        fs, numel(x)/fs, numel(x), max(abs(x)));

cfg        = dsp_default_config();
delay_sec  = cfg.delay_sec;
a_stable   = cfg.a_stable;
a_unstable = cfg.a_unstable;
N          = round(delay_sec * fs);

if fs ~= cfg.fs_expected
    fprintf('[UYARI] Giris %d Hz, beklenen %d Hz; N = %d ornege gore hesaplandi.\n', ...
            fs, cfg.fs_expected, N);
end

fprintf('Gecikme = %.3f s -> N = %d ornek\n', delay_sec, N);
fprintf('a_stable = %.1f,  a_unstable = %.1f\n\n', a_stable, a_unstable);

a_vec_stable   = [1, zeros(1, N-1), -a_stable];
a_vec_unstable = [1, zeros(1, N-1), -a_unstable];

y_loop_s     = dsp_echo_loop(x, a_stable, N);
y_filter_s   = filter(1, a_vec_stable, x);
err_stable   = max(abs(y_loop_s - y_filter_s));

y_loop_u     = dsp_echo_loop(x, a_unstable, N);
y_filter_u   = filter(1, a_vec_unstable, x);
err_unstable = max(abs(y_loop_u - y_filter_u));

fprintf('--- Dogrulama: dsp_echo_loop() vs. filter() ---\n');
fprintf('a = %.1f : max|y_loop - y_filter| = %.3e\n', a_stable,   err_stable);
fprintf('a = %.1f : max|y_loop - y_filter| = %.3e\n', a_unstable, err_unstable);
if (err_stable < 1e-9) && (err_unstable < 1e-9)
    dogrulama = 'EVET (fark yuvarlama hatasi mertebesinde)';
else
    dogrulama = 'HAYIR (fark beklenenden buyuk!)';
end
fprintf('Sonuclar birbirini tutuyor mu? %s\n\n', dogrulama);

y_out_s = y_loop_s;
peak_s  = max(abs(y_out_s));
if peak_s > cfg.peak_limit
    y_out_s = cfg.peak_limit * y_out_s / peak_s;
end
file_s = fullfile(out_dir, sprintf('echo_stable_a%.1f.wav', a_stable));
audiowrite(file_s, y_out_s, fs);

y_clip    = max(min(y_loop_u, 1), -1);
file_clip = fullfile(out_dir, ...
                     sprintf('echo_unstable_a%.1f_clipped.wav', a_unstable));
audiowrite(file_clip, y_clip, fs);

y_norm    = y_loop_u / max(abs(y_loop_u));
file_norm = fullfile(out_dir, ...
                     sprintf('echo_unstable_a%.1f_normalized.wav', a_unstable));
audiowrite(file_norm, y_norm, fs);

n_echo = floor((numel(x) - 1) / N);
fprintf('--- Cikis istatistikleri ---\n');
fprintf('a = %.1f : tepe = %.3f  (olcekleme: %.3f), RMS = %.3f\n', ...
        a_stable, peak_s, cfg.peak_limit/max(peak_s, cfg.peak_limit), ...
        sqrt(mean(y_loop_s.^2)));
fprintf('a = %.1f : tepe = %.3f, beklenen buyume ~ a^n = %.3f (n = %d yanki)\n', ...
        a_unstable, max(abs(y_loop_u)), a_unstable^n_echo, n_echo);
fprintf('a = %.1f : kirpilan ornek orani = %.2f %%\n\n', ...
        a_unstable, 100 * mean(abs(y_loop_u) > 1));

fig_2d_file = fullfile(out_dir, 'stability_comparison_2d.png');
plot_2d_analysis(x, fs, y_loop_s, y_loop_u, ...
                 a_stable, a_unstable, fig_2d_file);
fprintf('[KAYIT] %s\n', fig_2d_file);

fig_3d_file = fullfile(out_dir, 'hz_surface_3d.png');
plot_3d_surface([a_stable a_unstable], fig_3d_file);
fprintf('[KAYIT] %s\n', fig_3d_file);

fig_map_file = fullfile(out_dir, 'stability_map.png');
plot_stability_map(N, fig_map_file);
fprintf('[KAYIT] %s\n', fig_map_file);

fprintf('\n--- Uretilen dosyalar (outputs/) ---\n');
out_list = {file_s, file_clip, file_norm, fig_2d_file, fig_3d_file, fig_map_file};
for k = 1:numel(out_list)
    d = dir(out_list{k});
    if isempty(d)
        fprintf('  [HATA] %s\n', out_list{k});
    else
        fprintf('  %-52s %8.1f KB\n', d(1).name, d(1).bytes / 1024);
    end
end
fprintf('\nTamamlandi.\n');
```

### E.3.4 `src/plot_2d_analysis.m`

3x2 karşılaştırma figürü: kutup-sıfır, zaman domeni, tek taraflı spektrum.

```matlab
function fig = plot_2d_analysis(x, fs, y_stable, y_unstable, a_stable, a_unstable, out_png)

  if nargin < 7
    error('plot_2d_analysis: 7 giris argumani gerekli.');
  end

  N_vis = 12;
  f_max = 4000;

  x  = x(:);
  y1 = y_stable(:);
  y2 = y_unstable(:);

  L = numel(x);
  t = (0:L-1)' / fs;

  fig = figure('Visible', 'off', 'Color', 'w', 'Position', [60 40 960 760]);
  set(fig, 'Name', 'IIR Yanki Sistemi - Kararlilik Karsilastirmasi', ...
           'NumberTitle', 'off');

  a_vec = [a_stable, a_unstable];
  for k = 1:2
    subplot(3, 2, k);
    draw_pole_zero(a_vec(k), N_vis);
    if a_vec(k) < 1
      durum = 'KARARLI';
    else
      durum = 'KARARSIZ';
    end
    title(sprintf('%s: a = %.1f   (N = %d, r = %.4f)', ...
                  durum, a_vec(k), N_vis, abs(a_vec(k))^(1/N_vis)));
  end

  y_all  = {y1, y2};
  colors = {[0.00 0.35 0.85], [0.85 0.10 0.10]};

  for k = 1:2
    yy    = y_all{k};
    color = colors{k};
    a     = a_vec(k);

    subplot(3, 2, 2 + k);
    plot(t, x, 'Color', [0.65 0.65 0.65], 'LineWidth', 0.8);
    hold on;
    plot(t, yy, 'Color', color, 'LineWidth', 1.1);
    grid on;
    xlim([0 t(end)]);
    xlabel('Zaman (s)');
    ylabel('Genlik');
    title(sprintf('Zaman Domini: a = %.1f', a));
    legend({'Orijinal x[n]', sprintf('Yankili y[n] (a = %.1f)', a)}, ...
           'Location', 'northeast');
    set(gca, 'FontSize', 9);

    [f, Px] = one_sided_spectrum(x, fs);
    [~, Py] = one_sided_spectrum(yy, fs);
    band = (f <= f_max);

    subplot(3, 2, 4 + k);
    plot(f(band), Px(band), 'Color', [0.65 0.65 0.65], 'LineWidth', 0.7);
    hold on;
    plot(f(band), Py(band), 'Color', color, 'LineWidth', 0.9);
    grid on;
    xlim([0 f_max]);
    xlabel('Frekans (Hz)');
    ylabel('|Y(f)|');
    title(sprintf('FFT Genlik Spektrumu: a = %.1f (tarak yapisi)', a));
    legend({'Orijinal |X(f)|', sprintf('Yankili |Y(f)| (a = %.1f)', a)}, ...
           'Location', 'northeast');
    set(gca, 'FontSize', 9);

    idx = find(band & (f > 50));
    [~, im] = max(Px(idx));
    f_peak = f(idx(im));
    f_lo   = max(0, f_peak - 50);
    f_hi   = f_peak + 50;

    p = get(gca, 'Position');
    axes('Position', [p(1) + 0.06*p(3), p(2) + 0.46*p(4), ...
                      0.34*p(3), 0.34*p(4)]);
    zoom_x = (f >= f_lo) & (f <= f_hi);
    seg_x  = Px(zoom_x);
    seg_y  = Py(zoom_x);
    plot(f(zoom_x), seg_x / max(seg_x), 'Color', [0.65 0.65 0.65], ...
         'LineWidth', 1.0);
    hold on;
    plot(f(zoom_x), seg_y / max(seg_y), 'Color', color, 'LineWidth', 1.3);
    grid on;
    box on;
    set(gca, 'FontSize', 7, 'XTick', [], 'YTick', []);
    xlim([f_lo f_hi]);
    ylim([0 1.15]);
    title({'Tarak detayi (norm.)', sprintf('%d-%d Hz', round(f_lo), round(f_hi))}, ...
          'FontSize', 6.5);
  end

  if ~isempty(out_png)
    print(fig, out_png, '-dpng', '-r300');
  end
end

function draw_pole_zero(a, N_vis)
  theta = linspace(0, 2*pi, 400);
  plot(cos(theta), sin(theta), 'k--', 'LineWidth', 1.0);
  hold on;

  plot(0, 0, 'o', 'MarkerSize', 9, 'LineWidth', 1.6, ...
       'MarkerEdgeColor', [0.00 0.55 0.00]);

  poles = roots([1, zeros(1, N_vis - 1), -a]);
  plot(real(poles), imag(poles), 'x', 'MarkerSize', 10, 'LineWidth', 2.0, ...
       'Color', [0.85 0.10 0.10]);

  axis([-1.15 1.15 -1.15 1.15]);
  axis square;
  grid on;
  xlabel('Re\{z\}');
  ylabel('Im\{z\}');
  set(gca, 'FontSize', 9);
  lg = legend({'Birim cember', 'Sifirlar (orijin)', 'Kutuplar'}, ...
              'Orientation', 'horizontal', 'Location', 'southoutside');
  set(lg, 'FontSize', 7);
end

function [f, P1] = one_sided_spectrum(y, fs)
  y = y(:);
  L = numel(y);
  Y = fft(y);
  P2 = abs(Y) / L;
  n_half = floor(L/2) + 1;
  P1 = P2(1:n_half);
  if n_half > 2
    P1(2:end-1) = 2 * P1(2:end-1);
  end
  f = fs * (0:n_half-1)' / L;
end
```

### E.3.5 `src/plot_3d_surface.m`

Kompleks Z-düzleminde \|H(z)\| yüzeyi ve birim çember.

```matlab
function fig = plot_3d_surface(a_list, out_png)

  if nargin < 1 || isempty(a_list)
    a_list = [0.6 1.1];
  end
  if nargin < 2
    out_png = '';
  end

  N_vis   = 10;
  z_limit = 1.35;
  h_cap   = 8;
  n_grid  = 161;

  v = linspace(-z_limit, z_limit, n_grid);
  [X, Y] = meshgrid(v, v);
  Z = X + 1i * Y;

  theta  = linspace(0, 2*pi, 360);
  z_circ = exp(1i * theta);

  n_a = numel(a_list);
  fig = figure('Visible', 'off', 'Color', 'w', 'Position', [60 80 1040 470]);
  set(fig, 'Name', 'IIR Yanki Sistemi - |H(z)| Yuzeyi', 'NumberTitle', 'off');

  try
    cmap = viridis(256);
  catch
    cmap = jet(256);
  end

  for k = 1:n_a
    a = a_list(k);

    H_mag = abs(1 ./ (1 - a * (Z .^ (-N_vis))));
    H_mag(H_mag > h_cap) = h_cap;

    subplot(1, n_a, k);
    colormap(cmap);
    surf(X, Y, H_mag, 'EdgeColor', 'none');
    hold on;
    shading interp;

    H_circ = abs(1 ./ (1 - a * (z_circ .^ (-N_vis))));
    H_circ(H_circ > h_cap) = h_cap;
    plot3(real(z_circ), imag(z_circ), H_circ, 'LineWidth', 3.0, ...
          'Color', [1.00 0.35 0.00]);
    plot3(real(z_circ), imag(z_circ), zeros(size(z_circ)), 'k-', ...
          'LineWidth', 1.5);

    xlim([-z_limit z_limit]);
    ylim([-z_limit z_limit]);
    zlim([0 h_cap + 0.6]);
    set(gca, 'CLim', [0 h_cap], 'FontSize', 9);
    grid on;
    box on;
    view([-35 28]);
    xlabel('Re\{z\}');
    ylabel('Im\{z\}');
    zlabel('|H(z)|');
    if a < 1
      durum = 'KARARLI';
    else
      durum = 'KARARSIZ';
    end
    title(sprintf('%s: a = %.1f   (temsili N = %d)', durum, a, N_vis));
    colorbar;
  end

  if ~isempty(out_png)
    print(fig, out_png, '-dpng', '-r300');
  end
end
```

### E.3.6 `src/plot_stability_map.m`

\|a\| taraması: kutup yarıçapı sapması, yankı büyümesi, kutup halkaları.

```matlab
function fig = plot_stability_map(N, out_png)

  if nargin < 1 || isempty(N)
    N = 4000;
  end
  if nargin < 2
    out_png = '';
  end

  a_sweep = linspace(0.05, 1.30, 250);
  N_vis   = 12;

  fig = figure('Visible', 'off', 'Color', 'w', 'Position', [60 120 1040 380]);
  set(fig, 'Name', 'Kararlilik Haritasi', 'NumberTitle', 'off');

  axes('Position', [0.06 0.18 0.25 0.68]);
  dev_ppm = (a_sweep.^(1/N) - 1) * 1e6;
  plot(a_sweep, dev_ppm, 'LineWidth', 2.0, 'Color', [0.00 0.35 0.85]);
  hold on;
  plot([a_sweep(1) a_sweep(end)], [0 0], 'k--', 'LineWidth', 1.0);
  yl = [-max(abs(dev_ppm)) max(abs(dev_ppm))] * 1.05;
  plot([1 1], yl, ':', 'Color', [0.85 0.10 0.10], 'LineWidth', 2.0);
  ylim(yl);
  xlim([a_sweep(1) a_sweep(end)]);
  grid on;
  box on;
  set(gca, 'FontSize', 9);
  xlabel('|a|');
  ylabel('|a|^(1/N) - 1   [ppm]');
  title(sprintf('Kutup yaricapi sapmasi (N = %d)', N));
  text(1.04, 0.80*yl(2), 'a = 1', 'Color', [0.85 0.10 0.10], ...
       'FontSize', 8, 'Rotation', 90, 'VerticalAlignment', 'middle');

  axes('Position', [0.375 0.18 0.25 0.68]);
  n_echo = 0:7;
  a_demo = [0.85 1.00 1.10];
  col    = {[0.00 0.45 0.75], [0.20 0.20 0.20], [0.85 0.10 0.10]};
  hold on;
  for k = 1:numel(a_demo)
    semilogy(n_echo, a_demo(k).^n_echo, 'o-', 'LineWidth', 1.8, ...
             'MarkerSize', 5, 'Color', col{k});
  end
  grid on;
  box on;
  set(gca, 'FontSize', 9, 'YTick', [0.25 0.5 1 2 3]);
  xlim([0 n_echo(end)]);
  ylim([0.25 3.0]);
  xlabel('yanki indeksi  n');
  ylabel('teorik tepe genligi  a^n');
  title('Yanki genligi: sonumlu / marjinal / buyuyen');
  legend(arrayfun(@(v) sprintf('a = %.2f', v), a_demo, 'UniformOutput', false), ...
         'Location', 'northwest');

  axes('Position', [0.69 0.28 0.24 0.56]);
  theta = linspace(0, 2*pi, 400);
  plot(cos(theta), sin(theta), 'k--', 'LineWidth', 1.2);
  hold on;
  a_halka = [0.6 1.0 1.1];
  col3    = {[0.00 0.45 0.75], [0.20 0.20 0.20], [0.85 0.10 0.10]};
  h = zeros(1, numel(a_halka));
  for k = 1:numel(a_halka)
    r = a_halka(k)^(1/N_vis);
    h(k) = plot(r*cos(theta), r*sin(theta), 'LineWidth', 1.8, 'Color', col3{k});
  end
  axis([-1.25 1.25 -1.25 1.25]);
  axis square;
  grid on;
  box on;
  set(gca, 'FontSize', 9);
  xlabel('Re\{z\}');
  ylabel('Im\{z\}');
  title(sprintf('Kutup halkalari (temsili N = %d)', N_vis));
  legend(h, arrayfun(@(v) sprintf('a = %.1f (r = %.4f)', v, v^(1/N_vis)), ...
         a_halka, 'UniformOutput', false), ...
         'Location', 'southoutside', 'Orientation', 'horizontal');

  p  = get(gca, 'Position');
  axes('Position', [p(1) + 0.30*p(3), p(2) + 0.28*p(4), ...
                    0.40*p(3), 0.36*p(4)], 'Color', 'w');
  plot(cos(theta), sin(theta), 'k--', 'LineWidth', 1.0);
  hold on;
  for k = 1:numel(a_halka)
    r = a_halka(k)^(1/N_vis);
    plot(r*cos(theta), r*sin(theta), 'LineWidth', 1.6, 'Color', col3{k});
  end
  axis([0.660 0.730 0.660 0.730]);
  axis square;
  grid on;
  box on;
  set(gca, 'FontSize', 7, 'XTick', [], 'YTick', []);
  t = title('yakinlastirma:  r = 0.9583 / 1.0000 / 1.0080', 'FontSize', 7);
  set(t, 'BackgroundColor', 'w');

  if ~isempty(out_png)
    print(fig, out_png, '-dpng', '-r300');
  end
end
```

### E.3.7 `tests/run_tests.m`

Sekiz otomatik doğrulama testi (T1–T8).

```matlab
function ok = run_tests()

  root = fileparts(fileparts(mfilename('fullpath')));
  addpath(fullfile(root, 'src'));
  addpath(fullfile(root, 'tools'));
  if exist('OCTAVE_VERSION', 'builtin')
    pkg load signal;
  end

  n_ok    = 0;
  n_kalan = 0;

  try
    rng(7);
  catch
    rand('seed', 7); randn('seed', 7);
  end

  fprintf('\n=== IIR Yanki Sistemi - Testler ===\n');

  x  = randn(2000, 1);
  e1 = 0;
  for a = [0.6 1.1]
    N  = 10;
    e1 = max(e1, max(abs(dsp_echo_loop(x, a, N) - ...
                       filter(1, [1, zeros(1, N-1), -a], x))));
  end
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T1  dsp_echo_loop == filter', ...
                          e1 < 1e-12, sprintf('max fark = %.3e', e1));

  a  = 0.7;
  e2 = max(abs(dsp_echo_loop(x, a, 1) - filter(1, [1 -a], x)));
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T2  N = 1 (tek ornek gecikme)', ...
                          e2 < 1e-12, sprintf('max fark = %.3e', e2));

  N  = 12;
  e3 = 0;
  for a = [0.6 1.1]
    p  = roots([1, zeros(1, N-1), -a]);
    e3 = max(e3, max(abs(abs(p) - abs(a)^(1/N))));
  end
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T3  kutup yaricapi = |a|^(1/N)', ...
                          e3 < 1e-12, sprintf('max hata = %.3e', e3));

  p_s = roots([1, zeros(1, N-1), -0.6]);
  p_u = roots([1, zeros(1, N-1), -1.1]);
  kosul = all(abs(p_s) < 1) && all(abs(p_u) > 1);
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T4  a<1 kararli / a>1 kararsiz', ...
                          kosul, sprintf('max|p|: %.4f / %.4f', ...
                          max(abs(p_s)), max(abs(p_u))));

  e5 = 0;
  try
    dsp_echo_loop(x, 0.6);
  catch
    e5 = e5 + 1;
  end
  try
    dsp_echo_loop(x, 0.6, 0);
  catch
    e5 = e5 + 1;
  end
  try
    dsp_echo_loop(x, 0.6, 2.5);
  catch
    e5 = e5 + 1;
  end
  try
    dsp_echo_loop(x, 1i, 10);
  catch
    e5 = e5 + 1;
  end
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T5  hatali girisler hata veriyor', ...
                          e5 == 4, sprintf('%d/4 durum yakalandi', e5));

  wavs = {'echo_stable_a0.6.wav', 'echo_unstable_a1.1_clipped.wav', ...
          'echo_unstable_a1.1_normalized.wav'};
  e6 = 0;
  for k = 1:numel(wavs)
    f = fullfile(root, 'outputs', wavs{k});
    if ~exist(f, 'file')
      e6 = -1;
      break;
    end
    [y, fs] = audioread(f);
    e6 = max([e6, abs(fs - 16000), double(numel(y) ~= 32000), ...
              double(max(abs(y)) > 1.0)]);
  end
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T6  3 WAV ciktisi (16 kHz, 2 s)', ...
                          e6 == 0, yorum(e6, ' -> once main.m calistirin'));

  pngs = {'stability_comparison_2d.png', 'hz_surface_3d.png', ...
          'stability_map.png'};
  e7 = 0;
  for k = 1:numel(pngs)
    d = dir(fullfile(root, 'outputs', pngs{k}));
    if isempty(d)
      e7 = -1;
      break;
    end
    e7 = max(e7, double(d(1).bytes < 30000));
  end
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T7  3 PNG figuru (> 30 KB)', ...
                          e7 == 0, yorum(e7, ' -> once main.m calistirin'));

  cfg   = dsp_default_config();
  N_cfg = round(cfg.delay_sec * cfg.fs_expected);
  kosul = isstruct(cfg) && cfg.a_stable < 1 && cfg.a_unstable >= 1 && ...
          cfg.delay_sec > 0 && cfg.peak_limit <= 1 && N_cfg > 0;
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T8  dsp_default_config tutarli', ...
                          kosul, sprintf('N = %d, a = %.1f / %.1f', N_cfg, ...
                          cfg.a_stable, cfg.a_unstable));

  fprintf('----------------------------------\n');
  fprintf('Gecen: %d  |  Kalan: %d\n', n_ok, n_kalan);
  ok = (n_kalan == 0);
  if ok
    fprintf('SONUC: TUM TESTLER GECTI\n\n');
  else
    fprintf('SONUC: BASARISIZ TEST VAR\n\n');
  end
end

function [n_ok, n_kalan] = rapor(n_ok, n_kalan, ad, kosul, ek)
  if kosul
    n_ok = n_ok + 1;
    fprintf('[GECTI] %-38s %s\n', ad, ek);
  else
    n_kalan = n_kalan + 1;
    fprintf('[KALDI] %-38s %s\n', ad, ek);
  end
end

function s = yorum(kod, ipucu)
  if kod == 0
    s = 'tamam';
  else
    s = ipucu;
  end
end
```

### E.3.8 `tools/kontrol_elle.m`

Testlerden bağımsız beş elle teori kontrolü (C1–C5).

```matlab
function ok = kontrol_elle()

if exist('OCTAVE_VERSION', 'builtin')
    pkg load signal;
end

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'src'));

fprintf('\n=== Elle Kontrol (test dosyasindan bagimsiz) ===\n');

gecen = 0; toplam = 0;
N = 250; a = 0.85; fs = 16000;

x  = randn(4000, 1);
y  = dsp_echo_loop(x, a, N);
y2 = filter(1, [1, zeros(1, N-1), -a], x);
e  = max(abs(y - y2));
[gecen, toplam] = rapor(gecen, toplam, 'C1', 'dongu == filter()', e, 1e-12, ...
    sprintf('max fark = %.3e', e));

p  = roots([1, zeros(1, N-1), -a]);
e  = abs(max(abs(p)) - a^(1/N));
[gecen, toplam] = rapor(gecen, toplam, 'C2', 'max|p| == |a|^(1/N)', e, 1e-9, ...
    sprintf('max|p| = %.6f, |a|^(1/N) = %.6f', max(abs(p)), a^(1/N)));

h  = dsp_echo_loop([1; zeros(2000, 1)], a, N);
m  = 0:4;
e  = max(abs(h(1 + m*N) - (a.^m).'));
[gecen, toplam] = rapor(gecen, toplam, 'C3', 'h[mN] == a^m', e, 1e-12, ...
    sprintf('h[mN] = %s', mat2str(h(1 + m*N).', 4)));

try
    H = freqz(1, [1, zeros(1, N-1), -a], [0, fs/(2*N)], fs);
catch
    w = [0, pi/N];
    H = 1 ./ (1 - a * exp(-1i * w * N));
end
e  = max(abs([abs(H(1)) - 1/(1-a), abs(H(2)) - 1/(1+a)]));
[gecen, toplam] = rapor(gecen, toplam, 'C4', '|H(0)|, |H(fs/2N)| teori', e, 1e-3, ...
    sprintf('%.3f / %.3f  (teori %.3f / %.3f)', ...
            abs(H(1)), abs(H(2)), 1/(1-a), 1/(1+a)));

ys = dsp_echo_loop(ones(100, 1), 1, 10);
e  = abs(ys(end) - (floor(99/10) + 1));
[gecen, toplam] = rapor(gecen, toplam, 'C5', 'a=1 -> y[100] = 10', e, 1e-12, ...
    sprintf('y[100] = %.1f', ys(end)));

fprintf('----------------------------------\n');
ok = (gecen == toplam);
if ok
    fprintf('Gecen: %d  |  Kalan: 0\nSONUC: 5/5 ELLE KONTROL GECTI\n\n', gecen);
else
    fprintf('Gecen: %d  |  Kalan: %d\nSONUC: ELLE KONTROL BASARISIZ\n\n', ...
            gecen, toplam - gecen);
end
end

function [gecen, toplam] = rapor(gecen, toplam, etiket, ad, hata, tolerans, ayrinti)
toplam = toplam + 1;
if hata <= tolerans
    gecen = gecen + 1;
    durum = '[GECTI]';
else
    durum = '[KALDI]';
end
fprintf('%s %s  %-28s %s\n', durum, etiket, ad, ayrinti);
end
```

### E.3.9 `tools/dsp_generate_demo_audio.m`

Giriş dosyası yoksa deterministik demo sinyali üretir.

```matlab
function x = dsp_generate_demo_audio(out_file)

  if nargin < 1 || isempty(out_file)
    out_file = fullfile('audio', 'clean_input.wav');
  end

  fs   = 16000;
  dur  = 2.0;
  Ntot = round(dur * fs);
  t0   = 0.15;
  bdur = 0.30;
  sig  = 0.07;
  f_lo = 150;
  f_hi = 3000;

  tb      = (0:round(bdur*fs)-1)' / fs;
  tau     = tb - bdur/2;
  env     = exp(-(tau / sig).^2);
  k_chirp = (f_hi - f_lo) / bdur;
  phase   = 2 * pi * (f_lo * tb + 0.5 * k_chirp * tb.^2);
  burst   = env .* sin(phase);

  i1 = round(t0 * fs) + 1;
  i2 = i1 + numel(burst) - 1;
  if i2 > Ntot
    error('dsp_generate_demo_audio: darbe 2 s penceresine sigmiyor.');
  end

  x = zeros(Ntot, 1);
  x(i1:i2) = burst;
  x = 0.85 * x / max(abs(x));

  out_dir = fileparts(out_file);
  if ~isempty(out_dir) && ~exist(out_dir, 'dir')
    mkdir(out_dir);
  end
  audiowrite(out_file, x, fs);
  fprintf('[BILGI] Demo giris sinyali olusturuldu: %s (%d Hz, mono, %.2f s)\n', ...
          out_file, fs, numel(x) / fs);
end
```

### E.3.10 `run.sh`

Hangi dizinden çağrılırsa çağrılsın projeyi çalıştırır (Linux).

```bash
#!/usr/bin/env bash
set -e

PROJE_DIZINI="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
cd "$PROJE_DIZINI"

echo "[run.sh] Çalışma dizini: $PROJE_DIZINI"
echo "[run.sh] Bitince Octave oturumu AÇIK kalır (--persist)."
echo "[run.sh] Kabuk komutlarına dönmek için: exit"
octave --persist src/main.m || exit 1
echo "[run.sh] Octave kapandı, kabuktasınız."
```

### E.3.11 `arayuz.sh`

Octave grafik arayüzünü proje kökünde açar (Linux).

```bash
#!/usr/bin/env bash
set -e

KOK="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

if ! command -v octave >/dev/null 2>&1; then
    echo "HATA: octave bulunamadi.  Kurulum: sudo apt install octave" >&2
    exit 1
fi

if [ "${1:-}" = "--kisayol" ]; then
    HEDEF_ADI="Octave - IIR Yanki Projesi"
    ICERIK="[Desktop Entry]
Type=Application
Name=$HEDEF_ADI
Comment=Proje klasorunde Octave grafik arayuzunu acar
Exec=bash \"$KOK/arayuz.sh\"
Path=$KOK
Icon=octave
Terminal=false
Categories=Education;"
    for d in "$HOME/Masaüstü" "$HOME/Desktop" "$HOME/.local/share/applications"; do
        [ -d "$d" ] || continue
        printf '%s\n' "$ICERIK" > "$d/octave-iir-yanki.desktop"
        chmod +x "$d/octave-iir-yanki.desktop"
        command -v gio >/dev/null 2>&1 && \
            gio set "$d/octave-iir-yanki.desktop" metadata::trusted true 2>/dev/null || true
        echo "[kisayol] $d/octave-iir-yanki.desktop"
    done
    command -v update-desktop-database >/dev/null 2>&1 && \
        update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
    echo "Bitti. Masaustundeki 'Octave - IIR Yanki Projesi' simgesine cift tiklayabilirsiniz."
    exit 0
fi

if [ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
    echo "HATA: grafik ortam yok (DISPLAY bos)." >&2
    echo "      Terminal surumu icin: octave --no-gui   (bkz. docs/octave-hizli-basvuru.md)" >&2
    exit 1
fi

echo "Octave arayuzu aciliyor... (proje kok dizini: $KOK)"
echo "Komut Penceresine (Command Window) sunu yazip Enter'a basin:  run('src/main.m')"
cd "$KOK"
exec octave --gui "$@"
```

### E.3.12 `.github/workflows/tests.yml`

GitHub Actions: her push'ta `main.m` + T1–T8 koşar.

```yaml
name: testler

on:
  push:
    branches: [ main ]
  pull_request:
  workflow_dispatch:

permissions:
  contents: read

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  octave:
    name: Octave + signal (ubuntu-latest)
    runs-on: ubuntu-latest

    steps:
      - name: Depoyu al
        uses: actions/checkout@v7

      - name: Octave ve grafik bagimliliklarini kur
        run: |
          sudo apt-get update -qq
          sudo apt-get install -y --no-install-recommends \
            octave octave-signal xvfb gnuplot-nox \
            fonts-freefont-otf fonts-dejavu-core
          octave --version | head -1

      - name: Ana betik (3 WAV + 3 PNG uretimi)
        run: xvfb-run -a octave --no-gui --quiet --eval "run('src/main.m')"

      - name: Testler (T1-T8)
        run: |
          set -o pipefail
          xvfb-run -a octave --no-gui --quiet \
            --eval "addpath('tests'); ok = run_tests(); exit(double(~ok));" \
            | tee testler.txt

      - name: Ozet (job summary)
        if: always()
        run: |
          {
            echo "### Test ozeti"
            echo '```'
            tail -n 20 testler.txt 2>/dev/null || echo "(test ciktisi yok)"
            echo '```'
          } >> "$GITHUB_STEP_SUMMARY"

      - name: Ciktilari sakla (WAV + PNG)
        if: always()
        uses: actions/upload-artifact@v7
        with:
          name: outputs-${{ github.run_number }}
          path: outputs/
          if-no-files-found: warn
          retention-days: 14
```

---

## E.4 Üretilen çıktılar

| Dosya | Boyut |
|---|---|
| `outputs/echo_stable_a0.6.wav` | 62.5 KB |
| `outputs/echo_unstable_a1.1_clipped.wav` | 62.5 KB |
| `outputs/echo_unstable_a1.1_normalized.wav` | 62.5 KB |
| `outputs/stability_comparison_2d.png` | 243.6 KB |
| `outputs/hz_surface_3d.png` | 333.1 KB |
| `outputs/stability_map.png` | 205.1 KB |
| `audio/clean_input.wav` | 62.5 KB |

Grafikler raporda (Şekil 1–3) tam boyutta yer alır.

---

## E.5 Konsol çıktıları (birebir)

`src/main.m`:

```
Giris dosyasi : <proje-koku>/audio/clean_input.wav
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

[KAYIT] <proje-koku>/outputs/stability_comparison_2d.png
[KAYIT] <proje-koku>/outputs/hz_surface_3d.png
[KAYIT] <proje-koku>/outputs/stability_map.png

--- Uretilen dosyalar (outputs/) ---
  echo_stable_a0.6.wav                                     62.5 KB
  echo_unstable_a1.1_clipped.wav                           62.5 KB
  echo_unstable_a1.1_normalized.wav                        62.5 KB
  stability_comparison_2d.png                             243.7 KB
  hz_surface_3d.png                                       331.9 KB
  stability_map.png                                       205.4 KB

Tamamlandi.
```

`tests/run_tests.m`:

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

ans = 1
```

`tools/kontrol_elle.m`:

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

ans = 1
```

---

## E.6 MATLAB uyumluluğu

Kod iki ortamda da aynı dosyalarla çalışır. `src/main.m` başındaki
`if exist('OCTAVE_VERSION','builtin'); pkg load signal; end` bloğu MATLAB'de
atlanır; MATLAB'de ek toolbox gerekmez. `signal` paketinin sağladığı
`freqz` yoksa `tools/kontrol_elle.m` aynı büyüklüğü tanımdan hesaplar
($\left|H\right| = 1/\left|1 - a e^{-j\omega N}\right|$), `viridis` yoksa
renk haritası `jet`'e düşer. Tüm `.m` dosyaları saf ASCII ve LF satır
sonludur.

