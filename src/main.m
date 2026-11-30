%% ========================================================================
%  Ayrık Zamanlı IIR Yankı Sistemi ve Z-Duzlemi Kararlilik Analizi
%
%  Fark denklemi : y[n] = x[n] + a*y[n - N]
%  Transfer fnk. : H(z)  = 1 / (1 - a*z^(-N))
%  Kararlilik    : |a| < 1  ->  tum kutuplar |z| < 1  (kararli)
%                  |a| >= 1 ->  kutuplar |z| >= 1     (kararsiz)
%
%  Calistirma:
%     octave --persist src/main.m
%     (MATLAB)  >> run('src/main.m')
%
%  Ciktilar (outputs/):
%     echo_stable_a0.6.wav
%     echo_unstable_a1.1_clipped.wav
%     echo_unstable_a1.1_normalized.wav
%     stability_comparison_2d.png
%     hz_surface_3d.png
% ========================================================================

if exist('OCTAVE_VERSION', 'builtin')
    pkg load signal;
end

clear; close all; clc;

%% 0) Yollar (calisma dizininden bagimsiz)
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
    x = mean(x, 2);            % stereo ise mono'ya indir
end
x = x(:);

fprintf('Giris dosyasi : %s\n', audio_file);
fprintf('fs = %d Hz, sure = %.3f s, ornek sayisi = %d, tepe = %.3f\n\n', ...
        fs, numel(x)/fs, numel(x), max(abs(x)));

%% 2) Sistem parametreleri
delay_sec  = 0.25;                  % 250 ms yanki gecikmesi
N          = round(delay_sec * fs); % 4000 ornek
a_stable   = 0.6;
a_unstable = 1.1;

fprintf('Gecikme = %.3f s -> N = %d ornek\n', delay_sec, N);
fprintf('a_stable = %.1f,  a_unstable = %.1f\n\n', a_stable, a_unstable);

%% 3) Simulasyon: for dongusu vs. yerlesik filter()
%    b(z)/a(z) = 1 / (1 - a*z^-N)  ->  a_vec = [1, 0...0, -a]
a_vec_stable   = [1, zeros(1, N-1), -a_stable];
a_vec_unstable = [1, zeros(1, N-1), -a_unstable];

y_loop_s   = dsp_echo_loop(x, a_stable,   N);
y_filter_s = filter(1, a_vec_stable, x);
err_stable = max(abs(y_loop_s - y_filter_s));

y_loop_u   = dsp_echo_loop(x, a_unstable, N);
y_filter_u = filter(1, a_vec_unstable, x);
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
% 4a) Kararli sistem: tepe 0.99'u asarsa guvenli olcekleme
y_out_s = y_loop_s;
peak_s  = max(abs(y_out_s));
if peak_s > 0.99
    y_out_s = 0.99 * y_out_s / peak_s;
end
file_s = fullfile(out_dir, 'echo_stable_a0.6.wav');
audiowrite(file_s, y_out_s, fs);

% 4b) Kararsiz sistem: ham tasma kirpilmis hali
y_clip = max(min(y_loop_u, 1), -1);
file_clip = fullfile(out_dir, 'echo_unstable_a1.1_clipped.wav');
audiowrite(file_clip, y_clip, fs);

% 4c) Kararsiz sistem: normalize edilmis (ustel buyume duyulabilir)
y_norm = y_loop_u / max(abs(y_loop_u));
file_norm = fullfile(out_dir, 'echo_unstable_a1.1_normalized.wav');
audiowrite(file_norm, y_norm, fs);

%% 5) Istatistikler
n_echo = floor((numel(x) - 1) / N);      % tamamlanan yanki sayisi
fprintf('--- Cikis istatistikleri ---\n');
fprintf('a = %.1f : tepe = %.3f  (olcekleme: %.3f), RMS = %.3f\n', ...
        a_stable, peak_s, 0.99/max(peak_s, 0.99), sqrt(mean(y_loop_s.^2)));
fprintf('a = %.1f : tepe = %.3f, beklenen buyume ~ a^n = %.3f (n = %d yanki)\n', ...
        a_unstable, max(abs(y_loop_u)), a_unstable^n_echo, n_echo);
fprintf('a = %.1f : kirpilan ornek orani = %.2f %%\n\n', ...
        a_unstable, 100 * mean(abs(y_loop_u) > 1));

%% 6) 2D karsilastirma (kutup-sifir, zaman, frekans)
fig_2d_file = fullfile(out_dir, 'stability_comparison_2d.png');
plot_2d_analysis(x, fs, y_loop_s, y_loop_u, ...
                 a_stable, a_unstable, fig_2d_file);
fprintf('[KAYIT] %s\n', fig_2d_file);

%% 7) 3D |H(z)| yuzeyi
fig_3d_file = fullfile(out_dir, 'hz_surface_3d.png');
plot_3d_surface([a_stable a_unstable], fig_3d_file);
fprintf('[KAYIT] %s\n', fig_3d_file);

%% 8) Ozet
fprintf('\n--- Uretilen dosyalar (outputs/) ---\n');
out_list = {file_s, file_clip, file_norm, fig_2d_file, fig_3d_file};
for k = 1:numel(out_list)
    d = dir(out_list{k});
    if isempty(d)
        fprintf('  [HATA] %s\n', out_list{k});
    else
        fprintf('  %-52s %8.1f KB\n', d(1).name, d(1).bytes / 1024);
    end
end
fprintf('\nTamamlandi.\n');
