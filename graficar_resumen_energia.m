graphics_toolkit('qt');
set(0, 'defaultfigurevisible', 'off');

% DENSIDAD DE PROBABILIDAD |Psi(rho=0,z)|^2 = chi^2(z) con el donador dentro del pozo
d  = load('chi_pozo.txt');         % z, V, chi1, chi2, chi3
L  = load('lambda_pozo.txt');      % rd, lambda
zc = max(d(:,1))/2;                % centro del pozo (230 A)
z  = d(:,1) - zc;
V  = d(:,2);
rd  = L(:,1) - zc;                 % -25, 0, 25
lam = L(:,2);

nombres = {'Donor near left well edge', ...
           'Donor at well centre', ...
           'Donor near right well edge'};

P    = d(:,3:5).^2;                % |chi|^2 [A^-1]
ymax = 1.15 * max(P(:));
Vesc = V / max(V) * ymax;

figure(7); clf;
set(gcf, 'Position', [100, 100, 860, 780]);

bottoms = [0.69, 0.39, 0.10];
altura  = 0.18;

for k = 1:3
  axes('Position', [0.15, bottoms(k), 0.81, altura]);
  plot(z, Vesc, '--', 'LineWidth', 2.4, 'Color', [0.15 0.45 0.85]);
  hold on;
  plot(z, P(:,k), 'k-', 'LineWidth', 2.5);
  plot([rd(k) rd(k)], [0 ymax], 'r-.', 'LineWidth', 2.8);
  set(gca, 'FontSize', 18, 'LineWidth', 1.3, 'GridAlpha', 0.5);
  if k == 1
    lgd = legend('V(z) (relative scale)', '|\Psi(\rho=0,z)|^2', 'Donor position', ...
                 'Location', 'northeast');
    set(lgd, 'FontSize', 16);
  end
  if k == 3
    xlabel('z (A)  (0 = well centre)', 'FontSize', 21);
  else
    set(gca, 'XTickLabel', []);
  end
  ylabel('|\Psi|^2 (A^{-1})', 'FontSize', 19);
  title(sprintf('%s (\\lambda = %.1f A)', nombres{k}, lam(k)), 'FontSize', 21);
  xlim([-180 180]); ylim([0 ymax]); grid on;
end

print('-dpng', '-S860,780', 'prob_pozo.png');
disp('Imagen generada: prob_pozo.png');