module fitter
  use wellfunc, only: theis_s
  implicit none
  private
  public :: fit_theis
contains

  pure real(8) function rmse_for(x, y, times, draws, n, q, r) result(v)
    real(8), intent(in) :: x, y
    real(8), intent(in) :: times(:), draws(:)
    integer, intent(in) :: n
    real(8), intent(in) :: q, r
    real(8) :: t_conn, s_conn, pred, se
    integer :: i
    t_conn = 10.0d0 ** x
    s_conn = 10.0d0 ** y
    se = 0.0d0
    do i = 1, n
      pred = theis_s(q, t_conn, r, s_conn, times(i) / 1440.0d0)
      if (pred /= pred .or. abs(pred) > 1.0d12) then
        v = huge(1.0d0)
        return
      end if
      se = se + (draws(i) - pred) ** 2
    end do
    v = sqrt(se / real(n, 8))
  end function rmse_for

  subroutine fit_theis(times, draws, n, q, r, t0, s0, t_best, s_best, rmse, ok)
    real(8), intent(in) :: times(:), draws(:)
    integer, intent(in) :: n
    real(8), intent(in) :: q, r, t0, s0
    real(8), intent(out) :: t_best, s_best, rmse
    logical, intent(out) :: ok
    real(8), parameter :: xmin = -3.0d0, xmax = 5.0d0, ymin = -8.0d0, ymax = 0.0d0
    real(8) :: x, y, sx, sy, best, trial, tx, ty
    integer :: iter, d
    logical :: improved

    ok = .false.
    t_best = t0
    s_best = s0
    rmse = huge(1.0d0)
    x = min(xmax, max(xmin, log10(max(t0, 1.0d-3))))
    y = min(ymax, max(ymin, log10(max(s0, 1.0d-8))))
    sx = 0.75d0
    sy = 0.75d0
    best = rmse_for(x, y, times, draws, n, q, r)
    if (best >= huge(1.0d0)) return

    do iter = 1, 800
      improved = .false.
      do d = 1, 4
        tx = x
        ty = y
        select case (d)
        case (1)
          tx = min(xmax, max(xmin, x + sx))
        case (2)
          tx = min(xmax, max(xmin, x - sx))
        case (3)
          ty = min(ymax, max(ymin, y + sy))
        case (4)
          ty = min(ymax, max(ymin, y - sy))
        end select
        if (tx == x .and. ty == y) cycle
        trial = rmse_for(tx, ty, times, draws, n, q, r)
        if (trial < best - 1.0d-14) then
          x = tx
          y = ty
          best = trial
          improved = .true.
        end if
      end do
      if (.not. improved) then
        sx = sx * 0.5d0
        sy = sy * 0.5d0
        if (max(sx, sy) < 1.0d-8) exit
      end if
    end do

    t_best = 10.0d0 ** x
    s_best = 10.0d0 ** y
    rmse = best
    ok = best < huge(1.0d0)
  end subroutine fit_theis
end module fitter
