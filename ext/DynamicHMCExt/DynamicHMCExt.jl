# Sampling with DynamicHMC.jl, loaded with `using DynamicHMC`.

module DynamicHMCExt

using StatBookSuiteTools
using StatBookSuiteTools: flat_names, flat_values, unflatten, summary_df
import StatBookSuiteTools: posterior_df, loglik, pointwise_loglik, dhmc_sample, draws_array,
    dhmc_summary, tree_summary, dhmc_quap, transformation, OrderedVector, as_interval
using StatBookSuiteTools.DataFrames: DataFrame, metadata!
using StatBookSuiteTools.Random: Random, AbstractRNG
using DynamicHMC, LogDensityProblems, TransformVariables, TransformedLogDensities
using LogDensityProblemsAD: ADgradient
import ForwardDiff
import ReverseDiff
import Optim

include("sampling.jl")
include("results.jl")
include("quap.jl")
include("transformations.jl")

transformation(m::Regression) =
    as(NamedTuple{(:a, keys(m.x)..., :sigma)}((asℝ, map(_ -> asℝ, values(m.x))..., asℝ₊)))

end # module
