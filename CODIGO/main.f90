program main
    use mod_constantes
    use mod_potencia_inv
    implicit none

    ! Parámetros de la simulación (Pozo cuántico de GaAs/AlGaAs)
    integer, parameter  :: N = 10001
    real(dp), parameter :: z_min = -120.0_dp   ! [Å]
    real(dp), parameter :: z_max =  120.0_dp   ! [Å]
    real(dp), parameter :: sigma0 =  -20.0_dp
    real(dp), parameter :: F_kVcm = 25.0_dp   ! Campo eléctrico en kV/cm (prueba 0, 25, 50, 100) 
    real(dp), parameter :: Lw    =  100.0_dp   ! Ancho del pozo [Å]
    real(dp), parameter :: V0    =  1000.0_dp   ! Altura de la barrera GaAs/AlGaAs [meV]
    real(dp), parameter :: m_eff =  0.067_dp   ! Masa efectiva del electrón en GaAs
    real(dp), parameter :: eps_r =  13.18_dp   ! Permitividad relativa en GaAs
    real(dp) :: sigma

    ! Arreglos espaciales y resultados
    real(dp) :: z(N), V(N), chi(N), dz
    real(dp) :: I1, I2(N), I3, I4(N)
    real(dp) :: E_sol, prob_total
    integer  :: i, unidad_out

    ! 1. Construir la malla espacial z y el potencial rectangular V(z)
    dz = (z_max - z_min) / real(N - 1, dp)
    do i = 1, N
    z(i) = z_min + real(i - 1, dp) * dz
    if (abs(z(i)) <= Lw / 2.0_dp) then
        V(i) = 0.0_dp
    else
        V(i) = V0
    end if
        ! Agregar término del campo eléctrico: 1 kV/cm = 0.1 meV/Å
        V(i) = V(i) + 0.1_dp * F_kVcm * z(i)
    end do

    sigma  = minval(V)-sigma0

    ! 2. Integrales provisionales (Caso límite sin impureza: 1D puro)
    I1 = 1.0_dp
    I2 = 0.0_dp
    I3 = 0.0_dp
    I4 = 0.0_dp

    ! 3. Resolver la ecuación de Schrödinger 
    call resolver_potencia_inversa(z, V, N, m_eff, eps_r, I1, I2, I3, I4, E_sol, chi, sigma)

    ! Verificar normalización física
    prob_total = sum(chi**2) * dz

    print *, "=========================================================="
    print *, "  SIMULACION POZO CUANTICO 1D (CdTe, Lw = 100 A)"
    print *, "=========================================================="
    print '(A, F12.6, A)', "  Energia del estado base (E1) : ", E_sol, " meV"
    print '(A, F12.6)',    "  Energia analitica exacta     :    33.661556 meV"
    print '(A, F12.8)',    "  Integral |chi|^2 dz          : ", prob_total
    print *, "=========================================================="

    ! 4. Guardar datos en archivo .txt para Octave
    open(newunit=unidad_out, file="resultados_pozo.txt", status="replace", action="write")
    write(unidad_out, '(A)') "# z[A]          V[meV]          chi[A^-1/2]     densidad_prob[A^-1]"
    do i = 1, N
    write(unidad_out, '(4ES18.8)') z(i), V(i), chi(i), chi(i)**2
    end do
    close(unidad_out)

    print *, "Datos guardados correctamente en: resultados_pozo.txt"

    call graficar_octave(E_sol, Lw, V0)

    contains 

    subroutine graficar_octave(E_val, Lw_val, V0_val)
        real(dp), intent(in) :: E_val, Lw_val, V0_val
        integer :: u_m

        open(newunit=u_m, file="graficar_pozo.m", status="replace", action="write")
        write(u_m, '(A)') "clear; clc; close all;"
        write(u_m, '(A)') "datos = load('resultados_pozo.txt');"
        write(u_m, '(A)') "z   = datos(:, 1);"
        write(u_m, '(A)') "V   = datos(:, 2);"
        write(u_m, '(A)') "chi = datos(:, 3);"
        write(u_m, '(A)') "prob = datos(:, 4);"
        write(u_m, '(A, F12.6, A)') "E1 = ", E_val, ";"
        write(u_m, '(A, F12.4, A)') "Lw = ", Lw_val, ";"
        write(u_m, '(A, F12.4, A)') "V0 = ", V0_val, ";"
        write(u_m, '(A)') ""
        write(u_m, '(A)') "% Asegurar fase positiva en el centro de la funcion de onda"
        write(u_m, '(A)') "if chi(round(end/2)) < 0, chi = -chi; end"
        write(u_m, '(A)') ""
        write(u_m, '(A)') "% Escalar chi y |chi|^2 en unidades de energia (meV) para traslapar sobre V(z)"
        write(u_m, '(A)') "escala_chi  = 0.65 * (V0 - E1) / max(abs(chi));"
        write(u_m, '(A)') "escala_prob = 0.65 * (V0 - E1) / max(prob);"
        write(u_m, '(A)') "chi_plot  = E1 + escala_chi * chi;"
        write(u_m, '(A)') "prob_plot = E1 + escala_prob * prob;"
        write(u_m, '(A)') ""
        write(u_m, '(A)') "figure('Name', 'Pozo Cuantico 1D', 'Color', 'w', 'Position', [100 100 900 520]);"
        write(u_m, '(A)') "hold on; grid on; box on;"
        write(u_m, '(A)') ""
        write(u_m, '(A)') "% 1. Perfil del potencial V(z)"
        write(u_m, '(A)') "plot(z, V, 'k-', 'LineWidth', 2.2, 'DisplayName', 'Potencial V(z)');"
        write(u_m, '(A)') ""
        write(u_m, '(A)') "% 2. Nivel de energia base E1"
        write(u_m, '(A)') "plot([min(z) max(z)], [E1 E1], 'b--', 'LineWidth', 1.2, ..."
        write(u_m, '(A)') "     'DisplayName', sprintf('Nivel base E_1 = %.2f meV', E1));"
        write(u_m, '(A)') ""
        write(u_m, '(A)') "% 3. Densidad de probabilidad |chi(z)|^2 sombreada desde E1"
        write(u_m, '(A)') "fill([z; flipud(z)], [prob_plot; E1*ones(size(z))], [0.2 0.6 0.9], ..."
        write(u_m, '(A)') "     'FaceAlpha', 0.25, 'EdgeColor', 'none', 'DisplayName', '|\chi(z)|^2 (escalada)');"
        write(u_m, '(A)') ""
        write(u_m, '(A)') "% 4. Funcion de onda chi(z) traslapada sobre su nivel E1"
        write(u_m, '(A)') "plot(z, chi_plot, 'r-', 'LineWidth', 2.0, 'DisplayName', '\chi(z) (escalada)');"
        write(u_m, '(A)') ""
        write(u_m, '(A)') "xlim([-1.8*Lw, 1.8*Lw]);"
            write(u_m, '(A)') "ylim([min(V(abs(z)<=Lw)) - 30, V0 + 80]);"
        write(u_m, '(A)') "xlabel('Posicion z [A]', 'FontSize', 12, 'FontWeight', 'bold');"
        write(u_m, '(A)') "ylabel('Energia [meV]', 'FontSize', 12, 'FontWeight', 'bold');"
        write(u_m, '(A)') "title(sprintf('Pozo Cuantico GaAs/AlGaAs (L_w = %.0f A, V_0 = %.0f meV)', Lw, V0), 'FontSize', 13);"
        write(u_m, '(A)') "legend('Location', 'northeast', 'FontSize', 10);"
        write(u_m, '(A)') "print('pozo_y_onda.png', '-dpng', '-r200');"
        write(u_m, '(A)') "pause;"
        close(u_m)

        ! Ejecutar Octave en segundo plano o directo para abrir la ventana gráfica
        call execute_command_line("octave --persist graficar_pozo.m &", wait=.false.)
    end subroutine graficar_octave
end program main

