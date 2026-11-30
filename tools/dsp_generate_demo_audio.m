function x = dsp_generate_demo_audio(out_file)
%DSP_GENERATE_DEMO_AUDIO  Proje için 16 kHz / mono / 2 s demo giriş sinyali üretir.
%
%   x = dsp_generate_demo_audio(out_file)
%
%   Giriş dosyası (audio/clean_input.wav) hazır değilse main.m bu fonksiyonu
%   çağırarak deterministik bir test sinyali oluşturur. Sinyal, sistemin
%   davranışını en net gösteren biçimde tasarlanmıştır:
%
%     * 0.30 s uzunluğunda, Gauss zarflı lineer chirp darbesi (150 -> 3000 Hz)
%       -> zaman domeninde 250 ms arayla beliren yankı kopyaları tek tek
%          seçilebilir (kararlı: sönümlenen, kararsız: büyüyen paketler)
%       -> spektrumu düz ve dalgasız olduğu için tarak filtre (comb filter)
%          dişleri frekans domeninde bozulmadan görünür
%
%   Çıkış dosyası yoksa oluşturur; tepe genliği 0.85'e ölçeklenir.

  if nargin < 1 || isempty(out_file)
    out_file = fullfile('audio', 'clean_input.wav');
  end

  fs   = 16000;
  dur  = 2.0;
  Ntot = round(dur * fs);
  t0   = 0.15;        % darbenin başlangıcı [s]
  bdur = 0.30;        % darbe süresi [s]
  sig  = 0.07;        % Gauss zarf standart sapması [s]
  f_lo = 150;         % chirp başlangıç frekansı [Hz]
  f_hi = 3000;        % chirp bitiş frekansı [Hz]

  tb = (0:round(bdur*fs)-1)' / fs;                 % darbe zaman ekseni
  tau = tb - bdur/2;                               % darbe merkezine göre
  env = exp(-(tau / sig).^2);                      % Gauss zarfı
  k_chirp = (f_hi - f_lo) / bdur;
  phase = 2 * pi * (f_lo * tb + 0.5 * k_chirp * tb.^2);
  burst = env .* sin(phase);

  % Darbe yerleştir
  i1 = round(t0 * fs) + 1;
  i2 = i1 + numel(burst) - 1;
  if i2 > Ntot
    error('dsp_generate_demo_audio: darbe 2 s penceresine sığmıyor.');
  end

  x = zeros(Ntot, 1);
  x(i1:i2) = x(i1:i2) + burst;

  % Güvenli tepe seviyesi (0.85)
  x = 0.85 * x / max(abs(x));

  % yaz
  out_dir = fileparts(out_file);
  if ~isempty(out_dir) && ~exist(out_dir, 'dir')
    mkdir(out_dir);
  end
  audiowrite(out_file, x, fs);
  fprintf('[BILGI] Demo giris sinyali olusturuldu: %s (%d Hz, mono, %.2f s)\n', ...
          out_file, fs, numel(x) / fs);
end
