# Generic functions that the notebooks of every suite call. Their methods are in the
# extension of each sampler: CmdStanExt (`using CmdStan`), DynamicHMCExt (`using DynamicHMC`)
# and TuringExt (`using Turing, MCMCChains`).

"""
    posterior_df(result) -> DataFrame

The draws of `result` as a `DataFrame` with one column per parameter element
(`"mu"`, `"b.1"`, …), chains stacked. `model_summary`, `compare_posteriors` and the
plotting functions work on this layout.

Methods:
* `StanResult`, `QuapResult`: the CmdStanExt extension (`using CmdStan`).
* `DHMCResult`: the DynamicHMCExt extension (`using DynamicHMC`).
* `Chains`: the TuringExt extension (`using Turing, MCMCChains`).
* `DHMCQuap`, `TuringQuap`: draws from the quadratic approximation.
"""
function posterior_df end

"""
    fit_summary(fit::StanResult, pars = nothing; kwargs...) -> DataFrame

CmdStan's `stansummary` of `fit` as a `DataFrame`, restricted to `pars`
(Symbols or Strings) when given. A name selects the scalar of that name and
every element of a container (`:b` selects `"b[1]"`, `"b[2]"`, …). Names
that are not in the summary are ignored. Keywords go to `stan_summary`
(e.g. `percentiles = [5.5, 50, 94.5]`).

Defined by the CmdStanExt extension: needs `using CmdStan`.
"""
function fit_summary end

"""
    distr(q)

A quadratic approximation as a Distributions.jl distribution: `Normal` for a
model with one parameter, otherwise `MvNormal` over the parameters of `q` (in
the order of `q`'s names).

Methods:
* `QuapResult`: the CmdStanExt extension (`using CmdStan`).
* `DHMCQuap`, `TuringQuap`: the results of `dhmc_quap` and `turing_quap`.

### Example
```julia
q = quap(m; data, init)
lines!(x, pdf.(distr(q), x))
```
"""
function distr end

"""
    pointwise_loglik(f, result) -> Matrix{Float64}

The pointwise log likelihood, draws × observations, for PSIS and WAIC: row `s` is that of
draw `s`. For a DynamicHMC result, `f(θ)` returns the log likelihood of each observation; for
a Turing result, the first argument is the Turing model. The methods are in the DynamicHMCExt
extension (`using DynamicHMC`) and the TuringExt extension (`using Turing, MCMCChains`).

[`loglik`](@ref)`(f, result)` computes it from a function `f(θ)` for both samplers.
"""
function pointwise_loglik end

"""
    incomplete_chains(fit::StanResult) -> Vector{Int}

The chains of a CmdStan.jl `Sample` run with fewer draws than asked for (a chain that stopped
early, or failed in a run with `throw_on_error = false`). `posterior_df(fit)` leaves them out,
with a warning; `compare_with_stan` reports them as `dropped_chains`.

Needs `using CmdStan`.
"""
function incomplete_chains end

# `DataFrame(fit)` of the complete chains of a `StanResult`, with the `chain` and `draw`
# columns; for the extensions of the suites. The method is in the CmdStanExt extension.
function chains_df end

# The functions whose methods are in an extension, with the packages that load it
const EXTENSION_FUNCTIONS = (
    CmdStanExt = ("CmdStan.jl", "using CmdStan",
        (:posterior_df, :fit_summary, :distr, :loglik, :compare_with_stan, :cmdstan_info,
         :incomplete_chains, :chains_df)),
    DynamicHMCExt = ("DynamicHMC.jl", "using DynamicHMC",
        (:posterior_df, :loglik, :pointwise_loglik, :dhmc_sample, :draws_array, :dhmc_summary,
         :tree_summary, :dhmc_quap, :transformation, :OrderedVector, :as_interval)),
    TuringExt = ("Turing.jl", "using Turing, MCMCChains",
        (:posterior_df, :loglik, :pointwise_loglik, :turing_sample, :draws_array,
         :turing_summary, :sampler_summary, :turing_elapsed, :turing_quap, :turing_model)),
)

# A MethodError for a function of an extension that isn't loaded says how to load it. The
# functions of the suites (`parentmodule`) are not in the table: a suite with extension
# functions of its own registers its own hint.
function extension_error_hint(io, exc, argtypes, kwargs)
    f = exc.f
    f isa Function && parentmodule(f) === (@__MODULE__) || return
    for (ext, (package, load, functions)) in pairs(EXTENSION_FUNCTIONS)
        nameof(f) in functions && Base.get_extension((@__MODULE__), ext) === nothing || continue
        print(io, "\n$(nameof(f)) has methods for $package once it is loaded: run `$load` first.")
    end
end

export
    posterior_df,
    fit_summary,
    distr,
    pointwise_loglik,
    incomplete_chains
