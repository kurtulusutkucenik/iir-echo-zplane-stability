function cfg = dsp_default_config()
%DSP_DEFAULT_CONFIG  Projenin tum ayarlanabilir parametreleri (tek nokta).
%
%   cfg = dsp_default_config();
%
%   Parametre degistirmek icin yalnizca bu dosyayi duzenlemek yeterlidir;
%   main.m, grafikler ve testler bu degerleri buradan okur.
%
%   cfg.delay_sec   : yanki gecikmesi [s]        (N = delay_sec * fs)
%   cfg.a_stable    : kararli ornek kazanc       (|a| < 1)
%   cfg.a_unstable  : kararsiz ornek kazanc      (|a| >= 1)
%   cfg.peak_limit  : WAV'a yazmadan once izin verilen tepe genlik
%   cfg.fs_expected : giris dosyasindan beklenen ornekleme frekansi [Hz]

  cfg.delay_sec   = 0.25;    % 250 ms
  cfg.a_stable    = 0.6;
  cfg.a_unstable  = 1.1;
  cfg.peak_limit  = 0.99;
  cfg.fs_expected = 16000;
end
