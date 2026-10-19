module obsio
  implicit none
  private
  public :: load_obs
  integer, parameter :: max_obs = 10000
contains

  subroutine load_obs(path, times, draws, n, ok)
    character(len=*), intent(in) :: path
    real(8), allocatable, intent(out) :: times(:), draws(:)
    integer, intent(out) :: n
    logical, intent(out) :: ok
    integer :: unit, ios, i
    character(len=512) :: line
    real(8) :: tb(max_obs), db(max_obs), t, s
    logical :: seen

    ok = .false.
    n = 0
    open(newunit=unit, file=path, status='old', action='read', iostat=ios)
    if (ios /= 0) then
      allocate(times(0), draws(0))
      return
    end if
    seen = .false.
    do
      read(unit, '(A)', iostat=ios) line
      if (ios /= 0) exit
      line = adjustl(line)
      if (len_trim(line) == 0) cycle
      if (line(1:1) == '#') cycle
      do i = 1, len_trim(line)
        if (line(i:i) == ',') line(i:i) = ' '
      end do
      read(line, *, iostat=ios) t, s
      if (ios /= 0) then
        if (.not. seen) cycle
        close(unit)
        allocate(times(0), draws(0))
        return
      end if
      if (t <= 0.0d0 .or. s < 0.0d0) then
        close(unit)
        allocate(times(0), draws(0))
        return
      end if
      if (n > 0) then
        if (t <= tb(n)) then
          close(unit)
          allocate(times(0), draws(0))
          return
        end if
      end if
      seen = .true.
      n = n + 1
      if (n > max_obs) then
        close(unit)
        n = 0
        allocate(times(0), draws(0))
        return
      end if
      tb(n) = t
      db(n) = s
    end do
    close(unit)
    if (n == 0) then
      allocate(times(0), draws(0))
      return
    end if
    allocate(times(n), draws(n))
    times = tb(1:n)
    draws = db(1:n)
    ok = .true.
  end subroutine load_obs
end module obsio
