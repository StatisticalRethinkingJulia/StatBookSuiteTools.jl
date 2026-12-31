# The methods of the generic functions for CmdStan.jl results, and the comparison of a
# DynamicHMC or Turing translation with Stan. Loaded with `using CmdStan`.

module CmdStanExt

using StatBookSuiteTools
import StatBookSuiteTools: posterior_df, fit_summary, distr, loglik, compare_with_stan,
    cmdstan_info, incomplete_chains, chains_df
using StatBookSuiteTools: draws_sampler, suite_versions
using StatBookSuiteTools.DataFrames
using StatBookSuiteTools.Distributions: Normal, MvNormal
using CmdStan

"""
    posterior_df(fit::StanResult; nested = false) -> DataFrame
    posterior_df(q::QuapResult) -> DataFrame

The draws as a `DataFrame` with one column per program variable element
(`"mu"`, `"b.1"`, …), chains stacked: `DataFrame(fit)` without the `chain`,
`draw` and `__` columns.

With `nested = true` there is one column per program variable instead, and a
container variable's value in each row is its array for that draw.

Chains with fewer draws than asked for (a chain that stopped early, or failed
in a run with `throw_on_error = false`) are left out, with a warning; with
complete chains this is `DataFrame(fit)` as it is.

For a `QuapResult` these are the draws of the quadratic approximation
(CmdStan's Laplace draws at the mode).

### Example
```julia
fit = stan(m, Sample(); data)
post = posterior_df(fit)
model_summary(post, [:a, :b, :sigma])
```
"""
function posterior_df(fit::StanResult; nested::Bool = false)
    if nested
        left_out = incomplete_chains(fit)
        isempty(left_out) || error("`$(fit.model.name)`: `nested = true` needs complete chains, " *
            "but chains $left_out have fewer draws than asked for")
        return DataFrame([name => (ndims(v) == 1 ? v : collect.(eachslice(v; dims = 1)))
            for (name, v) in pairs(stan_variables(fit))])
    end
    df = chains_df(fit)
    select!(df, Not(Cols(:chain, :draw, r"__$")))
end

# The chains of a Sample run that have all their draws, and the number of
# draws of every chain. A chain can stop early (fewer draws) or fail (none);
# CmdStan.jl's readers then refuse the whole result, so `chains_df` reads the
# complete chains only.
function complete_chains(fit::StanResult)
    csvs = CmdStan.stan_csvs(fit)
    n = [length(CmdStan.draw_rows(fit, c)) for c in csvs]
    fit.method isa Sample || return collect(eachindex(csvs)), n
    expected = maximum(cld(get(c.config, "sample.num_samples", 0), get(c.config, "sample.thin", 1))
        for c in csvs)
    expected > 0 || (expected = maximum(n))
    findall(==(expected), n), n
end

function incomplete_chains(fit::StanResult)
    keep, n = complete_chains(fit)
    setdiff(eachindex(n), keep)
end

# DataFrame(fit), with the `chain` and `draw` columns, of the complete chains
# only; warns when chains are left out.
function chains_df(fit::StanResult)
    keep, n = complete_chains(fit)
    length(keep) == length(n) && return DataFrame(fit)
    isempty(keep) && error("`$(fit.model.name)`: no Stan chain is complete (draws per chain: $n)")
    @warn "`$(fit.model.name)`: using Stan chains $keep only; draws per chain: $n"
    csvs = CmdStan.stan_csvs(fit)
    blocks = [csvs[i].data[CmdStan.draw_rows(fit, csvs[i]), :] for i in keep]
    df = DataFrame(reduce(vcat, blocks), CmdStan.column_names(fit))
    insertcols!(df, 1, :chain => reduce(vcat, [fill(i, size(b, 1)) for (i, b) in zip(keep, blocks)]),
        :draw => reduce(vcat, [1:size(b, 1) for b in blocks]))
end
posterior_df(q::QuapResult) = posterior_df(q.laplace)

function fit_summary(fit::StanResult, pars = nothing; kwargs...)
    df = DataFrame(stan_summary(fit; kwargs...))
    isnothing(pars) && return df
    want = string.(pars)
    keep = [any(p -> n == p || startswith(n, p * "["), want) for n in df.name]
    df[keep, :]
end

"""
    distr(q::QuapResult)

The quadratic approximation as a Distributions.jl distribution: `Normal`
for a model with one parameter, otherwise `MvNormal` over `q.names`
(in that order).

### Example
```julia
q = quap(m; data, init)
lines!(x, pdf.(distr(q), x))
```
"""
function distr(q::QuapResult)
    length(q.mode) == 1 && return Normal(q.mode[1], sqrt(q.vcov[1, 1]))
    MvNormal(q.mode, (q.vcov + q.vcov') / 2)
end

# Pointwise log likelihood of a fit, from its `log_lik` columns (see `loglik`)
loglik(fit::Union{StanResult, QuapResult}) = Matrix(select(posterior_df(fit), r"^log_lik"))

# Run the Stan version of a model next to its DynamicHMC or Turing translation
function compare_with_stan(name::AbstractString, prog::AbstractString, data, post::DataFrame; kwargs...)
    stan_name = replace(name, r"[^A-Za-z0-9_]" => "_") * "s"
    compile_s = @elapsed sm = StanModel(stan_name, prog)
    compare_with_stan(name, sm, data, post; compile_s, kwargs...)
end

function compare_with_stan(name::AbstractString, sm::StanModel, data, post::DataFrame;
        sampler = nothing, method = Sample(), params = Symbol.(names(post)), compile_s = 0.0,
        kwargs...)
    label = isnothing(sampler) ? draws_sampler(post) : string(sampler)
    label in ("dhmc", "turing") ||
        throw(ArgumentError("`sampler` must be \"dhmc\" or \"turing\", not \"$label\""))
    elapsed = label == "dhmc" ? dhmc_elapsed(post) : turing_elapsed(post)
    stan_s = @elapsed fit = stan(sm, method; data, kwargs...)
    comparison = insertcols!(compare_posteriors(post, posterior_df(fit), params;
        labels = (label, "stan")), 1, :model => name)
    chains_s = sum(t -> get(t, "Total", get(t, "Warm-up", 0.0) + get(t, "Sampling", 0.0)),
        stan_metadata(fit).timing; init = 0.0)
    timing = (; :model => String(name), Symbol(label, "_s") => elapsed, :stan_s => stan_s,
        :stan_chains_s => chains_s, :stan_compile_s => compile_s)
    (; comparison, timing, fit, model = sm, dropped_chains = incomplete_chains(fit))
end

function cmdstan_info()
    home = try cmdstan_home() catch; nothing end
    (; suite_versions()...,
     statbooksuitetools = pkgversion(StatBookSuiteTools),
     cmdstan_jl = pkgversion(CmdStan),
     cmdstan_home = home,
     cmdstan_version = isnothing(home) ? nothing : cmdstan_version(home))
end

end # module
