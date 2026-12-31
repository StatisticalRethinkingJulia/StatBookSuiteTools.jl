"""
    loglik(x)
    loglik(f, result)

Pointwise log likelihood, draws × observations, for `lppd`, `psisloo` and `waic`: a matrix is
returned as is; for a `StanResult` or `QuapResult` it is taken from the `log_lik` columns of
its draws (a `vector[N] log_lik` in `generated quantities`; needs `using CmdStan`). For a
DynamicHMC or Turing result, `f(θ)` returns the log likelihood of each observation for the
parameters `θ` of one draw.
"""
loglik(x::AbstractMatrix{<:Real}) = x

export
    loglik
