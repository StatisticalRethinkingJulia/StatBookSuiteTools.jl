using StatBookSuiteTools
using DataFrames, Distributions, Statistics, StatsBase, Random, LinearAlgebra
using Test

# Before a sampler is loaded, an error says which package to load
@testset "Without the samplers" begin
    hint(f, args...) = try
        f(args...)
    catch e
        sprint(showerror, e)
    end
    @test Base.get_extension(StatBookSuiteTools, :CmdStanExt) === nothing
    @test Base.get_extension(StatBookSuiteTools, :DynamicHMCExt) === nothing
    @test Base.get_extension(StatBookSuiteTools, :TuringExt) === nothing
    @test occursin("using CmdStan", hint(compare_with_stan, "m", "", nothing, DataFrame()))
    @test occursin("using CmdStan", hint(cmdstan_info))
    @test occursin("using DynamicHMC", hint(dhmc_sample, identity, nothing))
    @test occursin("using DynamicHMC", hint(OrderedVector, 2))
    @test occursin("using Turing, MCMCChains", hint(turing_sample, nothing))
    @test occursin("using DynamicHMC", hint(dhmc_quap, identity, nothing))
    @test occursin("using Turing, MCMCChains", hint(turing_quap, nothing))
    # The sampler of a table of draws
    post = DataFrame(a = [1.0, 2.0])
    @test_throws "sampler" StatBookSuiteTools.draws_sampler(post)
    metadata!(post, "turing_elapsed", 1.0; style = :note)
    @test StatBookSuiteTools.draws_sampler(post) == "turing"
end

using CmdStan     # loads the CmdStanExt extension; running Stan needs ENV["CMDSTAN"]

@testset "StatBookSuiteTools" begin
    include(joinpath(@__DIR__, "test_functions.jl"))
    include(joinpath(@__DIR__, "test_makie.jl"))
    include(joinpath(@__DIR__, "test_cmdstan.jl"))
    include(joinpath(@__DIR__, "test_dhmc.jl"))
    include(joinpath(@__DIR__, "test_turing.jl"))
end
