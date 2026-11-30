function ok = kontrol_elle()
% KONTROL_ELLE  tests/run_tests.m'den bagimsiz, elle teori dogrulamasi.
%
%   y[n] = x[n] + a*y[n-N]  icin dort ayri Octave/MATLAB fonksiyonu
%   (filter, roots, mat2str karsilastirmasi, freqz) kullanilarak yapilan
%   kontrol; test dosyasindaki kod yollarini tekrar etmez.
%
%   Kullanim:
%       addpath('tools');  kontrol_elle
%       octave --no-gui --quiet --eval "addpath('tools'); kontrol_elle"
%
%   Cikti: 5/5 kontrol gecerse ok = true.

if exist('OCTAVE_VERSION', 'builtin')
    pkg load signal;                 % freqz icin
end

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'src'));

fprintf('\n=== Elle Kontrol (test dosyasindan bagimsiz) ===\n');

gecen = 0; toplam = 0;
N = 250; a = 0.85; fs = 16000;

% ---------------------------------------------------------------- C1
x  = randn(4000, 1);
y  = dsp_echo_loop(x, a, N);
y2 = filter(1, [1, zeros(1, N-1), -a], x);
e  = max(abs(y - y2));
[gecen, toplam] = rapor(gecen, toplam, 'C1', 'dongu == filter()', e, 1e-12, ...
    sprintf('max fark = %.3e', e));

% ---------------------------------------------------------------- C2
% H(z) = 1/(1 - a z^-N) -> kutuplar a^(1/N) * exp(j*2*pi*k/N)
p  = roots([1, zeros(1, N-1), -a]);
e  = abs(max(abs(p)) - a^(1/N));
[gecen, toplam] = rapor(gecen, toplam, 'C2', 'max|p| == |a|^(1/N)', e, 1e-9, ...
    sprintf('max|p| = %.6f, |a|^(1/N) = %.6f', max(abs(p)), a^(1/N)));

% ---------------------------------------------------------------- C3
% Durtu yaniti: h[mN] = a^m, diger tum ornekler 0
h  = dsp_echo_loop([1; zeros(2000, 1)], a, N);
m  = 0:4;
e  = max(abs(h(1 + m*N) - (a.^m).'));
[gecen, toplam] = rapor(gecen, toplam, 'C3', 'h[mN] == a^m', e, 1e-12, ...
    sprintf('h[mN] = %s', mat2str(h(1 + m*N).', 4)));

% ---------------------------------------------------------------- C4
% |H(0)| = 1/(1-a) tepe, |H(fs/(2N))| = 1/(1+a) cukur (tarak filtresi)
H  = freqz(1, [1, zeros(1, N-1), -a], [0, fs/(2*N)], fs);
e  = max(abs([abs(H(1)) - 1/(1-a), abs(H(2)) - 1/(1+a)]));
[gecen, toplam] = rapor(gecen, toplam, 'C4', '|H(0)|, |H(fs/2N)| teori', e, 1e-3, ...
    sprintf('%.3f / %.3f  (teori %.3f / %.3f)', ...
            abs(H(1)), abs(H(2)), 1/(1-a), 1/(1+a)));

% ---------------------------------------------------------------- C5
% a = 1 marjinal: basamak girisde y[n] = floor(n/N) + 1 (dogrusal buyume)
ys = dsp_echo_loop(ones(100, 1), 1, 10);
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

% ======================================================================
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
