function ok = kontrol_elle()
% KONTROL_ELLE  tests/run_tests.m'den bagimsiz elle teori dogrulamasi (5 kontrol).
%   Kullanim: addpath('tools'); kontrol_elle

if exist('OCTAVE_VERSION', 'builtin')
    pkg load signal;                 % freqz icin
end

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'src'));

fprintf('\n=== Elle Kontrol (test dosyasindan bagimsiz) ===\n');

gecen = 0; toplam = 0;
N = 250; a = 0.85; fs = 16000;

x  = randn(4000, 1);
y  = dsp_echo_loop(x, a, N);
y2 = filter(1, [1, zeros(1, N-1), -a], x);
e  = max(abs(y - y2));
[gecen, toplam] = rapor(gecen, toplam, 'C1', 'dongu == filter()', e, 1e-12, ...
    sprintf('max fark = %.3e', e));

p  = roots([1, zeros(1, N-1), -a]);          % |z_k| = a^(1/N)
e  = abs(max(abs(p)) - a^(1/N));
[gecen, toplam] = rapor(gecen, toplam, 'C2', 'max|p| == |a|^(1/N)', e, 1e-9, ...
    sprintf('max|p| = %.6f, |a|^(1/N) = %.6f', max(abs(p)), a^(1/N)));

h  = dsp_echo_loop([1; zeros(2000, 1)], a, N);    % h[mN] = a^m, digerleri 0
m  = 0:4;
e  = max(abs(h(1 + m*N) - (a.^m).'));
[gecen, toplam] = rapor(gecen, toplam, 'C3', 'h[mN] == a^m', e, 1e-12, ...
    sprintf('h[mN] = %s', mat2str(h(1 + m*N).', 4)));

H  = freqz(1, [1, zeros(1, N-1), -a], [0, fs/(2*N)], fs);
e  = max(abs([abs(H(1)) - 1/(1-a), abs(H(2)) - 1/(1+a)]));
[gecen, toplam] = rapor(gecen, toplam, 'C4', '|H(0)|, |H(fs/2N)| teori', e, 1e-3, ...
    sprintf('%.3f / %.3f  (teori %.3f / %.3f)', ...
            abs(H(1)), abs(H(2)), 1/(1-a), 1/(1+a)));

ys = dsp_echo_loop(ones(100, 1), 1, 10);          % a = 1: y[100] = 10
e  = abs(ys(end) - (floor(99/10) + 1));
[gecen, toplam] = rapor(gecen, toplam, 'C5', 'a=1 -> y[100] = 10', e, 1e-12, ...
    sprintf('y[100] = %.1f', ys(end)));

fprintf('----------------------------------\n');
ok = (gecen == toplam);
if ok
    fprintf('Gecen: %d  |  Kalan: 0\nSONUC: 5/5 ELLE KONTROL GECTI\n\n', gecen);
else
    fprintf('Gecen: %d  |  Kalan: %d\nSONUC: ELLE KONTROL BASARISIZ\n\n', ...
            gecen, toplam - gecen);
end
end

function [gecen, toplam] = rapor(gecen, toplam, etiket, ad, hata, tolerans, ayrinti)
toplam = toplam + 1;
if hata <= tolerans
    gecen = gecen + 1;
    durum = '[GECTI]';
else
    durum = '[KALDI]';
end
fprintf('%s %s  %-28s %s\n', durum, etiket, ad, ayrinti);
end
