module mod_constantes
  implicit none
  public

  integer, parameter  :: dp = selected_real_kind(15, 307)

  ! Constantes individuales en unidades (meV, Å, fs, e)
  real(dp), parameter :: pi    = 3.14159265358979323846_dp
  real(dp), parameter :: hbar  = 658.2119569_dp      ! [meV * fs]
  real(dp), parameter :: m0    = 5.6856301e-2_dp     ! [meV * fs^2 / Å^2]
  real(dp), parameter :: e_chg = 1.0_dp              ! [e] (no usar 'e' sola para no confundir)
  real(dp), parameter :: eps_0  = 5.5263494e-6_dp     ! [e^2 / (meV * Å)]
  real(dp), parameter :: eps_r  = 10.6_dp             
  real(dp), parameter :: eps   = eps_0*eps_r
  real(dp), parameter :: meff  = 0.096_dp
  real(dp), parameter :: m     = m0*meff

end module mod_constantes

