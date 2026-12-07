module mod_integrales
  use mod_constantes
  implicit none
  private
  public :: calcular_integrales_2D, calcular_I4

contains

  subroutine calcular_integrales_2D(z, N, r_d, lambda, I1, I2, I3, I4)
    integer,  intent(in)  :: N
    real(dp), intent(in)  :: z(N), r_d, lambda
    real(dp), intent(out) :: I1, I2(N), I3, I4(N)
    integer :: i

    I1 = 0.5_dp * pi * lambda**2
    I2 = 0.0_dp
    I3 = -0.5_dp * pi

    do i = 1, N
      call calcular_I4(z(i) - r_d, lambda, I4(i))
    end do
  end subroutine calcular_integrales_2D

  pure function func_A(w, z, lam) result(val)
    real(dp), intent(in) :: w, z, lam
    real(dp) :: val, az, arg

    az = abs(z)
    if (w <= 1.0e-15_dp .or. w >= 1.0_dp) then
      val = 0.0_dp
      return
    end if

    arg = -(az * ((1.0_dp / w) - w)) / lam
    if (arg < -700.0_dp) then
      val = 0.0_dp
    else
      val = exp(arg) * az * ((1.0_dp - (w**2)) / (2.0_dp * (w**2)))
    end if
  end function func_A

  subroutine simpson(n_sub, a, b, z, lam, res)
    integer,  intent(in)  :: n_sub
    real(dp), intent(in)  :: a, b, z, lam
    real(dp), intent(out) :: res
    integer  :: i, n_pares
    real(dp) :: h

    n_pares = max(2, 2 * (n_sub / 2))
    h = (b - a) / real(n_pares, dp)

    res = func_A(a, z, lam) + func_A(b, z, lam)
    do i = 1, (n_pares / 2) - 1
      res = res + 2.0_dp * func_A(a + 2.0_dp * real(i, dp) * h, z, lam) &
                + 4.0_dp * func_A(a + (2.0_dp * real(i, dp) - 1.0_dp) * h, z, lam)
    end do
    res = res + 4.0_dp * func_A(a + real(n_pares - 1, dp) * h, z, lam)
    res = (h / 3.0_dp) * res
  end subroutine simpson

  subroutine calcular_I4(z, lam, res)
    real(dp), intent(in)  :: z, lam
    real(dp), intent(out) :: res
    real(dp) :: a, w_min, w1, w2, s1, s2, s3

    if (abs(z) < 1.0e-12_dp) then
      res = pi * lam
      return
    end if

    a = abs(z) / lam
    w_min = (2.0_dp * a) / (45.0_dp + sqrt(45.0_dp**2 + 4.0_dp * a**2))

    if (a < 0.25_dp) then
      w1 = min(1.0_dp, 4.0_dp * a)
      w2 = min(1.0_dp, 40.0_dp * a)
      call simpson(160, w_min, w1, z, lam, s1)
      s2 = 0.0_dp; if (w2 > w1) call simpson(160, w1, w2, z, lam, s2)
      s3 = 0.0_dp; if (1.0_dp > w2) call simpson(160, w2, 1.0_dp, z, lam, s3)
      res = 2.0_dp * pi * (s1 + s2 + s3)
    else
      call simpson(320, w_min, 1.0_dp, z, lam, s1)
      res = 2.0_dp * pi * s1
    end if
  end subroutine calcular_I4

end module mod_integrales