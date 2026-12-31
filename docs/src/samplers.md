# Using a sampler

The code for each sampler is a [package extension](https://pkgdocs.julialang.org/v1/creating-packages/#Conditional-loading-of-code-in-packages-(Extensions)). It loads when the packages of the sampler are loaded next to StatBookSuiteTools.jl, or next to the package of a book suite, which loads StatBookSuiteTools.jl.

| Sampler | Load with | Adds |
|:--|:--|:--|
| CmdStan.jl | `using CmdStan` | `posterior_df`, `fit_summary`, `distr` and `loglik` for Stan results, `compare_with_stan`, `cmdstan_info` |
| DynamicHMC.jl | `using DynamicHMC, TransformVariables` | `dhmc_sample`, `dhmc_quap`, `posterior_df`, `loglik` and `pointwise_loglik` of their results, `dhmc_summary`, `tree_summary`, `OrderedVector`, `as_interval` |
| Turing.jl | `using Turing, MCMCChains` | `turing_sample`, `turing_quap`, `posterior_df`, `loglik` and `pointwise_loglik` of their results, `turing_summary`, `sampler_summary` |

`using Turing` with `using MCMCChains: Chains` is enough too. Use that when a name of MCMCChains clashes with one of your own, such as `rhat`.

The examples fit a regression to simulated data:

```julia
using StatBookSuiteTools, DataFrames, Distributions

x = range(-2, 2; length = 100)
y = 1.5 .+ 0.8 .* x .+ 0.6 .* randn(100)
```

## CmdStan.jl

```julia
using CmdStan

model = StanModel("regression", "
    data { int N; vector[N] x; vector[N] y; }
    parameters { real a; real b; real<lower=0> sigma; }
    model { y ~ normal(a + b * x, sigma); }")

fit = stan(model, Sample(); data = (N = 100, x, y))
post = posterior_df(fit)
model_summary(post, [:a, :b, :sigma])
```

`posterior_df` leaves out chains that stopped early or failed, with a warning.

## DynamicHMC.jl

The model is a function that returns the log density for the parameters `θ`. The transformation has their constraints.

```julia
using DynamicHMC, TransformVariables

model(θ) = sum(logpdf.(Normal.(θ.a .+ θ.b .* x, θ.sigma), y))
t = as((a = asℝ, b = asℝ, sigma = asℝ₊))

r = dhmc_sample(model, t)
dhmc_summary(r)
post = posterior_df(r)
```

As in Stan, a chain starts at a random point between -2 and 2 on the unconstrained scale, and a step to values where the model throws a `DomainError` is rejected.

## Turing.jl

```julia
using Turing, MCMCChains

@model function regression(y, x)
    a ~ Flat()
    b ~ Flat()
    sigma ~ FlatPos(0.0)
    for i in eachindex(y)
        y[i] ~ Normal(a + b * x[i], sigma)
    end
end

chn = turing_sample(regression(y, x))
turing_summary(chn)
post = posterior_df(chn)
```

Turing keeps the last warmup transition as the first draw of a chain. `turing_sample` leaves it out, as Stan does.

## Comparing with Stan

After `using CmdStan`, `compare_with_stan` runs the Stan version of a model and puts its posterior next to DynamicHMC or Turing draws; see [`compare_with_stan`](@ref).
