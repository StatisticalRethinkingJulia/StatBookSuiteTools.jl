# Sampling with Turing.jl, loaded with `using Turing, MCMCChains`, or with
# `using Turing; using MCMCChains: Chains` where the names of MCMCChains clash.

module TuringExt

using StatBookSuiteTools
using StatBookSuiteTools: flat_names, flat_values, unflatten, summary_df
import StatBookSuiteTools: posterior_df, loglik, pointwise_loglik, turing_sample, draws_array,
    turing_summary, sampler_summary, turing_elapsed, turing_quap, turing_model
using StatBookSuiteTools.DataFrames: DataFrame, metadata!
using StatBookSuiteTools.LinearAlgebra: Symmetric, isposdef, pinv
using StatBookSuiteTools.Random: Random, AbstractRNG, Xoshiro
using StatBookSuiteTools.Statistics: mean
using Turing
using Turing: DynamicPPL
using MCMCChains: Chains, replacenames
import ForwardDiff
import LogDensityProblems
import ReverseDiff

include("tape.jl")
include("sampling.jl")
include("results.jl")
include("quap.jl")
include("regression.jl")

end # module
