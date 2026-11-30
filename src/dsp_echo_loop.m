function y = dsp_echo_loop(x, a, N)
%DSP_ECHO_LOOP  y[n] = x[n] + a*y[n-N]  (acik dongu ile hesaplama)
%
%   y = dsp_echo_loop(x, a, N)      ->      H(z) = 1 / (1 - a*z^(-N))
%   x : giris vektoru   a : yanki kazanci   N : gecikme (ornek sayisi)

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
