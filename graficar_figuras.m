graphics_toolkit('gnuplot');
set(0, 'defaultfigurevisible', 'off');

% FIGURA 5.3: Energia total E vs parametro variacional lambda
d53 = load('fig5_3_variacional.txt');
[emin, imin] = min(d53(:,2));

figure(1);
plot(d53(:,1), d53(:,2), 'ko-', 'LineWidth', 1.4, 'MarkerFaceColor', 'k', 'MarkerSize', 5);
hold on;
plot(d53(imin,1), emin, 'ro', 'MarkerSize', 8, 'LineWidth', 1.5);
text(d53(imin,1), emin + 0.6, sprintf('Minimo: \\lambda=%.1f A, E=%.3f meV', d53(imin,1), emin), ...
     'HorizontalAlignment', 'center', 'FontSize', 10);
xlabel('\lambda (A)', 'FontSize', 12);
ylabel('Energy (meV)', 'FontSize', 12);
title('Figura 5.3: Principio variacional E(\lambda)', 'FontSize', 12);
grid on;
print('-dpng', '-r200', 'Figura_5_3.png');

% FIGURA 5.4(a) y 5.4(b): Energia total y de enlace vs posicion rd
d54 = load('fig5_4_5_5_posicion.txt');

figure(2);
subplot(1,2,1);
plot(d54(:,1), d54(:,2), 'ko-', 'LineWidth', 1.4, 'MarkerFaceColor', 'k', 'MarkerSize', 5);
hold on;
plot([0 250], [d54(1,5) d54(1,5)], 'k--', 'LineWidth', 1.2);
plot([200 200], [15 45], 'k-.', 'LineWidth', 1.0);
text(120, d54(1,5)+1.2, 'without donor', 'FontSize', 9);
text(165, 22, 'barrier', 'FontSize', 9);
text(206, 22, 'well', 'FontSize', 9);
xlabel('Donor position r_d (A)', 'FontSize', 11);
ylabel('Energy (meV)', 'FontSize', 11);
title('Figura 5.4(a): Energia total E', 'FontSize', 11);
ylim([15 45]); xlim([0 250]); grid on;

subplot(1,2,2);
plot(d54(:,1), d54(:,3), 'ko-', 'LineWidth', 1.4, 'MarkerFaceColor', 'k', 'MarkerSize', 5);
hold on;
plot([200 200], [0 25], 'k-.', 'LineWidth', 1.0);
text(165, 4, 'barrier', 'FontSize', 9);
text(206, 4, 'well', 'FontSize', 9);
xlabel('Donor position r_d (A)', 'FontSize', 11);
ylabel('Binding energy (meV)', 'FontSize', 11);
title('Figura 5.4(b): Energia de enlace E_{D^0}', 'FontSize', 11);
ylim([0 25]); xlim([0 250]); grid on;
print('-dpng', '-r200', 'Figura_5_4.png');

% FIGURA 5.5: Radio de Bohr optimo lambda vs posicion del donador rd
figure(3);
plot(d54(:,1), d54(:,4), 'ko-', 'LineWidth', 1.4, 'MarkerFaceColor', 'k', 'MarkerSize', 5);
hold on;
plot([200 200], [40 250], 'k-.', 'LineWidth', 1.0);
text(165, 235, 'barrier', 'FontSize', 10);
text(206, 235, 'well', 'FontSize', 10);
xlabel('Donor position r_d (A)', 'FontSize', 12);
ylabel('Bohr radius \lambda (A)', 'FontSize', 12);
title('Figura 5.5: Radio de Bohr \lambda vs posicion r_d', 'FontSize', 12);
ylim([40 250]); xlim([0 250]); grid on;
print('-dpng', '-r200', 'Figura_5_5.png');

% FIGURA 5.6: Energia con y sin donador vs ancho del pozo Lw
d56 = load('fig5_6_5_7_ancho.txt');

figure(4);
plot(d56(:,1), d56(:,2), 'ko-', 'LineWidth', 1.4, 'MarkerFaceColor', 'w', 'MarkerSize', 6);
hold on;
plot(d56(:,1), d56(:,3), 'ko-', 'LineWidth', 1.4, 'MarkerFaceColor', 'k', 'MarkerSize', 6);
legend('without donor (E_1)', 'with donor (E)', 'Location', 'northeast');
xlabel('Quantum well width (A)', 'FontSize', 12);
ylabel('Energy (meV)', 'FontSize', 12);
title('Figura 5.6: Energia vs ancho del pozo', 'FontSize', 12);
ylim([-20 100]); xlim([0 420]); grid on;
print('-dpng', '-r200', 'Figura_5_6.png');

% FIGURA 5.7: Energia de enlace E_D0 vs ancho del pozo Lw y limite bulk
figure(5);
plot(d56(:,1), d56(:,4), 'ko-', 'LineWidth', 1.4, 'MarkerFaceColor', 'k', 'MarkerSize', 6);
hold on;
plot([0 420], [11.63 11.63], 'k--', 'LineWidth', 1.3);
text(40, 12.4, 'bulk value (~11.7 meV)', 'FontSize', 10);
xlabel('Quantum well width (A)', 'FontSize', 12);
ylabel('Binding Energy (meV)', 'FontSize', 12);
title('Figura 5.7: Energia de enlace vs ancho del pozo', 'FontSize', 12);
ylim([10 25]); xlim([0 420]); grid on;
print('-dpng', '-r200', 'Figura_5_7.png');

disp('Graficas generadas: Figura_5_3.png a Figura_5_7.png');

