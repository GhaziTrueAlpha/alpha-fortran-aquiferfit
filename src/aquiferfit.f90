program aquiferfit
  use wellfunc, only: theis_s
  use obsio, only: load_obs
  implicit none
  integer :: nargs, i, n, k
  character(len=256) :: arg, data_path, resid_path
  real(8) :: q, r, t_conn, s_conn, pred, res
  real(8), allocatable :: times(:), draws(:)
  logical :: do_fit, do_resid, ok, has_t, has_s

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
  if (.not. has_t .or. .not. has_s) then
    write(*,'(A)') 'error: forward mode requires --t and --s'
    stop 1
  end if
  if (do_fit) then
    write(*,'(A)') 'error: fit mode is not implemented yet'
    stop 1
  end if
  if (t_conn <= 0.0d0 .or. s_conn <= 0.0d0) then
    write(*,'(A)') 'error: T and S must be positive'
    stop 1
  end if

  call load_obs(trim(data_path), times, draws, n, ok)
  if (.not. ok) then
    write(*,'(A)') 'error: could not read observations from '//trim(data_path)
    stop 1
  end if

  write(*,'(A)') 'Theis aquifer test analysis'
  write(*,'(A)') 'mode: forward'
  write(*,'(A,F10.4)') 'Q_m3_per_day: ', q
  write(*,'(A,F10.4)') 'r_m: ', r
  write(*,'(A,I0)') 'observations: ', n
  write(*,'(A,ES14.6)') 'T_m2_per_day: ', t_conn
  write(*,'(A,ES14.6)') 'S: ', s_conn
  write(*,'(A)') 'time_min,observed_m,predicted_m,residual_m'
  do k = 1, n
    pred = theis_s(q, t_conn, r, s_conn, times(k) / 1440.0d0)
    res = draws(k) - pred
    write(*,'(F10.3,1X,F10.5,1X,F10.5,1X,F10.5)') times(k), draws(k), pred, res
  end do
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
