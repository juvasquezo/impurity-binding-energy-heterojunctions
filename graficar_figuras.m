graphics_toolkit('qt');
set(0, 'defaultfigurevisible', 'off');

% FIGURA 5.3: Energia total E vs parametro variacional lambda
d53 = load('fig5_3_variacional.txt');
[emin, imin] = min(d53(:,2));

figure(1); clf;
set(gcf, 'Position', [100, 100, 540, 420]);
plot(d53(:,1), d53(:,2), 'ko-', 'LineWidth', 1.2, 'MarkerFaceColor', 'k', 'MarkerSize', 6);
hold on;
plot(d53(imin,1), emin, 'ro', 'MarkerSize', 13, 'LineWidth', 2.6);
text(d53(imin,1) + 7, emin + 0.42, sprintf('Min: \\lambda=%.1f A, E=%.2f meV', d53(imin,1), emin), ...
     'HorizontalAlignment', 'center', 'FontSize', 19, 'FontWeight', 'bold', 'Color', [0.8 0 0]);
set(gca, 'FontSize', 21, 'LineWidth', 1.3, 'GridAlpha', 0.5);
xlabel('\lambda (A)', 'FontSize', 24);
ylabel('Energy (meV)', 'FontSize', 24);
title('Figura 5.3: Principio variacional E(\lambda)', 'FontSize', 23);
grid on;
print('-dpng', '-S540,420', 'Figura_5_3.png');

% FIGURA 5.4(a) y 5.4(b): Energia total y de enlace vs posicion rd (INTACTA)
d54 = load('fig5_4_5_5_posicion.txt');

figure(2); clf;
set(gcf, 'Position', [100, 100, 1200, 520]);

subplot(1,2,1);
plot(d54(:,1), d54(:,2), 'ko-', 'LineWidth', 1.6, 'MarkerFaceColor', 'k', 'MarkerSize', 7);
hold on;
plot([0 250], [d54(1,5) d54(1,5)], 'b--', 'LineWidth', 2.8);
plot([200 200], [15 45], 'r--', 'LineWidth', 2.8);
text(95, d54(1,5)+2.2, 'without donor', 'FontSize', 20, 'FontWeight', 'bold', 'Color', 'b');
text(125, 20, 'barrier', 'FontSize', 20, 'FontWeight', 'bold');
text(206, 26, 'well', 'FontSize', 20, 'FontWeight', 'bold', 'Color', [0.8 0 0]);
set(gca, 'FontSize', 19, 'LineWidth', 1.3, 'GridAlpha', 0.5);
xlabel('Donor position r_d (A)', 'FontSize', 22);
ylabel('Energy (meV)', 'FontSize', 22);
title('Figura 5.4(a): Energia total E', 'FontSize', 23);
ylim([15 45]); xlim([0 250]); grid on;

subplot(1,2,2);
plot(d54(:,1), d54(:,3), 'ko-', 'LineWidth', 1.6, 'MarkerFaceColor', 'k', 'MarkerSize', 7);
hold on;
plot([200 200], [0 25], 'r--', 'LineWidth', 2.8);
text(125, 3.5, 'barrier', 'FontSize', 20, 'FontWeight', 'bold');
text(206, 3.5, 'well', 'FontSize', 20, 'FontWeight', 'bold', 'Color', [0.8 0 0]);
set(gca, 'FontSize', 19, 'LineWidth', 1.3, 'GridAlpha', 0.5);
xlabel('Donor position r_d (A)', 'FontSize', 22);
ylabel('Binding energy (meV)', 'FontSize', 22);
title('Figura 5.4(b): Energia de enlace E_{D^0}', 'FontSize', 23);
ylim([0 25]); xlim([0 250]); grid on;
print('-dpng', '-S1200,520', 'Figura_5_4.png');

% FIGURA 5.5: Radio de Bohr optimo lambda vs posicion del donador rd
figure(3); clf;
set(gcf, 'Position', [100, 100, 540, 420]);
plot(d54(:,1), d54(:,4), 'ko-', 'LineWidth', 1.2, 'MarkerFaceColor', 'k', 'MarkerSize', 6);
hold on;
plot([200 200], [40 250], 'r--', 'LineWidth', 2.8);
text(118, 224, 'barrier', 'FontSize', 21, 'FontWeight', 'bold');
text(206, 224, 'well', 'FontSize', 21, 'FontWeight', 'bold', 'Color', [0.8 0 0]);
set(gca, 'FontSize', 21, 'LineWidth', 1.3, 'GridAlpha', 0.5);
xlabel('Donor position r_d (A)', 'FontSize', 24);
ylabel('Bohr radius \lambda (A)', 'FontSize', 24);
title('Figura 5.5: Radio de Bohr \lambda vs r_d', 'FontSize', 23);
ylim([40 250]); xlim([0 250]); grid on;
print('-dpng', '-S540,420', 'Figura_5_5.png');

% FIGURA 5.6: Energia con y sin donador vs ancho del pozo Lw
d56 = load('fig5_6_5_7_ancho.txt');

figure(4); clf;
set(gcf, 'Position', [100, 100, 540, 420]);
plot(d56(:,1), d56(:,2), 'bo-', 'LineWidth', 1.2, 'MarkerFaceColor', 'w', 'MarkerSize', 6);
hold on;
plot(d56(:,1), d56(:,3), 'ko-', 'LineWidth', 1.2, 'MarkerFaceColor', 'k', 'MarkerSize', 6);
lgd = legend('without donor (E_1)', 'with donor (E)', 'Location', 'northeast');
set(lgd, 'FontSize', 18);
set(gca, 'FontSize', 21, 'LineWidth', 1.3, 'GridAlpha', 0.5);
xlabel('Quantum well width (A)', 'FontSize', 24);
ylabel('Energy (meV)', 'FontSize', 24);
title('Figura 5.6: Energia vs ancho del pozo', 'FontSize', 23);
ylim([-20 100]); xlim([0 420]); grid on;
print('-dpng', '-S540,420', 'Figura_5_6.png');

% FIGURA 5.7: Energia de enlace E_D0 vs ancho del pozo Lw y limite bulk
figure(5); clf;
set(gcf, 'Position', [100, 100, 540, 420]);
plot(d56(:,1), d56(:,4), 'ko-', 'LineWidth', 1.2, 'MarkerFaceColor', 'k', 'MarkerSize', 6);
hold on;
plot([0 420], [11.63 11.63], 'b--', 'LineWidth', 2.0);
text(30, 13.5, 'bulk value (~11.7 meV)', 'FontSize', 20, 'FontWeight', 'bold', 'Color', 'b');
set(gca, 'FontSize', 21, 'LineWidth', 1.3, 'GridAlpha', 0.5);
xlabel('Quantum well width (A)', 'FontSize', 24);
ylabel('Binding Energy (meV)', 'FontSize', 24);
title('Figura 5.7: Energia de enlace vs ancho', 'FontSize', 23);
ylim([10 25]); xlim([0 420]); grid on;
print('-dpng', '-S540,420', 'Figura_5_7.png');

disp('Graficas generadas: Figura_5_3.png a Figura_5_7.png');