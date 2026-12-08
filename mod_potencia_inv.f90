  module mod_potencia_inv
    use mod_constantes
    implicit none
    private
    ! Exponemos AMBAS: la función rápida (solo E) y la subrutina completa (E + chi)
    public :: energia_potencia_inversa, resolver_potencia_inversa

  contains

    !===========================================================================
    ! 1. FUNCTION: Devuelve SOLO la energía E_sol (para el optimizador de lambda)
    !===========================================================================
    function energia_potencia_inversa(z, V, N, m_eff, eps_r, I1, I2, I3, I4) result(E_sol)
      integer, intent(in)  :: N
      real(dp), intent(in) :: z(N), V(N), m_eff, eps_r, I1, I2(N), I3, I4(N)
      real(dp) :: E_sol
      real(dp) :: chi_temp(N) ! Arreglo temporal que se descarta al salir


      ! SISTEMA DE LA FORMA aX''+ b(ze_chg**2)""X' + q 
      call resolver_potencia_inversa(z, V, N, m_eff, eps_r, I1, I2, I3, I4, E_sol, chi_temp)
    end function energia_potencia_inversa

    !===========================================================================
    ! 2. SUBROUTINE: Calcula y devuelve TANTO E_sol COMO el vector chi(1:N)
    !===========================================================================
    subroutine resolver_potencia_inversa(z, V, N, m_eff, eps_r, I1, I2, I3, I4, E_sol, chi)
      integer, intent(in)   :: N
      real(dp), intent(in)  :: z(N), V(N), m_eff, eps_r, I1, I2(N), I3, I4(N)
      real(dp), intent(out) :: E_sol, chi(N)
      real(dp) :: Ckin, Ccoul, P_i, Q_i, a(N), b(N), c(N), dz, sigma, mult(N), b_star(N), w(N), y(N), E_viejo, tol
      integer :: i, j, max_iter

      Ckin  = (hbar**2)/(2.0_dp*m_eff*m0)
      Ccoul = (e_chg**2)/(4.0_dp*pi*(eps_r*eps_0))
      a     = 0.0_dp
      b     = 0.0_dp
      c     = 0.0_dp
      mult  = 0.0_dp
      b_star= 0.0_dp
      dz    = z(2)-z(1)
      sigma  = minval(V)-50.0_dp
      chi = 0.0_dp
      chi(2:N-1) = 1.0_dp / sqrt(real(N - 2, dp))

      do i = 2, N-1
          P_i    = (-2.0_dp*Ckin*(I2(i)/I1))
          Q_i    = (V(i)-Ckin*(I3/I1)-Ccoul*(I4(i)/I1))
          a(i) = -((Ckin/(dz**2))+(P_i/(2.0_dp*dz)))
          b(i) = (((2.0_dp*Ckin)/(dz**2))+Q_i)
          c(i) = (-(Ckin/(dz**2))+(P_i/(2.0_dp*dz)))
      end do

      call LU(mult, b_star, a, b, c, N, sigma)

      !BARRIDO Ay=X ----> (LU)y=X -----> L(Uy)=x -----> Uy=w 

      E_viejo  = 0.0_dp
      tol      = 1.0e-12_dp
      max_iter = 500 


      do j = 1, max_iter
      w(2) = chi(2)
      do i=3, N-1
          w(i) = chi(i)-mult(i)*w(i-1)
      end do

      y(1) = 0.0_dp
      y(N) = 0.0_dp

      y(N - 1) = w(N - 1) / b_star(N - 1)

      do i = N - 2, 2, -1
          y(i) = (w(i) - c(i) * y(i + 1)) / b_star(i)
      end do

      ! 1. Cociente de Rayleigh en una línea
      E_sol = sigma + dot_product(chi(2:N-1), y(2:N-1)) / dot_product(y(2:N-1), y(2:N-1))

      ! 2. Actualizar chi normalizado en los nodos interiores
      chi(2:N-1) = y(2:N-1) / sqrt(sum(y(2:N-1)**2))

      ! 3. Criterio de parada
      if (abs(E_sol - E_viejo) < tol) exit
      E_viejo = E_sol
      end do
      if (j > max_iter) print *, "Advertencia: Potencia inversa no convergio en", max_iter, "iteraciones."


      chi = chi / sqrt(sum(chi**2) * (z(2) - z(1)))

    end subroutine resolver_potencia_inversa

    subroutine LU(mult, b_star, a, b, c, N, sigma)
      implicit none
      integer, intent(in)   :: N
      real(dp), intent(in)  :: a(N), b(N), c(N), sigma
      real(dp), intent(out) :: mult(N), b_star(N)
      integer :: i

      mult = 0.0_dp
      b_star = 0.0_dp
    ! 1. Desplazamiento: va desde 2 hasta N-1
      do i = 2, N - 1
      b_star(i) = b(i) - sigma
      end do

      ! Verificar el primer pivote (i = 2)
      if (abs(b_star(2)) < 1.0e-15_dp) error stop "Error: pivote nulo en i=2"

      ! 2. Eliminación de Thomas: va desde 3 hasta N-1
      do i = 3, N - 1
      mult(i)   = a(i) / b_star(i - 1)
      b_star(i) = b_star(i) - mult(i) * c(i - 1)
      if (abs(b_star(i)) < 1.0e-15_dp) error stop "Error: pivote nulo en Thomas"
      end do

    end subroutine

  end module mod_potencia_inv