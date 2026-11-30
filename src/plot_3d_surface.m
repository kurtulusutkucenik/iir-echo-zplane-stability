function fig = plot_3d_surface(a_list, out_png)
%PLOT_3D_SURFACE  Kompleks Z-düzlemi üzerinde |H(z)| genlik yüzeyini çizer.
%
%   fig = plot_3d_surface(a_list, out_png)
%
%   Her kazanç değeri için:
%     * Z = X + j*Y ızgarasında |H(z)| = |1 / (1 - a*z^(-N_vis))| yüzeyi
%     * Birim çember |z| = 1 üzerindeki |H(e^(jw))| eğrisi kalın çizgi olarak
%     * Sonsuz zirveler görsel olarak 8 ile sınırlandırılır
%
%   Girişler:
%     a_list : incelenecek yankı kazançları, ör. [0.6 1.1]
%     out_png: kaydedilecek PNG dosyasının tam yolu
%
%   Çıkış:
%     fig : oluşturulan figure handle'ı

  if nargin < 1 || isempty(a_list)
    a_list = [0.6 1.1];
  end
  if nargin < 2
    out_png = '';
  end

  N_vis   = 10;        % temsili gecikme (görselleştirme)
  z_limit = 1.35;      % Z-düzlemi gösterim aralığı
  h_cap   = 8;         % zirve kırpma sınırı
  n_grid  = 161;       % ızgara çözünürlüğü

  v = linspace(-z_limit, z_limit, n_grid);
  [X, Y] = meshgrid(v, v);
  Z = X + 1i * Y;

  theta = linspace(0, 2*pi, 360);
  z_circ = exp(1i * theta);

  n_a = numel(a_list);
  fig = figure('Visible', 'off', 'Color', 'w', 'Position', [60 80 1320 560]);
  set(fig, 'Name', 'IIR Yanki Sistemi - |H(z)| Yuzeyi', 'NumberTitle', 'off');

  % Renk haritası: Octave 9.x'te parula yok; viridis her iki ortamda da var
  try
    cmap = viridis(256);
  catch
    cmap = jet(256);
  end

  for k = 1:n_a
    a = a_list(k);

    % --- Yüzey ---
    H_mag = abs(1 ./ (1 - a * (Z .^ (-N_vis))));
    H_mag(H_mag > h_cap) = h_cap;      % sonsuz zirveleri sınırla

    subplot(1, n_a, k);
    colormap(cmap);
    surf(X, Y, H_mag, 'EdgeColor', 'none');
    hold on;
    shading interp;

    % --- Birim çember üzerindeki |H(e^jw)| eğrisi ---
    H_circ = abs(1 ./ (1 - a * (z_circ .^ (-N_vis))));
    H_circ(H_circ > h_cap) = h_cap;    % yüzeyin üstünde taşmasın
    plot3(real(z_circ), imag(z_circ), H_circ, 'LineWidth', 3.0, ...
          'Color', [1.00 0.35 0.00]);
    plot3(real(z_circ), imag(z_circ), zeros(size(z_circ)), 'k-', ...
          'LineWidth', 1.5);           % tabandaki birim çember izdüşümü

    % --- süsleme ---
    xlim([-z_limit z_limit]);
    ylim([-z_limit z_limit]);
    zlim([0 h_cap + 0.6]);
    set(gca, 'CLim', [0 h_cap]);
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
    title(sprintf('%s: a = %.1f, N_{vis} = %d', durum, a, N_vis));
    colorbar;
  end

  % --- kaydet ---
  if ~isempty(out_png)
    print(fig, out_png, '-dpng', '-r300');
  end
end
