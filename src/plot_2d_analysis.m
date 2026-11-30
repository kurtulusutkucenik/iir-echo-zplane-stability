function fig = plot_2d_analysis(x, fs, y_stable, y_unstable, a_stable, a_unstable, out_png)
%PLOT_2D_ANALYSIS  Kararli / kararsiz yanki sistemini 3x2 duzende karsilastirir.
%   Satir 1: kutup-sifir | Satir 2: zaman domini | Satir 3: FFT + tarak detayi

  if nargin < 7
    error('plot_2d_analysis: 7 giris argumani gerekli.');
  end

  N_vis = 12;      % gorsellestirme icin temsili gecikme
  f_max = 4000;    % spektrum ust siniri [Hz]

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

    % tarak disleri tum bantta secilemedigi icin en guclu bilesen cevresinde
    % +/-50 Hz'lik, yerel maksimuma gore normalize edilmis detay penceresi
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
%DRAW_POLE_ZERO  Birim cember, kutuplar ve orijindeki N katli sifirlar.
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
%ONE_SIDED_SPECTRUM  Tek tarafli genlik spektrumu.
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
