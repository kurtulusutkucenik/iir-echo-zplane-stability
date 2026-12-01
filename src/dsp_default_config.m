function cfg = dsp_default_config()

  cfg.delay_sec   = 0.25;
  cfg.a_stable    = 0.6;
  cfg.a_unstable  = 1.1;
  cfg.peak_limit  = 0.99;
  cfg.fs_expected = 16000;
end
