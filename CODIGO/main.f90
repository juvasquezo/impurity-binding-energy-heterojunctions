program main
  use mod_constantes
  use mod_potencia_inv
  implicit none

  ! Parámetros de la simulación (Pozo cuántico de CdTe / CdMgTe)
  integer, parameter  :: N = 10001
  real(dp), parameter :: z_min = -250.0_dp   ! [Å]
  real(dp), parameter :: z_max =  250.0_dp   ! [Å]
  real(dp), parameter :: Lw    =  100.0_dp   ! Ancho del pozo [Å]
  real(dp), parameter :: V0    =  250.0_dp   ! Altura de la barrera GaAs/AlGaAs [meV]
  real(dp), parameter :: m_eff =  0.067_dp   ! Masa efectiva del electrón en GaAs
  real(dp), parameter :: eps_r =  13.18_dp   ! Permitividad relativa en GaAs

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
  end do

  ! 2. Integrales provisionales (Caso límite sin impureza: 1D puro)
  I1 = 1.0_dp
  I2 = 0.0_dp
  I3 = 0.0_dp
  I4 = 0.0_dp

  ! 3. Resolver la ecuación de Schrödinger con tu módulo
  call resolver_potencia_inversa(z, V, N, m_eff, eps_r, I1, I2, I3, I4, E_sol, chi)

  ! Verificar normalización física: integral(|chi|^2 dz) debe ser 1.0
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

end program main