program main
  use mod_constantes
  use mod_potencia_inv
  use mod_integrales
  use mod_minimizacion
  use mod_objetivo
  implicit none

  ! Parámetros físicos del sistema CdTe / Cd_0.9Mn_0.1Te del libro (Figs. 5.3 - 5.7)
  real(dp), parameter :: m_eff = 0.096_dp    ! Masa efectiva en CdTe
  real(dp), parameter :: eps_r = 10.6_dp     ! Permitividad relativa en CdTe
  real(dp), parameter :: F_kVcm = 0.0_dp   ! Campo eléctrico en kV/cm (prueba 0, 25, 50, 100) 
  real(dp), parameter :: V0    = 111.1_dp    ! Altura de la barrera [meV]
  real(dp), parameter :: L_bar = 200.0_dp    ! Ancho de cada barrera [Å]
  real(dp), parameter :: dz    = 0.5_dp      ! Paso espacial [Å]
  real(dp), allocatable :: chi_all(:,:)
  real(dp) :: rd_lista(3)
  integer  :: j
  real(dp) :: rd_pozo(3), lam_pozo(3)



  ! Anchos de pozo para las Figuras 5.6 y 5.7
  integer, parameter :: N_W = 11
  real(dp), parameter :: Lw_lista(N_W) = [ &
      20.0_dp, 30.0_dp, 40.0_dp, 60.0_dp, 80.0_dp, &
      100.0_dp, 140.0_dp, 180.0_dp, 220.0_dp, 300.0_dp, 400.0_dp ]

  ! Arreglos espaciales y variables de trabajo
  real(dp), allocatable :: z(:), V(:), chi(:), I2(:), I4(:)
  real(dp) :: Lw, L_tot, r_d, I1, I3
  real(dp) :: E1_sin, E_con, E_D0, lam, E_val, prob_total
  real(dp) :: a_br, b_br, lam_opt, E_opt
  integer  :: N, i, k, niter, ierr, u_out

  print *, "=========================================================="
  print *, "  SIMULACION IMPUREZA DONADORA (CdTe / Cd_0.9Mn_0.1Te)"
  print *, "=========================================================="

  ! =========================================================================
  ! BLOQUE 1: Pozo fijo Lw = 60 A (Figs. 5.3, 5.4a, 5.4b, 5.5 y perfil chi)
  ! =========================================================================
  Lw = 60.0_dp
  call construir_malla(L_bar, Lw, dz, V0, z, V, N)
  allocate(chi(N), I2(N), I4(N))

  ! 1A. Caso sin impureza (1D puro -> E1)
  I1 = 1.0_dp; I2 = 0.0_dp; I3 = 0.0_dp; I4 = 0.0_dp
  call resolver_potencia_inversa(z, V, N, m_eff, eps_r, I1, I2, I3, I4, E1_sin, chi)
  prob_total = sum(chi**2) * dz

  print '(A, F10.4, A)', "  [1] E1 sin donador (Lw=60 A) : ", E1_sin, " meV (Libro: ~38.9)"
  print '(A, F10.6)',    "      Integral |chi|^2 dz      : ", prob_total

  ! 1B. Figura 5.3: Curva variacional E(lambda) con donador en centro (rd = 230 A)
  r_d = L_bar + 0.5_dp * Lw
  call configurar_sistema(z, V, N, m_eff, eps_r, r_d)

  open(newunit=u_out, file="fig5_3_variacional.txt", status="replace", action="write")
  write(u_out, '(A)') "# lambda[A]          E_total[meV]"
  do k = 0, 24
    lam   = 40.0_dp + 2.0_dp * real(k, dp)
    E_val = energia_para_lambda(lam)
    write(u_out, '(2ES18.8)') lam, E_val
  end do
  close(u_out)

  call barrido(energia_para_lambda, 35.0_dp, 95.0_dp, 31, a_br, b_br, ierr)
  call seccion_dorada(energia_para_lambda, a_br, b_br, 1.0e-7_dp, 100, lam_opt, E_opt, niter, ierr)

  print '(A, F8.2, A, F10.4, A)', "  [2] Minimo Fig. 5.3          : lam = ", lam_opt, " A, E = ", E_opt, " meV"

  ! Guardar funcion de onda optima chi(z) en resultados_pozo.txt
  call calcular_integrales_2D(z, N, r_d, lam_opt, I1, I2, I3, I4)
  call resolver_potencia_inversa(z, V, N, m_eff, eps_r, I1, I2, I3, I4, E_con, chi)
  open(newunit=u_out, file="resultados_pozo.txt", status="replace", action="write")
  write(u_out, '(A)') "# z[A]          V[meV]          chi[A^-1/2]     densidad_prob[A^-1]"
  do i = 1, N
    write(u_out, '(4ES18.8)') z(i), V(i), chi(i), chi(i)**2
  end do
  close(u_out)

  ! 1C. Figuras 5.4(a), 5.4(b) y 5.5: Barrido de posicion del donador rd
  open(newunit=u_out, file="fig5_4_5_5_posicion.txt", status="replace", action="write")
  write(u_out, '(A)') "# rd[A]         E_total[meV]    E_enlace[meV]   lambda_opt[A]   E1_sin[meV]"
  do k = 0, 12
    if (k < 12) then
      r_d = 20.0_dp * real(k, dp)
    else
      r_d = 230.0_dp
    end if
    call configurar_sistema(z, V, N, m_eff, eps_r, r_d)
    call barrido(energia_para_lambda, 30.0_dp, 280.0_dp, 35, a_br, b_br, ierr)
    call seccion_dorada(energia_para_lambda, a_br, b_br, 1.0e-6_dp, 100, lam_opt, E_opt, niter, ierr)
    E_D0 = E1_sin - E_opt
    write(u_out, '(5ES18.8)') r_d, E_opt, E_D0, lam_opt, E1_sin
  end do
  close(u_out)
  print *, "  [3] Barrido de posicion rd (Figs. 5.4 y 5.5) completado."

    ! 1E. Funcion de onda con el donador DENTRO del pozo (borde izq., centro, borde der.)
  rd_pozo = [ 205.0_dp, 230.0_dp, 255.0_dp ]
  allocate(chi_all(N,3))

  do j = 1, 3
    r_d = rd_pozo(j)
    call configurar_sistema(z, V, N, m_eff, eps_r, r_d)
    call barrido(energia_para_lambda, 30.0_dp, 280.0_dp, 35, a_br, b_br, ierr)
    call seccion_dorada(energia_para_lambda, a_br, b_br, 1.0e-6_dp, 100, lam_opt, E_opt, niter, ierr)
    call calcular_integrales_2D(z, N, r_d, lam_opt, I1, I2, I3, I4)
    call resolver_potencia_inversa(z, V, N, m_eff, eps_r, I1, I2, I3, I4, E_con, chi)
    chi_all(:,j) = chi
    lam_pozo(j)  = lam_opt
    print '(A, F7.1, A, F8.2, A, F9.4, A)', "  rd = ", r_d, " A: lam = ", lam_opt, " A, E = ", E_opt, " meV"
  end do

  open(newunit=u_out, file="chi_pozo.txt", status="replace", action="write")
  write(u_out, '(A)') "# z[A]   V[meV]   chi(rd=205)   chi(rd=230)   chi(rd=255)"
  do i = 1, N
    write(u_out, '(5ES18.8)') z(i), V(i), chi_all(i,1), chi_all(i,2), chi_all(i,3)
  end do
  close(u_out)

  open(newunit=u_out, file="lambda_pozo.txt", status="replace", action="write")
  write(u_out, '(A)') "# rd[A]   lambda[A]"
  do j = 1, 3
    write(u_out, '(2ES18.8)') rd_pozo(j), lam_pozo(j)
  end do
  close(u_out)
  deallocate(chi_all)

  deallocate(z, V, chi, I2, I4)

  ! =========================================================================
  ! BLOQUE 2: Barrido en ancho del pozo Lw (Figs. 5.6 y 5.7)
  ! =========================================================================
  open(newunit=u_out, file="fig5_6_5_7_ancho.txt", status="replace", action="write")
  write(u_out, '(A)') "# Lw[A]         E1_sin[meV]     E_con[meV]      E_enlace[meV]   lambda_opt[A]"
  do k = 1, N_W
    Lw = Lw_lista(k)
    call construir_malla(L_bar, Lw, dz, V0, z, V, N)
    allocate(I2(N), I4(N))

    I1 = 1.0_dp; I2 = 0.0_dp; I3 = 0.0_dp; I4 = 0.0_dp
    E1_sin = energia_potencia_inversa(z, V, N, m_eff, eps_r, I1, I2, I3, I4)

    r_d = L_bar + 0.5_dp * Lw
    call configurar_sistema(z, V, N, m_eff, eps_r, r_d)
    call barrido(energia_para_lambda, 30.0_dp, 120.0_dp, 30, a_br, b_br, ierr)
    call seccion_dorada(energia_para_lambda, a_br, b_br, 1.0e-6_dp, 100, lam_opt, E_opt, niter, ierr)
    E_D0 = E1_sin - E_opt

    write(u_out, '(5ES18.8)') Lw, E1_sin, E_opt, E_D0, lam_opt
    deallocate(z, V, I2, I4)
  end do
  close(u_out)
  print *, "  [4] Barrido de ancho Lw (Figs. 5.6 y 5.7) completado."
  print *, "=========================================================="

contains

  subroutine construir_malla(L_b, L_w, paso_z, V_bar, z_arr, V_arr, n_pts)
    real(dp), intent(in)  :: L_b, L_w, paso_z, V_bar
    real(dp), allocatable, intent(out) :: z_arr(:), V_arr(:)
    integer,  intent(out) :: n_pts
    integer  :: idx
    real(dp) :: L_total

    L_total = 2.0_dp * L_b + L_w
    n_pts   = nint(L_total / paso_z) + 1
    allocate(z_arr(n_pts), V_arr(n_pts))

    do idx = 1, n_pts
      z_arr(idx) = real(idx - 1, dp) * paso_z
      if (z_arr(idx) >= L_b .and. z_arr(idx) <= L_b + L_w) then
        V_arr(idx) = 0.0_dp
      else
        V_arr(idx) = V_bar
      end if
        V_arr(idx) =V_arr(idx) + 0.1_dp * F_kVcm * z_arr(idx)  ! Agregar efecto del campo eléctrico

    end do
  end subroutine construir_malla
  

end program main
