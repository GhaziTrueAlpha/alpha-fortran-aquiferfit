program aquiferfit
  use wellfunc, only: theis_s
  use obsio, only: load_obs
  use fitter, only: fit_theis, parameter_uncertainty
  implicit none
  integer :: nargs, i, n, k, unit, rios
  character(len=256) :: arg, data_path, resid_path
  real(8) :: q, r, t_conn, s_conn, t_start, s_start, rmse, mae, bias, nse
  real(8) :: max_abs, mean_obs, sst, sse, pred, res, se_logt, se_logs
  real(8), allocatable :: times(:), draws(:)
  logical :: do_fit, do_resid, ok, fit_ok, ci_ok, has_t, has_s

  q = -1.0d0
  r = -1.0d0
  t_conn = 100.0d0
  s_conn = 1.0d-4
  do_fit = .false.
  do_resid = .false.
  has_t = .false.
  has_s = .false.
  data_path = ''
  resid_path = ''
  nargs = command_argument_count()
  i = 0
  do while (i < nargs)
    i = i + 1
    call get_command_argument(i, arg)
    select case (trim(arg))
    case ('--help', '-h')
      call usage()
      stop 0
    case ('--q')
      call read_real_value('--q', q, ok)
      if (.not. ok) stop 1
    case ('--r')
      call read_real_value('--r', r, ok)
      if (.not. ok) stop 1
    case ('--t')
      call read_real_value('--t', t_conn, ok)
      if (.not. ok) stop 1
      has_t = .true.
    case ('--s')
      call read_real_value('--s', s_conn, ok)
      if (.not. ok) stop 1
      has_s = .true.
    case ('--data')
      call read_text_value('--data', data_path, ok)
      if (.not. ok) stop 1
    case ('--residuals')
      call read_text_value('--residuals', resid_path, ok)
      if (.not. ok) stop 1
      do_resid = .true.
    case ('--fit')
      do_fit = .true.
    case default
      write(*,'(A)') 'error: unknown option '//trim(arg)
      call usage()
      stop 1
    end select
  end do

  if (len_trim(data_path) == 0 .or. q <= 0.0d0 .or. r <= 0.0d0) then
    write(*,'(A)') 'error: --data, --q and --r are required and must be positive'
    call usage()
    stop 1
  end if
  if (has_t .and. t_conn <= 0.0d0) then
    write(*,'(A)') 'error: --t must be positive'
    stop 1
  end if
  if (has_s .and. s_conn <= 0.0d0) then
    write(*,'(A)') 'error: --s must be positive'
    stop 1
  end if
  if (.not. do_fit .and. (.not. has_t .or. .not. has_s)) then
    write(*,'(A)') 'error: forward mode requires both --t and --s (or use --fit)'
    stop 1
  end if

  call load_obs(trim(data_path), times, draws, n, ok)
  if (.not. ok) then
    write(*,'(A)') 'error: could not read positive, strictly increasing observations from '//trim(data_path)
    stop 1
  end if

  t_start = t_conn
  s_start = s_conn
  fit_ok = .false.
  if (do_fit) then
    if (n < 3) then
      write(*,'(A)') 'error: fit mode needs at least 3 observations'
      stop 1
    end if
    call fit_theis(times, draws, n, q, r, t_start, s_start, t_conn, s_conn, rmse, fit_ok)
    if (.not. fit_ok) then
      write(*,'(A)') 'error: parameter fit failed to converge within bounds'
      stop 1
    end if
  end if

  sse = 0.0d0
  mae = 0.0d0
  bias = 0.0d0
  max_abs = 0.0d0
  mean_obs = sum(draws(1:n)) / real(n, 8)
  do k = 1, n
    pred = theis_s(q, t_conn, r, s_conn, times(k) / 1440.0d0)
    res = draws(k) - pred
    sse = sse + res * res
    mae = mae + abs(res)
    bias = bias + res
    max_abs = max(max_abs, abs(res))
  end do
  rmse = sqrt(sse / real(n, 8))
  mae = mae / real(n, 8)
  bias = bias / real(n, 8)
  sst = sum((draws(1:n) - mean_obs) ** 2)
  if (sst > 1.0d-30) then
    nse = 1.0d0 - sse / sst
  else
    nse = 0.0d0
  end if

  write(*,'(A)') 'Theis aquifer test analysis'
  if (do_fit) then
    write(*,'(A)') 'mode: fit'
  else
    write(*,'(A)') 'mode: forward'
  end if
  write(*,'(A,F10.4)') 'Q_m3_per_day: ', q
  write(*,'(A,F10.4)') 'r_m: ', r
  write(*,'(A,I0)') 'observations: ', n
  write(*,'(A,ES14.6)') 'T_m2_per_day: ', t_conn
  write(*,'(A,ES14.6)') 'S: ', s_conn
  write(*,'(A,F9.5)') 'rmse_m: ', rmse
  write(*,'(A,F9.5)') 'mae_m: ', mae
  write(*,'(A,F9.5)') 'bias_m: ', bias
  write(*,'(A,F8.5)') 'nse: ', nse
  write(*,'(A,F9.5)') 'max_abs_resid_m: ', max_abs
  if (do_fit) then
    write(*,'(A)') 'fit_converged: yes'
    call parameter_uncertainty(times, draws, n, q, r, t_conn, s_conn, rmse, se_logt, se_logs, ci_ok)
    if (ci_ok) then
      write(*,'(A,ES14.6)') 'T_ci95_low_m2_per_day: ', 10.0d0 ** (log10(t_conn) - 1.96d0 * se_logt)
      write(*,'(A,ES14.6)') 'T_ci95_high_m2_per_day: ', 10.0d0 ** (log10(t_conn) + 1.96d0 * se_logt)
      write(*,'(A,ES14.6)') 'S_ci95_low: ', 10.0d0 ** (log10(s_conn) - 1.96d0 * se_logs)
      write(*,'(A,ES14.6)') 'S_ci95_high: ', 10.0d0 ** (log10(s_conn) + 1.96d0 * se_logs)
    else
      write(*,'(A)') 'ci95: unavailable'
    end if
  else
    write(*,'(A)') 'fit_converged: n/a'
  end if
  write(*,'(A)') 'time_min,observed_m,predicted_m,residual_m'
  do k = 1, n
    pred = theis_s(q, t_conn, r, s_conn, times(k) / 1440.0d0)
    res = draws(k) - pred
    write(*,'(F10.3,1X,F10.5,1X,F10.5,1X,F10.5)') times(k), draws(k), pred, res
  end do

  if (do_resid) then
    open(newunit=unit, file=trim(resid_path), status='replace', action='write', iostat=rios)
    if (rios /= 0) then
      write(*,'(A)') 'error: cannot open residual file '//trim(resid_path)
      stop 1
    end if
    write(unit,'(A)') 'time_min,observed_m,predicted_m,residual_m'
    do k = 1, n
      pred = theis_s(q, t_conn, r, s_conn, times(k) / 1440.0d0)
      res = draws(k) - pred
      write(unit,'(F10.3,",",F10.5,",",F10.5,",",F10.5)') times(k), draws(k), pred, res
    end do
    close(unit)
    write(*,'(A)') 'residuals_written: '//trim(resid_path)
  end if
contains

  subroutine usage()
    write(*,'(A)') 'usage: aquiferfit --data FILE --q Q --r R [--t T] [--s S] [--fit] [--residuals FILE]'
    write(*,'(A)') '  Q in m3/day, r in m, T in m2/day, S dimensionless; time in minutes.'
  end subroutine usage

  subroutine read_real_value(name, value, ok)
    character(len=*), intent(in) :: name
    real(8), intent(out) :: value
    logical, intent(out) :: ok
    character(len=256) :: buf
    integer :: ios
    ok = .false.
    if (i >= nargs) then
      write(*,'(A)') 'error: missing value for '//trim(name)
      return
    end if
    i = i + 1
    call get_command_argument(i, buf)
    read(buf, *, iostat=ios) value
    if (ios /= 0) then
      write(*,'(A)') 'error: invalid number for '//trim(name)//': '//trim(buf)
      return
    end if
    ok = .true.
  end subroutine read_real_value

  subroutine read_text_value(name, value, ok)
    character(len=*), intent(in) :: name
    character(len=*), intent(out) :: value
    logical, intent(out) :: ok
    ok = .false.
    if (i >= nargs) then
      write(*,'(A)') 'error: missing value for '//trim(name)
      return
    end if
    i = i + 1
    call get_command_argument(i, value)
    ok = len_trim(value) > 0
  end subroutine read_text_value
end program aquiferfit
