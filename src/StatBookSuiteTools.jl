"""
    StatBookSuiteTools

The code that the book suites share: ARMModeling.jl, BayesianWorkflow.jl,
RegressionAndOtherStories.jl and StatisticalRethinking.jl, with their notebook projects.

It holds functions that at least two of the suites use: summaries of draws, log probabilities,
model comparison and plots. The notebooks don't load it themselves: each suite's package loads
it and exports the functions that its notebooks need.

The code for each sampler and the plotting functions live in package extensions, which load
with these packages:

* `using CmdStan`: `posterior_df`, `fit_summary`, `distr` and `loglik` for CmdStan.jl results,
  `compare_with_stan`, `cmdstan_info`;
* `using DynamicHMC`: `dhmc_sample`, `dhmc_quap` and the functions for their results;
* `using Turing, MCMCChains`: `turing_sample`, `turing_quap` and the functions for their results;
* `using Makie` or `using CairoMakie`: `trankplot`, `plot_chains`.
"""
module StatBookSuiteTools

using DataFrames, Distributions
using StatsBase, Statistics, Random, LinearAlgebra

using KernelDensity: KernelDensity
using PSIS: PSIS
using MCMCDiagnosticTools: ess_rhat
using StatsFuns: logistic, logsumexp, log1pexp, softmax, logaddexp, log1mexp
using SpecialFunctions: loggamma, logabsbinomial
using CategoricalArrays: CategoricalArrays
using DocStringExtensions: SIGNATURES

"""
Default figure size used by the plotting functions and the notebooks.
"""
default_figure_resolution = (1100, 600)

"""
    jitter(x, j = 0.5)

`x` plus a random draw from `Uniform(-j, j)`, to spread overlapping points in a
plot.
"""
jitter(x, j = 0.5) = x + rand(Uniform(-j, j))

# Generic functions the sampler extensions add methods to
include("interface.jl")

include("general/hpdi.jl")
include("general/link.jl")
include("general/simulate.jl")
include("general/model_summary.jl")
include("general/summary_value.jl")
include("general/scale.jl")
include("general/compare_posteriors.jl")
include("general/layout.jl")

# Log probabilities and model comparison
include("loo/lpmf.jl")
include("loo/lppd.jl")
include("loo/psis.jl")
include("loo/loglik.jl")
include("loo/sample_dataframe.jl")

# Functions of the sampler extensions: stubs, and what needs no sampler package
include("samplers/draws.jl")
include("samplers/dhmc.jl")
include("samplers/turing.jl")
include("samplers/quap.jl")
include("samplers/regression.jl")
include("samplers/stan.jl")

include("plotting/ellipse.jl")
# Internal utilities for the plotting extension
include("plotting/bin_vector.jl")
include("plotting/rank_vector.jl")
# Function stubs filled in by the Makie extension
include("plotting/stubs.jl")

function __init__()
    Base.Experimental.register_error_hint(extension_error_hint, MethodError)
end

export
    jitter,
    default_figure_resolution,
    logistic,
    logsumexp,
    log1pexp,
    softmax,
    logaddexp,
    log1mexp,
    summary_value,
    notebook_layout,
    binomial_logit_lpmf,
    poisson_log_lpmf,
    categorical_logit_lpmf,
    neg_binomial_2_log_lpmf,
    ordered_logistic_lpmf

end # module
