function fig = plot_stability_map(N, out_png)
%PLOT_STABILITY_MAP  |a| taramasi ile kararlilik sinirini gosterir.
%
%   fig = plot_stability_map(N, out_png)
%
%   Panel 1: kutup yaricapi sapmasi (|a|^(1/N) - 1) [ppm] -> a = 1'de sifir gecisi
%   Panel 2: n. yanki tepe genligi (teori) a^n, log olcekte
%   Panel 3: temsili N = 12 icin kutup halkalari (a = 0.6 / 1.0 / 1.1)
%
%   N verilmezse 4000 (250 ms @ 16 kHz) kullanilir.

  if nargin < 1 || isempty(N)
    N = 4000;
  end
  if nargin < 2
    out_png = '';
  end

  a_sweep = linspace(0.05, 1.30, 250);   % taranan kazanc degerleri
  N_vis   = 12;                          % panel 3 icin temsili gecikme

  fig = figure('Visible', 'off', 'Color', 'w', 'Position', [60 120 1320 400]);
  set(fig, 'Name', 'Kararlilik Haritasi', 'NumberTitle', 'off');

  %% Panel 1: kutup yaricapi - birim cembere uzaklik
  subplot(1, 3, 1);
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
  xlabel('|a|');
  ylabel('|a|^{1/N} - 1   [ppm]');
  title(sprintf('Kutup yaricapi sapmasi (N = %d)', N));
  text(1.03, 0.82*yl(2), 'a = 1', ...
       'Color', [0.85 0.10 0.10], 'FontSize', 8, 'Rotation', 90, ...
       'VerticalAlignment', 'middle');

  %% Panel 2: yanki tepe genligi (teori): a^n
  subplot(1, 3, 2);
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
  xlim([0 n_echo(end)]);
  ylim([0.25 3.0]);
  xlabel('yanki indeksi  n');
  ylabel('teorik tepe genligi  a^n');
  title('Yanki genligi: sonumlu / marjinal / buyuyen');
  legend(arrayfun(@(v) sprintf('a = %.2f', v), a_demo, 'UniformOutput', false), ...
         'Location', 'east');

  %% Panel 3: temsili N = 12 icin kutup halkalari
  subplot(1, 3, 3);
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
  xlabel('Re\{z\}');
  ylabel('Im\{z\}');
  title(sprintf('Kutup halkalari (temsili N = %d)', N_vis));
  legend(h, arrayfun(@(v) sprintf('a = %.1f (r = %.4f)', v, v^(1/N_vis)), ...
         a_halka, 'UniformOutput', false), ...
         'Location', 'southoutside', 'Orientation', 'horizontal');

  % Halkalar arasindaki ~%1'lik farki gostermek icin yakinlastirma penceresi
  p  = get(gca, 'Position');
  ax_in = axes('Position', [p(1) + 0.34*p(3), p(2) + 0.12*p(4), ...
                            0.44*p(3), 0.42*p(4)], 'Color', 'w'); %#ok<NASGU>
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
  set(gca, 'FontSize', 6, 'XTick', [0.67 0.70 0.72], ...
           'YTick', [0.67 0.70 0.72]);
  t = title('yakinlastirma:  r = 0.9583 / 1.0000 / 1.0080', 'FontSize', 6.5);
  set(t, 'BackgroundColor', 'w');

  %% kaydet
  if ~isempty(out_png)
    print(fig, out_png, '-dpng', '-r300');
  end
end
