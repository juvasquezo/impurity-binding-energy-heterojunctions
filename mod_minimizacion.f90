! mod_minimizacion.f90
! Módulo de minimización 1D para el parámetro variacional lambda [Å].
! Adaptado a mod_constantes (real(dp)) para integrarse con mod_potencia_inv.

module mod_minimizacion
  use mod_constantes
  implicit none
  private
  public :: barrido, seccion_dorada, secante_derivada

contains

  !===========================================================================
  ! 1. Barrido grueso de lambda en [lmin, lmax] con npts puntos.
  !    Devuelve el intervalo [a, b] que acota el mínimo encontrado.
  !===========================================================================
  subroutine barrido(fun, lmin, lmax, npts, a, b, ierr)
    real(dp), external    :: fun
    real(dp), intent(in)  :: lmin, lmax
    integer,  intent(in)  :: npts
    real(dp), intent(out) :: a, b
    integer,  intent(out) :: ierr     ! 0: bien, 1: mínimo en un extremo
    real(dp) :: paso, lam, e, emin
    integer  :: i, imin

    paso = (lmax - lmin) / real(npts - 1, dp)
    emin = huge(1.0_dp)
    imin = 1
    ierr = 0

    do i = 1, npts
      lam = lmin + real(i - 1, dp) * paso
      e   = fun(lam)
      if (e < emin) then
        emin = e
        imin = i
      end if
    end do

    if (imin == 1 .or. imin == npts) ierr = 1
    a = lmin + real(max(imin - 2, 0), dp) * paso
    b = lmin + real(min(imin, npts - 1), dp) * paso
  end subroutine barrido

  !===========================================================================
  ! 2. Sección dorada: refina el mínimo en [a0, b0] reutilizando evaluaciones.
  !===========================================================================
  subroutine seccion_dorada(fun, a0, b0, tol, itmax, lam_opt, e_opt, niter, ierr)
    real(dp), external    :: fun
    real(dp), intent(in)  :: a0, b0, tol
    integer,  intent(in)  :: itmax
    real(dp), intent(out) :: lam_opt, e_opt
    integer,  intent(out) :: niter, ierr   ! 0: converge, 2: alcanza itmax
    real(dp) :: a, b, x1, x2, f1, f2, r

    r  = (sqrt(5.0_dp) - 1.0_dp) / 2.0_dp
    a  = a0
    b  = b0
    x1 = b - r * (b - a)
    x2 = a + r * (b - a)
    f1 = fun(x1)
    f2 = fun(x2)

    ierr  = 2
    niter = 0

    do while (niter < itmax)
      niter = niter + 1
      if (f1 < f2) then
        b  = x2
        x2 = x1
        f2 = f1
        x1 = b - r * (b - a)
        f1 = fun(x1)
      else
        a  = x1
        x1 = x2
        f1 = f2
        x2 = a + r * (b - a)
        f2 = fun(x2)
      end if

      if (abs(b - a) <= tol * abs(a + b) / 2.0_dp) then
        ierr = 0
        exit
      end if
    end do

    lam_opt = (a + b) / 2.0_dp
    e_opt   = fun(lam_opt)
  end subroutine seccion_dorada

  !===========================================================================
  ! 3. Derivada por diferencia centrada (auxiliar para el método de la secante).
  !===========================================================================
  function derivada(fun, lam, h) result(d)
    real(dp), external    :: fun
    real(dp), intent(in)  :: lam, h
    real(dp) :: d

    d = (fun(lam + h) - fun(lam - h)) / (2.0_dp * h)
  end function derivada

  !===========================================================================
  ! 4. Secante sobre g(lambda) = dE/dlambda = 0, con semillas x0 y x1.
  !===========================================================================
  subroutine secante_derivada(fun, x0, x1, h, tol, itmax, lam_opt, e_opt, niter, ierr)
    real(dp), external    :: fun
    real(dp), intent(in)  :: x0, x1, h, tol
    integer,  intent(in)  :: itmax
    real(dp), intent(out) :: lam_opt, e_opt
    integer,  intent(out) :: niter, ierr   ! 0: converge, 2: itmax, 3: div por cero
    real(dp) :: xa, xb, xc, ga, gb

    xa = x0
    xb = x1
    ga = derivada(fun, xa, h)
    gb = derivada(fun, xb, h)

    ierr  = 2
    niter = 0

    do while (niter < itmax)
      niter = niter + 1
      if (abs(gb - ga) <= tiny(1.0_dp)) then
        ierr = 3
        exit
      end if

      xc = xb - gb * (xb - xa) / (gb - ga)
      xa = xb
      ga = gb
      xb = xc
      gb = derivada(fun, xb, h)

      if (abs(xb - xa) <= tol * abs(xb)) then
        ierr = 0
        exit
      end if
    end do

    lam_opt = xb
    e_opt   = fun(lam_opt)
  end subroutine secante_derivada

end module mod_minimizacion