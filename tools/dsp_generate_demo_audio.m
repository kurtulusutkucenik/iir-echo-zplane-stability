function x = dsp_generate_demo_audio(out_file)
%DSP_GENERATE_DEMO_AUDIO  Demo giris sinyali uretir (16 kHz, mono, 2 s).
%
%   x = dsp_generate_demo_audio(out_file)
%
%   150 -> 3000 Hz Gauss zarfli chirp darbesi: yanki kopyalari zaman
%   domeninde tek tek secilebilir, spektrumu duz oldugu icin tarak filtre
%   disleri frekans domeninde bozulmadan gorunur.

  if nargin < 1 || isempty(out_file)
    out_file = fullfile('audio', 'clean_input.wav');
  end

  fs   = 16000;
  dur  = 2.0;
  Ntot = round(dur * fs);
  t0   = 0.15;   % darbe baslangici [s]
  bdur = 0.30;   % darbe suresi [s]
  sig  = 0.07;   % Gauss zarf standart sapmasi [s]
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
