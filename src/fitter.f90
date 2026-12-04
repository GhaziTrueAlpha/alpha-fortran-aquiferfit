module fitter
  use wellfunc, only: theis_s
  implicit none
  private
  public :: fit_theis, parameter_uncertainty
contains

  pure real(8) function pred_log(x, y, t_min, q, r) result(v)
    real(8), intent(in) :: x, y, t_min, q, r
    v = theis_s(q, 10.0d0 ** x, r, 10.0d0 ** y, t_min / 1440.0d0)
  end function pred_log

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

  subroutine parameter_uncertainty(times, draws, n, q, r, t_best, s_best, rmse, se_logt, se_logs, ok)
    real(8), intent(in) :: times(:), draws(:), q, r, t_best, s_best, rmse
    integer, intent(in) :: n
    real(8), intent(out) :: se_logt, se_logs
    logical, intent(out) :: ok
    real(8) :: x, y, h, j1, j2, p_plus, p_minus, a11, a12, a22, det, sigma2
    integer :: i

    ok = .false.
    se_logt = 0.0d0
    se_logs = 0.0d0
    if (n <= 2 .or. rmse < 0.0d0 .or. t_best <= 0.0d0 .or. s_best <= 0.0d0) return
    x = log10(t_best)
    y = log10(s_best)
    h = 1.0d-4
    a11 = 0.0d0
    a12 = 0.0d0
    a22 = 0.0d0
    do i = 1, n
      p_plus = pred_log(x + h, y, times(i), q, r)
      p_minus = pred_log(x - h, y, times(i), q, r)
      j1 = (p_plus - p_minus) / (2.0d0 * h)
      p_plus = pred_log(x, y + h, times(i), q, r)
      p_minus = pred_log(x, y - h, times(i), q, r)
      j2 = (p_plus - p_minus) / (2.0d0 * h)
      a11 = a11 + j1 * j1
      a12 = a12 + j1 * j2
      a22 = a22 + j2 * j2
    end do
    det = a11 * a22 - a12 * a12
    if (det <= 1.0d-18 * max(1.0d0, a11 * a22)) return
    sigma2 = (rmse * rmse * real(n, 8)) / real(n - 2, 8)
    se_logt = sqrt(max(0.0d0, sigma2 * a22 / det))
    se_logs = sqrt(max(0.0d0, sigma2 * a11 / det))
    ok = (se_logt == se_logt .and. se_logs == se_logs)
  end subroutine parameter_uncertainty
end module fitter
