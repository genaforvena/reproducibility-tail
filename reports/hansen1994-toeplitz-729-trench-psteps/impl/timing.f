c TIMING (rerun patch, not in the archive as shipped)
c
c The archive's timing function calls etime(it) with a scalar, which gfortran
c rejects (the authors' own routine is a placeholder: "Put your local timing
c function here"). This replacement uses the standard cpu_time intrinsic. Timing
c has no effect on PSTEPS, which is the only quantity the claim compares.
c
      real function timing()
      real t
      call cpu_time(t)
      timing = t
      return
      end
