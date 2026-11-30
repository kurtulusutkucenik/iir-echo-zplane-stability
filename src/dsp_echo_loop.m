function y = dsp_echo_loop(x, a, N)
%DSP_ECHO_LOOP  IIR yankı sistemini açık for döngüsü ile hesaplar.
%
%   y = dsp_echo_loop(x, a, N)
%
%   Fark denklemi:
%       y[n] = x[n] + a * y[n - N]        (N: örnek cinsinden gecikme)
%
%   Transfer fonksiyonu:
%       H(z) = 1 / (1 - a * z^(-N))
%
%   Girişler:
%     x : giriş sinyali (vektör, sütun vektörüne çevrilir)
%     a : yankı kazancı (|a| < 1 kararlı, |a| >= 1 kararsız)
%     N : gecikme (pozitif tam sayı, örnek sayısı)
%
%   Çıkış:
%     y : giriş ile aynı uzunlukta çıkış sinyali (sütun vektörü)
%
%   Not: filter(1, [1, zeros(1, N-1), -a], x) ile aynı sonucu verir;
%        fark yalnızca kayan nokta yuvarlama hatası mertebesindedir.

  if nargin < 3
    error('dsp_echo_loop: x, a ve N olmak üzere 3 giriş argümanı gerekli.');
  end

  if ~isvector(x)
    error('dsp_echo_loop: x bir vektör olmalı.');
  end

  if ~isscalar(a) || ~isreal(a)
    error('dsp_echo_loop: a gerçek bir skaler olmalı.');
  end

  if ~isscalar(N) || N < 1 || fix(N) ~= N
    error('dsp_echo_loop: N pozitif tam sayı olmalı.');
  end

  x = x(:);                 % sütun vektörü
  L = numel(x);
  y = zeros(L, 1);

  % Açık fark denklemi: y[n] = x[n] + a*y[n-N]
  for n = 1:L
    if n - N >= 1
      y(n) = x(n) + a * y(n - N);
    else
      y(n) = x(n);          % gecikme henüz dolmadı (y[n-N] = 0)
    end
  end
end
