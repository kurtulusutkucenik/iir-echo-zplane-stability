%% IIR Yanki Sistemi - Z-Duzlemi Kararlilik Analizi
%  y[n] = x[n] + a*y[n-N]        H(z) = 1 / (1 - a*z^(-N))
%  |a| < 1 -> kararli            |a| >= 1 -> kararsiz
%
%  Octave : octave --persist src/main.m
%  MATLAB : run('src/main.m')

if exist('OCTAVE_VERSION', 'builtin')
    pkg load signal;
end
clear; close all; clc;

%% 0) Yollar
src_dir  = fileparts(mfilename('fullpath'));
root_dir = fileparts(src_dir);
addpath(src_dir);
addpath(fullfile(root_dir, 'tools'));

audio_file = fullfile(root_dir, 'audio', 'clean_input.wav');
out_dir    = fullfile(root_dir, 'outputs');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end

%% 1) Giris sinyali
if ~exist(audio_file, 'file')
    fprintf('[BILGI] %s bulunamadi -> demo sinyal uretiliyor.\n', audio_file);
    dsp_generate_demo_audio(audio_file);
end

[x, fs] = audioread(audio_file);
if size(x, 2) > 1
    x = mean(x, 2);        % stereo -> mono
end
x = x(:);

fprintf('Giris dosyasi : %s\n', audio_file);
fprintf('fs = %d Hz, sure = %.3f s, ornek sayisi = %d, tepe = %.3f\n\n', ...
        fs, numel(x)/fs, numel(x), max(abs(x)));

%% 2) Sistem parametreleri (tek ayar noktasi: src/dsp_default_config.m)
cfg        = dsp_default_config();
delay_sec  = cfg.delay_sec;
a_stable   = cfg.a_stable;
a_unstable = cfg.a_unstable;
N          = round(delay_sec * fs);

if fs ~= cfg.fs_expected
    fprintf('[UYARI] Giris %d Hz, beklenen %d Hz; N = %d ornege gore hesaplandi.\n', ...
            fs, cfg.fs_expected, N);
end

fprintf('Gecikme = %.3f s -> N = %d ornek\n', delay_sec, N);
fprintf('a_stable = %.1f,  a_unstable = %.1f\n\n', a_stable, a_unstable);

%% 3) Simulasyon ve dogrulama (for dongusu vs. filter)
a_vec_stable   = [1, zeros(1, N-1), -a_stable];
a_vec_unstable = [1, zeros(1, N-1), -a_unstable];

y_loop_s     = dsp_echo_loop(x, a_stable, N);
y_filter_s   = filter(1, a_vec_stable, x);
err_stable   = max(abs(y_loop_s - y_filter_s));

y_loop_u     = dsp_echo_loop(x, a_unstable, N);
y_filter_u   = filter(1, a_vec_unstable, x);
err_unstable = max(abs(y_loop_u - y_filter_u));

fprintf('--- Dogrulama: dsp_echo_loop() vs. filter() ---\n');
fprintf('a = %.1f : max|y_loop - y_filter| = %.3e\n', a_stable,   err_stable);
fprintf('a = %.1f : max|y_loop - y_filter| = %.3e\n', a_unstable, err_unstable);
if (err_stable < 1e-9) && (err_unstable < 1e-9)
    dogrulama = 'EVET (fark yuvarlama hatasi mertebesinde)';
else
    dogrulama = 'HAYIR (fark beklenenden buyuk!)';
end
fprintf('Sonuclar birbirini tutuyor mu? %s\n\n', dogrulama);

%% 4) Ses cikislari
y_out_s = y_loop_s;
peak_s  = max(abs(y_out_s));
if peak_s > cfg.peak_limit
    y_out_s = cfg.peak_limit * y_out_s / peak_s;
end
file_s = fullfile(out_dir, sprintf('echo_stable_a%.1f.wav', a_stable));
audiowrite(file_s, y_out_s, fs);

y_clip    = max(min(y_loop_u, 1), -1);      % tasma kirpilir
file_clip = fullfile(out_dir, ...
                     sprintf('echo_unstable_a%.1f_clipped.wav', a_unstable));
audiowrite(file_clip, y_clip, fs);

y_norm    = y_loop_u / max(abs(y_loop_u));  % ustel buyume normalize edilir
file_norm = fullfile(out_dir, ...
                     sprintf('echo_unstable_a%.1f_normalized.wav', a_unstable));
audiowrite(file_norm, y_norm, fs);

%% 5) Istatistikler
n_echo = floor((numel(x) - 1) / N);
fprintf('--- Cikis istatistikleri ---\n');
fprintf('a = %.1f : tepe = %.3f  (olcekleme: %.3f), RMS = %.3f\n', ...
        a_stable, peak_s, cfg.peak_limit/max(peak_s, cfg.peak_limit), ...
        sqrt(mean(y_loop_s.^2)));
fprintf('a = %.1f : tepe = %.3f, beklenen buyume ~ a^n = %.3f (n = %d yanki)\n', ...
        a_unstable, max(abs(y_loop_u)), a_unstable^n_echo, n_echo);
fprintf('a = %.1f : kirpilan ornek orani = %.2f %%\n\n', ...
        a_unstable, 100 * mean(abs(y_loop_u) > 1));

%% 6) 2D karsilastirma figuru
fig_2d_file = fullfile(out_dir, 'stability_comparison_2d.png');
plot_2d_analysis(x, fs, y_loop_s, y_loop_u, ...
                 a_stable, a_unstable, fig_2d_file);
fprintf('[KAYIT] %s\n', fig_2d_file);

%% 7) 3D |H(z)| yuzeyi
fig_3d_file = fullfile(out_dir, 'hz_surface_3d.png');
plot_3d_surface([a_stable a_unstable], fig_3d_file);
fprintf('[KAYIT] %s\n', fig_3d_file);

%% 8) Kararlilik haritasi (|a| taramasi)
fig_map_file = fullfile(out_dir, 'stability_map.png');
plot_stability_map(N, fig_map_file);
fprintf('[KAYIT] %s\n', fig_map_file);

%% 9) Ozet
fprintf('\n--- Uretilen dosyalar (outputs/) ---\n');
out_list = {file_s, file_clip, file_norm, fig_2d_file, fig_3d_file, fig_map_file};
for k = 1:numel(out_list)
    d = dir(out_list{k});
    if isempty(d)
        fprintf('  [HATA] %s\n', out_list{k});
    else
        fprintf('  %-52s %8.1f KB\n', d(1).name, d(1).bytes / 1024);
    end
end
fprintf('\nTamamlandi.\n');
