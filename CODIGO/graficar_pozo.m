clear; clc; close all;
datos = load('resultados_pozo.txt');
z   = datos(:, 1);
V   = datos(:, 2);
chi = datos(:, 3);
prob = datos(:, 4);
E1 =   125.807032;
Lw =     100.0000;
V0 =     250.0000;

% Asegurar fase positiva en el centro de la funcion de onda
if chi(round(end/2)) < 0, chi = -chi; end

% Escalar chi y |chi|^2 en unidades de energia (meV) para traslapar sobre V(z)
escala_chi  = 0.65 * (V0 - E1) / max(abs(chi));
escala_prob = 0.65 * (V0 - E1) / max(prob);
chi_plot  = E1 + escala_chi * chi;
prob_plot = E1 + escala_prob * prob;

figure('Name', 'Pozo Cuantico 1D', 'Color', 'w', 'Position', [100 100 900 520]);
hold on; grid on; box on;

% 1. Perfil del potencial V(z)
plot(z, V, 'k-', 'LineWidth', 2.2, 'DisplayName', 'Potencial V(z)');

% 2. Nivel de energia base E1
plot([min(z) max(z)], [E1 E1], 'b--', 'LineWidth', 1.2, ...
     'DisplayName', sprintf('Nivel base E_1 = %.2f meV', E1));

% 3. Densidad de probabilidad |chi(z)|^2 sombreada desde E1
fill([z; flipud(z)], [prob_plot; E1*ones(size(z))], [0.2 0.6 0.9], ...
     'FaceAlpha', 0.25, 'EdgeColor', 'none', 'DisplayName', '|\chi(z)|^2 (escalada)');

% 4. Funcion de onda chi(z) traslapada sobre su nivel E1
plot(z, chi_plot, 'r-', 'LineWidth', 2.0, 'DisplayName', '\chi(z) (escalada)');

xlim([-1.8*Lw, 1.8*Lw]);
ylim([min(V(abs(z)<=Lw)) - 30, V0 + 80]);
xlabel('Posicion z [A]', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Energia [meV]', 'FontSize', 12, 'FontWeight', 'bold');
title(sprintf('Pozo Cuantico GaAs/AlGaAs (L_w = %.0f A, V_0 = %.0f meV)', Lw, V0), 'FontSize', 13);
legend('Location', 'northeast', 'FontSize', 10);
print('pozo_y_onda.png', '-dpng', '-r200');
pause;
