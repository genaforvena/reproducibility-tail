! GNU Fortran no longer exports the external helper symbols used by LANZ's
! historical MAX source translator. These wrappers preserve the documented
! command-line and blank-padding behavior without changing LANZ source.
module lanz_legacy_runtime
  use iso_c_binding, only: c_char, c_int, c_size_t
  implicit none
contains
  integer(c_int) function lanz_iargc() bind(C, name="iargc_")
    lanz_iargc = command_argument_count()
  end function

  subroutine lanz_getarg(index, value, value_len) bind(C, name="getarg_")
    integer(c_int), intent(in) :: index
    character(kind=c_char), intent(out) :: value(*)
    integer(c_size_t), value, intent(in) :: value_len
    character(len=4096) :: arg
    integer :: status, arg_len, i, limit

    call get_command_argument(index, arg, status=status, length=arg_len)
    limit = min(int(value_len), len(arg))
    do i = 1, limit
      if (i <= arg_len .and. status == 0) then
        value(i) = arg(i:i)
      else
        value(i) = ' '
      end if
    end do
  end subroutine

  integer(c_int) function lanz_lnblnk(value, value_len) bind(C, name="lnblnk_")
    character(kind=c_char), intent(in) :: value(*)
    integer(c_size_t), value, intent(in) :: value_len
    integer :: i

    lanz_lnblnk = 0
    do i = int(value_len), 1, -1
      if (value(i) /= ' ') then
        lanz_lnblnk = i
        return
      end if
    end do
  end function
end module
