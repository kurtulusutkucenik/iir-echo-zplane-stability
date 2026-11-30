function cfg = dsp_default_config()
%DSP_DEFAULT_CONFIG  Tum ayarlanabilir parametreler (tek nokta).
%   delay_sec [s] (N = delay_sec*fs) | a_stable < 1 | a_unstable >= 1
%   peak_limit: WAV tepe siniri | fs_expected: beklenen ornekleme frekansi [Hz]

  cfg.delay_sec   = 0.25;
  cfg.a_stable    = 0.6;
  cfg.a_unstable  = 1.1;
  cfg.peak_limit  = 0.99;
  cfg.fs_expected = 16000;
end
