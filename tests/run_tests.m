function ok = run_tests()
%RUN_TESTS  Projenin otomatik dogrulama testleri (MATLAB / GNU Octave).
%
%   Kullanim (proje kokunden):
%       octave --eval "addpath('tests'); run_tests"
%   veya herhangi bir dizinden:
%       octave --eval "run('/tam/yol/tests/run_tests.m')"
%
%   Cikti: her test icin [GECTI] / [KALDI]; donus degeri ok = (tum testler gecti).

  root = fileparts(fileparts(mfilename('fullpath')));
  addpath(fullfile(root, 'src'));
  addpath(fullfile(root, 'tools'));
  if exist('OCTAVE_VERSION', 'builtin')
    pkg load signal;
  end

  n_ok    = 0;
  n_kalan = 0;

  try
    rng(7);
  catch
    rand('seed', 7); randn('seed', 7);
  end

  fprintf('\n=== IIR Yanki Sistemi - Testler ===\n');

  % ---- T1: acik dongu cikisi, filter() ile ayni sonucu vermeli ----
  x  = randn(2000, 1);
  e1 = 0;
  for a = [0.6 1.1]
    N  = 10;
    e1 = max(e1, max(abs(dsp_echo_loop(x, a, N) - ...
                       filter(1, [1, zeros(1, N-1), -a], x))));
  end
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T1  dsp_echo_loop == filter', ...
                          e1 < 1e-12, sprintf('max fark = %.3e', e1));

  % ---- T2: N = 1 ozel durumu  y[n] = x[n] + a*y[n-1] ----
  a  = 0.7;
  e2 = max(abs(dsp_echo_loop(x, a, 1) - filter(1, [1 -a], x)));
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T2  N = 1 (tek ornek gecikme)', ...
                          e2 < 1e-12, sprintf('max fark = %.3e', e2));

  % ---- T3: kutuplarin yaricapi |a|^(1/N) olmali ----
  N  = 12;
  e3 = 0;
  for a = [0.6 1.1]
    p  = roots([1, zeros(1, N-1), -a]);
    e3 = max(e3, max(abs(abs(p) - abs(a)^(1/N))));
  end
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T3  kutup yaricapi = |a|^(1/N)', ...
                          e3 < 1e-12, sprintf('max hata = %.3e', e3));

  % ---- T4: kararlilik siniri ----
  p_s = roots([1, zeros(1, N-1), -0.6]);
  p_u = roots([1, zeros(1, N-1), -1.1]);
  kosul = all(abs(p_s) < 1) && all(abs(p_u) > 1);
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T4  a<1 kararli / a>1 kararsiz', ...
                          kosul, sprintf('max|p|: %.4f / %.4f', ...
                          max(abs(p_s)), max(abs(p_u))));

  % ---- T5: hatali girisler yakalanmali ----
  e5 = 0;
  try
    dsp_echo_loop(x, 0.6);                               % eksik arguman
  catch
    e5 = e5 + 1;
  end
  try
    dsp_echo_loop(x, 0.6, 0);                            % N = 0
  catch
    e5 = e5 + 1;
  end
  try
    dsp_echo_loop(x, 0.6, 2.5);                          % N tam sayi degil
  catch
    e5 = e5 + 1;
  end
  try
    dsp_echo_loop(x, 1i, 10);                            % a karmasik
  catch
    e5 = e5 + 1;
  end
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T5  hatali girisler hata veriyor', ...
                          e5 == 4, sprintf('%d/4 durum yakalandi', e5));

  % ---- T6: uretilen WAV ciktilari ----
  wavs = {'echo_stable_a0.6.wav', 'echo_unstable_a1.1_clipped.wav', ...
          'echo_unstable_a1.1_normalized.wav'};
  e6 = 0;
  for k = 1:numel(wavs)
    f = fullfile(root, 'outputs', wavs{k});
    if ~exist(f, 'file')
      e6 = -1;
      break;
    end
    [y, fs] = audioread(f);
    e6 = max([e6, abs(fs - 16000), double(numel(y) ~= 32000), ...
              double(max(abs(y)) > 1.0)]);
  end
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T6  3 WAV ciktisi (16 kHz, 2 s)', ...
                          e6 == 0, yorum(e6, ' -> once main.m calistirin'));

  % ---- T7: uretilen PNG figurleri ----
  pngs = {'stability_comparison_2d.png', 'hz_surface_3d.png', ...
          'stability_map.png'};
  e7 = 0;
  for k = 1:numel(pngs)
    d = dir(fullfile(root, 'outputs', pngs{k}));
    if isempty(d)
      e7 = -1;
      break;
    end
    e7 = max(e7, double(d(1).bytes < 30000));
  end
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T7  3 PNG figuru (> 30 KB)', ...
                          e7 == 0, yorum(e7, ' -> once main.m calistirin'));

  % ---- T8: tek ayar noktasi (config) tutarli mi ----
  cfg   = dsp_default_config();
  N_cfg = round(cfg.delay_sec * cfg.fs_expected);
  kosul = isstruct(cfg) && cfg.a_stable < 1 && cfg.a_unstable >= 1 && ...
          cfg.delay_sec > 0 && cfg.peak_limit <= 1 && N_cfg > 0;
  [n_ok, n_kalan] = rapor(n_ok, n_kalan, 'T8  dsp_default_config tutarli', ...
                          kosul, sprintf('N = %d, a = %.1f / %.1f', N_cfg, ...
                          cfg.a_stable, cfg.a_unstable));

  % ---- ozet ----
  fprintf('----------------------------------\n');
  fprintf('Gecen: %d  |  Kalan: %d\n', n_ok, n_kalan);
  ok = (n_kalan == 0);
  if ok
    fprintf('SONUC: TUM TESTLER GECTI\n\n');
  else
    fprintf('SONUC: BASARISIZ TEST VAR\n\n');
  end
end

% ---------------------------------------------------------------- helpers
function [n_ok, n_kalan] = rapor(n_ok, n_kalan, ad, kosul, ek)
  if kosul
    n_ok = n_ok + 1;
    fprintf('[GECTI] %-38s %s\n', ad, ek);
  else
    n_kalan = n_kalan + 1;
    fprintf('[KALDI] %-38s %s\n', ad, ek);
  end
end

function s = yorum(kod, ipucu)
  if kod == 0
    s = 'tamam';
  else
    s = ipucu;
  end
end
