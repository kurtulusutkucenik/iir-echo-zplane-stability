function fig = plot_3d_surface(a_list, out_png)
%PLOT_3D_SURFACE  Z-duzleminde |H(z)| = |1/(1 - a*z^-N)| yuzeyini cizer.
%   Kutuplardaki zirveler 8 ile kirpilir; birim cember uzerindeki |H(e^jw)|
%   kalin turuncu cizgi olarak eklenir.

  if nargin < 1 || isempty(a_list)
    a_list = [0.6 1.1];
  end
  if nargin < 2
    out_png = '';
  end

  N_vis   = 10;     % temsili gecikme
  z_limit = 1.35;   % gosterim araligi
  h_cap   = 8;      % zirve kirpma siniri
  n_grid  = 161;    % izgara cozunurlugu

  v = linspace(-z_limit, z_limit, n_grid);
  [X, Y] = meshgrid(v, v);
  Z = X + 1i * Y;

  theta  = linspace(0, 2*pi, 360);
  z_circ = exp(1i * theta);

  n_a = numel(a_list);
  fig = figure('Visible', 'off', 'Color', 'w', 'Position', [60 80 1040 470]);
  set(fig, 'Name', 'IIR Yanki Sistemi - |H(z)| Yuzeyi', 'NumberTitle', 'off');

  try
    cmap = viridis(256);            % Octave 9.x'te parula yok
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
