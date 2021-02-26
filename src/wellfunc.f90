module wellfunc
  implicit none
  private
  public :: e1, theis_s

  real(8), parameter :: pi = 3.14159265358979323846d0
  real(8), parameter :: euler = 0.57721566490153286061d0
contains

  pure real(8) function e1(u) result(res)
    real(8), intent(in) :: u
    real(8) :: term, s, a, b, c, d, del, h
    integer :: k
    if (u <= 0.0d0) then
      res = huge(1.0d0)
    else if (u > 700.0d0) then
      res = 0.0d0
    else if (u <= 1.0d0) then
      s = -euler - log(u)
      term = 1.0d0
      do k = 1, 200
        term = -term * u / real(k, 8)
        s = s - term / real(k, 8)
        if (abs(term / real(k, 8)) < 1.0d-15 * max(1.0d0, abs(s))) exit
      end do
      res = s
    else
      a = 1.0d0
      b = u + 1.0d0
      c = 1.0d300
      d = 1.0d0 / b
      h = d
      do k = 1, 300
        a = -real(k, 8) * real(k, 8)
        b = b + 2.0d0
        d = 1.0d0 / (a * d + b)
        c = b + a / c
        del = c * d
        h = h * del
        if (abs(del - 1.0d0) < 1.0d-14) exit
      end do
      res = h * exp(-u)
    end if
  end function e1

  pure real(8) function theis_s(q, t_conn, r, s_conn, t_days) result(val)
    real(8), intent(in) :: q, t_conn, r, s_conn, t_days
    real(8) :: u
    if (q <= 0.0d0 .or. t_conn <= 0.0d0 .or. r <= 0.0d0 .or. s_conn <= 0.0d0 .or. t_days <= 0.0d0) then
      val = 0.0d0
      return
    end if
    u = r * r * s_conn / (4.0d0 * t_conn * t_days)
    if (u > 700.0d0) then
      val = 0.0d0
    else
      val = q / (4.0d0 * pi * t_conn) * e1(u)
    end if
  end function theis_s
end module wellfunc
