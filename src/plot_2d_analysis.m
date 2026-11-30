function fig = plot_2d_analysis(x, fs, y_stable, y_unstable, a_stable, a_unstable, out_png)
%PLOT_2D_ANALYSIS  Kararlı / kararsız IIR yankı sistemini 3x2 gridde karşılaştırır.
%
%   fig = plot_2d_analysis(x, fs, y_stable, y_unstable, a_stable, a_unstable, out_png)
%
%   Satır 1 : Z-düzlemi kutup-sıfır diyagramı (temsili N_vis = 12)
%   Satır 2 : Zaman domeni dalga şekli (x gri, yankılı y ön planda)
%   Satır 3 : Tek taraflı FFT genlik spektrumu (0-4000 Hz) + tarak detayı
%
%   Girişler:
%     x, fs                : giriş sinyali ve örnekleme frekansı [Hz]
%     y_stable, y_unstable : a_stable ve a_unstable için sistem çıkışları
%     a_stable, a_unstable : yankı kazanç katsayıları
%     out_png              : kaydedilecek PNG dosyasının tam yolu
%
%   Çıkış:
%     fig : oluşturulan figure handle'ı
%
%   Not: N = 4000 gibi büyük gecikmelerde kutuplar birim çember üzerinde
%        üst üste binip düz bir halka oluşturduğu için görselleştirmede
%        temsili N_vis = 12 kullanılır (başlıkta belirtilir).

  if nargin < 7
    error('plot_2d_analysis: 7 giriş argümanı gerekli (x, fs, y_stable, y_unstable, a_stable, a_unstable, out_png).');
  end

  N_vis = 12;        % temsili (görselleştirme) gecikme
  f_max = 4000;      % spektrum gösterim üst sınırı [Hz]

  x  = x(:);
  y1 = y_stable(:);
  y2 = y_unstable(:);

  L = numel(x);
  t = (0:L-1)' / fs;

  fig = figure('Visible', 'off', 'Color', 'w', 'Position', [60 40 1240 940]);
  set(fig, 'Name', 'IIR Yanki Sistemi - Kararlilik Karsilastirmasi', ...
           'NumberTitle', 'off');

  %% ---------- Satır 1: Z-düzlemi kutup-sıfır diyagramı ----------
  a_vec = [a_stable, a_unstable];
  for k = 1:2
    subplot(3, 2, k);
    draw_pole_zero(a_vec(k), N_vis);
    if a_vec(k) < 1
      durum = 'KARARLI';
    else
      durum = 'KARARSIZ';
    end
    title(sprintf('%s: a = %.1f  (Temsili N = %d)', durum, a_vec(k), N_vis));
  end

  %% ---------- Satır 2-3: zaman ve frekans domeni ----------
  y_all = {y1, y2};
  colors = {[0.00 0.35 0.85], [0.85 0.10 0.10]};

  for k = 1:2
    yy    = y_all{k};
    color = colors{k};
    a     = a_vec(k);

    % --- Satır 2: zaman domeni ---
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

    % --- Satır 3: frekans domeni ---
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

    % --- Tarak filtrenin görülebilmesi için yakınlaştırma penceresi ---
    % (frekans çözünürlüğü fs/L olduğundan 0-4000 Hz'de dişler seçilemez;
    %  girişin en güçlü bileşeni etrafında +/-50 Hz'lik detay çizilir)
    idx = find(band & (f > 50));
    [~, im] = max(Px(idx));
    f_peak = f(idx(im));
    f_lo = max(0, f_peak - 50);
    f_hi = f_peak + 50;

    p = get(gca, 'Position');
    ax_in = axes('Position', [p(1) + 0.07*p(3), p(2) + 0.22*p(4), ...
                              0.36*p(3), 0.38*p(4)]); %#ok<NASGU>
    zoom_x = (f >= f_lo) & (f <= f_hi);
    seg_x  = Px(zoom_x);
    seg_y  = Py(zoom_x);
    % Yerel maksimuma göre normalize: tarak dişlerinin derinliği görünür olur
    plot(f(zoom_x), seg_x / max(seg_x), 'Color', [0.65 0.65 0.65], ...
         'LineWidth', 1.0);
    hold on;
    plot(f(zoom_x), seg_y / max(seg_y), 'Color', color, 'LineWidth', 1.3);
    grid on;
    box on;
    set(gca, 'FontSize', 7);
    xlim([f_lo f_hi]);
    ylim([0 1.15]);
    ylabel('Normalize');
    title(sprintf('Tarak detayi: %.0f-%.0f Hz', f_lo, f_hi));
  end

  %% ---------- kaydet ----------
  if nargin >= 7 && ~isempty(out_png)
    print(fig, out_png, '-dpng', '-r300');
  end
end

%% ===================== yerel yardımcı fonksiyonlar =====================

function draw_pole_zero(a, N_vis)
%DRAW_POLE_ZERO  Birim çemberi, kutupları ve orijindeki katlı sıfırları çizer.
%
%   H(z) = 1 / (1 - a*z^(-N)) = z^N / (z^N - a)
%   -> N adet katlı sıfır z = 0'da, kutuplar z_k = a^(1/N)*exp(j*2*pi*k/N)

  theta = linspace(0, 2*pi, 400);
  plot(cos(theta), sin(theta), 'k--', 'LineWidth', 1.0);   % birim çember
  hold on;

  % Orijindeki N adet katlı sıfır (tek işaretleyici ile gösterilir)
  plot(0, 0, 'o', 'MarkerSize', 9, 'LineWidth', 1.6, ...
       'MarkerEdgeColor', [0.00 0.55 0.00]);

  % Kutuplar: roots([1, 0...0, -a])
  a_vec  = [1, zeros(1, N_vis - 1), -a];
  poles  = roots(a_vec);
  plot(real(poles), imag(poles), 'x', 'MarkerSize', 10, 'LineWidth', 2.0, ...
       'Color', [0.85 0.10 0.10]);

  % Kutup yarıçapı bilgisi (eksen içinde, sol üst köşe)
  r_pole = abs(a)^(1/N_vis);
  text(-1.26, 1.24, sprintf('|z_k| = |a|^{1/N} = %.4f', r_pole), ...
       'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', ...
       'FontSize', 8);

  axis([-1.3 1.3 -1.3 1.3]);
  axis square;
  grid on;
  xlabel('Re\{z\}');
  ylabel('Im\{z\}');
  lg = legend({'Birim cember', 'Sifirlar (orijin, N katli)', 'Kutuplar'}, ...
              'Orientation', 'horizontal', 'Location', 'southoutside');
  set(lg, 'FontSize', 6.5);
end

function [f, P1] = one_sided_spectrum(y, fs)
%ONE_SIDED_SPECTRUM  Tek taraflı genlik spektrumu (MATLAB/Octave uyumlu).
  y = y(:);
  L = numel(y);
  Y = fft(y);
  P2 = abs(Y) / L;
  n_half = floor(L/2) + 1;
  P1 = P2(1:n_half);
  if n_half > 2
    P1(2:end-1) = 2 * P1(2:end-1);   % tek taraflı spektrum ölçeklemesi
  end
  f = fs * (0:n_half-1)' / L;
end
