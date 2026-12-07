module mod_objetivo
  use mod_constantes
  use mod_integrales
  use mod_potencia_inv
  implicit none
  private
  public :: configurar_sistema, energia_para_lambda

  integer,  save :: N_sim
  real(dp), save :: m_eff_sim, eps_r_sim, rd_sim
  real(dp), allocatable, save :: z_sim(:), V_sim(:)

contains

  subroutine configurar_sistema(z, V, N, m_eff, eps_r, r_d)
    integer,  intent(in) :: N
    real(dp), intent(in) :: z(N), V(N), m_eff, eps_r, r_d

    N_sim     = N
    m_eff_sim = m_eff
    eps_r_sim = eps_r
    rd_sim    = r_d

    if (allocated(z_sim)) deallocate(z_sim, V_sim)
    allocate(z_sim(N), V_sim(N))
    z_sim = z
    V_sim = V
  end subroutine configurar_sistema

  function energia_para_lambda(lam) result(E_tot)
    real(dp), intent(in) :: lam
    real(dp) :: E_tot
    real(dp) :: I1, I2(N_sim), I3, I4(N_sim)

    call calcular_integrales_2D(z_sim, N_sim, rd_sim, lam, I1, I2, I3, I4)
    E_tot = energia_potencia_inversa(z_sim, V_sim, N_sim, m_eff_sim, eps_r_sim, I1, I2, I3, I4)
  end function energia_para_lambda

end module mod_objetivo