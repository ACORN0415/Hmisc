! Converted from Ratfor 2024-10-26 using ChatGPT and the following request:
! Convert the following Ratfor code to Fortran 2018 using Fortran ISO environment without using module

subroutine rcorr(xx, n, p, itype, dmat, npair, x, y, rx, ry, work, iwork)
    use ISO_FORTRAN_ENV
    implicit none
    integer, intent(in) :: n, p, itype
    real(REAL64), intent(in) :: xx(n, p)
    real(REAL64), intent(out) :: dmat(p, p)
    integer, intent(out) :: npair(p, p)
    real(REAL64), intent(out) :: x(n), y(n), rx(n), ry(n), work(n)
    integer, intent(out) :: iwork(n)
    real(REAL64), allocatable :: centered(:, :), variance(:)
    integer :: slot(p), full_columns, allocation_status
    real(REAL64) :: meanx, meany, vx, vy, covariance
    integer :: i, j, k, m, ci, cj
    real(REAL64), parameter :: nab = 1.0e49_real64   ! signifies missing value
    real(REAL64), parameter :: no_correlation = 1.0e50_real64

    ! Only pairs of complete columns share exactly the same observation set.
    ! Center (and, for Spearman, rank) those columns once.
    slot = 0
    full_columns = 0
    do i = 1, p
      dmat(i, i) = 1.0_real64
      npair(i, i) = count(xx(:, i) < nab)
      if (npair(i, i) == n) then
        full_columns = full_columns + 1
        slot(i) = full_columns
      end if
    end do

    if (full_columns >= 2 .and. n >= 2) then
      allocate(centered(n, full_columns), variance(full_columns), stat=allocation_status)
      if (allocation_status /= 0) slot = 0
    else
      slot = 0
    end if

    !$omp parallel default(none) &
    !$omp shared(xx, n, p, itype, dmat, npair, slot, centered, variance) &
    !$omp private(i, j, k, m, ci, cj, x, y, rx, ry, work, iwork, meanx, meany, vx, vy, covariance)
    !$omp do schedule(static)
    do i = 1, p
      ci = slot(i)
      if (ci == 0) cycle
      x = xx(:, i)
      if (itype == 2) then
        call rank(n, x, work, iwork, rx)
        x = rx
      end if
      meanx = sum(x) / real(n, REAL64)
      centered(:, ci) = x - meanx
      variance(ci) = sum(centered(:, ci) ** 2)
    end do
    !$omp end do

    !$omp do schedule(dynamic)
    do i = 1, p - 1
      ci = slot(i)
      do j = i + 1, p
        cj = slot(j)
        covariance = no_correlation
        if (ci > 0 .and. cj > 0) then
          m = n
          vx = variance(ci)
          vy = variance(cj)
          if (vx /= 0.0_real64 .and. vy /= 0.0_real64) then
            covariance = sum(centered(:, ci) * centered(:, cj)) / sqrt(vx * vy)
          end if
        else
          ! Pack both columns in one pass, keeping observation order.
          m = 0
          do k = 1, n
            if (xx(k, i) < nab .and. xx(k, j) < nab) then
              m = m + 1
              x(m) = xx(k, i)
              y(m) = xx(k, j)
            end if
          end do
          if (m >= 2) then
            if (itype == 2) then
              call rank(m, x, work, iwork, rx)
              call rank(m, y, work, iwork, ry)
              x(1:m) = rx(1:m)
              y(1:m) = ry(1:m)
            end if
            meanx = sum(x(1:m)) / real(m, REAL64)
            meany = sum(y(1:m)) / real(m, REAL64)
            x(1:m) = x(1:m) - meanx
            y(1:m) = y(1:m) - meany
            vx = sum(x(1:m) ** 2)
            vy = sum(y(1:m) ** 2)
            if (vx /= 0.0_real64 .and. vy /= 0.0_real64) then
              covariance = sum(x(1:m) * y(1:m)) / sqrt(vx * vy)
            end if
          end if
        end if
        dmat(i, j) = covariance
        dmat(j, i) = covariance
        npair(i, j) = m
        npair(j, i) = m
      end do
    end do
    !$omp end do
    !$omp end parallel
end subroutine rcorr
