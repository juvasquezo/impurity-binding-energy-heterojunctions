graphics_toolkit('gnuplot');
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
estilos = {'ko-', 'ko-', 'ko-'};
rellenos = {'k', 'w', [0.5 0.5 0.5]};
lineas = {'-', '--', ':'};

P    = d(:,3:5).^2;                % |chi|^2 [A^-1]
ymax = 1.15*max(P(:));
Vesc = V / max(V) * ymax;

figure(7);
set(gcf, 'Position', [100, 100, 900, 950]);

% --- Paneles 1 a 3: una posicion del donador por panel ---
for k = 1:3
  subplot(4, 1, k);
  plot(z, Vesc, 'k--', 'LineWidth', 1.2);
  hold on;
  plot(z, P(:,k), 'k-', 'LineWidth', 1.6);
  plot([rd(k) rd(k)], [0 ymax], 'k-.', 'LineWidth', 1.0);
  if k == 1
    legend('V(z) (relative scale)', '|\Psi(\rho=0,z)|^2', 'Donor position', ...
           'Location', 'northeast');
  end
  ylabel('|\Psi|^2 (A^{-1})', 'FontSize', 11);
  title(sprintf('%s (\\lambda = %.1f A)', nombres{k}, lam(k)), 'FontSize', 11);
  xlim([-180 180]); ylim([0 ymax]); grid on;
end

