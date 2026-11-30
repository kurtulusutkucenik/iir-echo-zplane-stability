function fig = plot_stability_map(N, out_png)
%PLOT_STABILITY_MAP  |a| taramasi ile kararlilik sinirini gosterir.
%   Panel 1: kutup yaricapi sapmasi [ppm] | Panel 2: a^n (log) | Panel 3: kutup halkalari

  if nargin < 1 || isempty(N)
    N = 4000;
  end
  if nargin < 2
    out_png = '';
  end

  a_sweep = linspace(0.05, 1.30, 250);   % taranan kazanc
  N_vis   = 12;                          % panel 3 icin temsili gecikme

  fig = figure('Visible', 'off', 'Color', 'w', 'Position', [60 120 1040 380]);
  set(fig, 'Name', 'Kararlilik Haritasi', 'NumberTitle', 'off');

  % --- Panel 1: |a|^(1/N) - 1, a = 1'de sifir gecisi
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

  % --- Panel 2: n. yanki tepe genligi (teori)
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

  % --- Panel 3: temsili N icin kutup halkalari (+ yakinlastirma)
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

  % halkalar arasindaki ~%1'lik fark: yakinlastirma penceresi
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
