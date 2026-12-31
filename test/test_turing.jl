# The Turing extension, loaded as in a Turing notebook
module TuringTests

using StatBookSuiteTools, Turing, MCMCChains, Test
using Turing.Bijectors: ordered
using DataFrames, Distributions, Statistics, LinearAlgebra
using Random: Random, Xoshiro
using CmdStan: CmdStan, StanModel     # for compare_with_stan

# A regression with flat priors on simulated data: the posterior means are those of least squares
const X_REG = range(-2, 2; length = 200)
const Y_REG = 1.5 .+ 0.8 .* X_REG .+ 0.6 .* randn(Xoshiro(11), 200)
const LS = [ones(200) X_REG] \ Y_REG
const S_REG = std(Y_REG .- LS[1] .- LS[2] .* X_REG)

@test Base.get_extension(StatBookSuiteTools, :TuringExt) !== nothing

@model function test_model(y)
    mu ~ Normal(0, 5)
    sigma ~ Exponential(1)
    b ~ filldist(Normal(0, 1), 2)
    for i in eachindex(y)
        y[i] ~ Normal(mu, sigma)
    end
end

const RD = NUTS(1000, 0.8; adtype = AutoReverseDiff(; compile = true))

@testset "Turing.jl helpers" begin
    m = test_model(randn(Xoshiro(1), 50) .+ 3)
    chn = turing_sample(m; ndraws = 500, nchains = 2, rng = Xoshiro(1))
    post = posterior_df(chn)

    @testset "posterior_df" begin
        @test chn isa Chains
        @test names(post) == ["mu", "sigma", "b.1", "b.2"]
        @test nrow(post) == 1000
        @test mean(post.mu) ≈ 3 atol = 0.5
        @test all(post.sigma .> 0)
        A = draws_array(chn)
        @test size(A) == (500, 2, 4)
        @test post.sigma == vec(A[:, :, 2])      # chains stacked
        @test post.mu[501:1000] == vec(chn[:mu].data[:, 2])
    end

    @testset "posterior_df with added quantities" begin
        p2 = posterior_df(θ -> (total = θ.mu + θ.b[1], S = θ.sigma .* [1 2; 3 4]), chn)
        @test names(p2) == [names(post); "total"; "S.1.1"; "S.2.1"; "S.1.2"; "S.2.2"]
        @test p2[:, names(post)] == post
        @test p2.total ≈ post.mu .+ post[:, "b.1"]
        @test p2[:, "S.2.1"] ≈ 3 .* post.sigma
        @test turing_elapsed(p2) == turing_elapsed(chn)
        # Matrix parameters, also with 10 or more elements, and a vector with one element
        x = reshape(collect(1.0:24.0), 2, 12)
        mat = Chains(reshape(x, 2, 12, 1), [["S[$i, $j]" for j in 1:4 for i in 1:2]; ["v[1]", "L.L[1, 1]", "L.L[2, 1]", "L.L[2, 2]"]])
        θ = Base.get_extension(StatBookSuiteTools, :TuringExt).parameter_tuples(mat)[2]
        @test keys(θ) == (:S, :v, :L)
        @test θ.S == [2 6 10 14; 4 8 12 16] && θ.v == [18] && θ.L == [20 0; 22 24]
    end

    @testset "nested posterior_df" begin
        pn = posterior_df(chn; nested = true)
        @test names(pn) == ["mu", "sigma", "b"]
        @test pn.mu == post.mu
        @test last.(pn.b) == post[:, "b.2"]
        @test turing_elapsed(pn) == turing_elapsed(chn)
    end

    @testset "loglik" begin
        y = m.args.y
        ll = loglik(θ -> logpdf.(Normal(θ.mu, θ.sigma), y), chn)
        @test size(ll) == (1000, 50)
        @test ll[:, 7] ≈ logpdf.(Normal.(post.mu, post.sigma), y[7])
        @test isfinite(waic(ll).WAIC) && isfinite(psisloo(ll)[1])
    end

    @testset "elapsed time" begin
        @test turing_elapsed(chn) > 0
        @test turing_elapsed(post) == turing_elapsed(chn)
        @test turing_elapsed(post[:, ["mu", "sigma"]]) == turing_elapsed(chn)
        @test ismissing(turing_elapsed(DataFrame(mu = [1.0])))
    end

    @testset "summaries" begin
        s = turing_summary(chn)
        @test s.parameters == names(post)
        @test all(s.rhat .< 1.05)
        ss = sampler_summary(chn)
        @test nrow(ss) == 2 && all(0 .< ss.acceptance_rate .<= 1)
        # The same from a table of draws, also with a computed column
        ps = copy(post)
        @test Matrix(turing_summary(ps; nchains = 2)[:, 2:end]) ≈ Matrix(s[:, 2:end])
        @test turing_summary(chn, [:b, :mu]) == s[[3, 4, 1], :]
        @test turing_summary(ps, ["b.2"]; nchains = 2).parameters == ["b.2"]
        ps.two_mu = 2 .* ps.mu
        @test last(turing_summary(ps; nchains = 2).mean) ≈ 2 * s.mean[1]
    end

    @testset "names" begin
        # As in CmdStan
        stan_name = Base.get_extension(StatBookSuiteTools, :TuringExt).stan_name
        @test stan_name(Symbol("b[2]")) == "b.2"
        @test stan_name("S[1, 2]") == "S.1.2"
        @test stan_name(:sigma) == "sigma"
        @test stan_name("L.L[2, 1]") == "L.2.1"
    end

    @testset "init" begin
        # Two modes far apart: a chain stays in the one where it starts
        @model function modes()
            mu ~ Flat()
            @addlogprob! log(pdf(Normal(-20, 1), mu) + pdf(Normal(20, 1), mu))
        end
        for start in (-20.0, 20.0)
            ci = turing_sample(modes(); ndraws = 200, nchains = 2, rng = Xoshiro(3), init = (; mu = start))
            @test size(ci, 3) == 2
            @test all(sign.(posterior_df(ci).mu) .== sign(start))
        end
        # Starting values for each chain
        ci = turing_sample(modes(); ndraws = 200, nchains = 2, rng = Xoshiro(3), init = [(; mu = -20.0), (; mu = 20.0)])
        @test sign.(vec(mean(draws_array(ci)[:, :, 1]; dims = 1))) == [-1, 1]
        @test_throws ArgumentError turing_sample(modes(); nchains = 2, init = [(; mu = 1.0)])
        # Stan's `init = 0.1`
        ci = turing_sample(m; ndraws = 100, nchains = 2, rng = Xoshiro(2), init = InitFromUniform(-0.1, 0.1))
        @test mean(posterior_df(ci).mu) ≈ 3 atol = 0.5
    end

    @testset "ReverseDiff" begin
        rf = turing_summary(turing_sample(m; rng = Xoshiro(3)))
        rr = turing_summary(turing_sample(m; rng = Xoshiro(3), sampler = RD))
        @test maximum(abs.(rr.mean .- rf.mean) ./ rf.std) < 0.15
        # A compiled tape is not valid for a model with a branch
        @model function branch()
            a ~ Flat()
            @addlogprob! (a > 0 ? -a^2 : -5 * a^2)
        end
        @test_throws "wrong gradient" turing_sample(branch(); sampler = RD)
        # Without a compiled tape there is nothing to check
        rb = turing_sample(branch(); ndraws = 50, nchains = 1, rng = Xoshiro(4),
            sampler = NUTS(100, 0.8; adtype = AutoReverseDiff()))
        @test size(rb, 1) == 50
    end

    @testset "ordered" begin
        @model function mo()
            c ~ ordered(MvNormal(zeros(3), 2.0 * I))
        end
        po = posterior_df(turing_sample(mo(); ndraws = 200, nchains = 1, rng = Xoshiro(2)))
        @test names(po) == ["c.1", "c.2", "c.3"]
        @test all(po[!, "c.1"] .< po[!, "c.2"] .< po[!, "c.3"])
    end

    @testset "the last warmup transition is not kept" begin
        run(; kw...) = posterior_df(turing_sample(m; nchains = 1, rng = Xoshiro(4), sampler = NUTS(100, 0.8), kw...))
        @test run(ndraws = 50).mu == run(ndraws = 51, discard_initial = 100).mu[2:51]
        @test run(ndraws = 150, discard_adapt = false).mu[102:150] == run(ndraws = 50).mu[1:49]
    end

    @testset "pointwise_loglik" begin
        ll = pointwise_loglik(m, chn)
        @test size(ll) == (1000, 50)
        @test ll ≈ loglik(θ -> logpdf.(Normal(θ.mu, θ.sigma), m.args.y), chn)
    end

    @testset "turing_quap" begin
        # Globe tossing: mode 6/9, sd 0.157
        @model function globe(k)
            p ~ Uniform(0, 1)
            k ~ Binomial(9, p)
        end
        q = turing_quap(globe(6))
        @test q.converged
        @test q.mode[1] ≈ 2 / 3 atol = 1e-4
        @test sqrt(q.vcov[1, 1]) ≈ 0.157 atol = 0.001
        @test distr(q) isa Normal
        @test size(posterior_df(q; draws = 10)) == (10, 1)

        # For flat priors on the coefficients the mode is that of maximum likelihood
        @model function reg(y, x)
            a ~ Flat()
            b ~ Flat()
            sigma ~ Uniform(0, 50)
            for i in eachindex(y)
                y[i] ~ Normal(a + b * x[i], sigma)
            end
        end
        q = turing_quap(reg(Y_REG, X_REG); init = (a = 1.0, b = 1.0, sigma = 1.0))
        s = S_REG * sqrt(199 / 200)
        @test q.converged && q.names == ["a", "b", "sigma"]
        @test q.mode ≈ [LS; s] rtol = 1e-3
        @test sqrt.(diag(q.vcov)) ≈ [s / sqrt(200), s / norm(X_REG), s / sqrt(400)] rtol = 1e-3
        @test distr(q) isa MvNormal
        @test occursin("Quadratic approximation", sprint(show, MIME"text/plain"(), q))

        # pointwise log likelihood of quap draws, with a vector parameter
        yq = [0.1, 0.5, 2.1, 1.9]; gq = [1, 1, 2, 2]
        @model function mq(y, g)
            a ~ filldist(Normal(0, 5), 2)
            sigma ~ Exponential(1)
            for i in eachindex(y)
                y[i] ~ Normal(a[g[i]], sigma)
            end
        end
        qq = turing_quap(mq(yq, gq))
        @test qq.names == ["a.1", "a.2", "sigma"]
        # an empty vector parameter (no slopes) has no names, and the names stay Strings
        @model function m0(y)
            a ~ Normal(0, 5)
            b ~ filldist(Normal(0, 1), 0)
            y ~ Normal(a, 1)
        end
        q0 = turing_quap(m0(0.5))
        @test q0.names == ["a"] && q0.names isa Vector{String}
        @test q0.mode[1] ≈ 0.5 / (1 + 1 / 25) atol = 1e-4
        llq = pointwise_loglik(mq(yq, gq), qq; draws = 100, rng = Xoshiro(3))
        pq = posterior_df(qq; draws = 100, rng = Xoshiro(3))
        @test size(llq) == (100, 4)
        @test llq[7, 3] ≈ logpdf(Normal(pq[7, "a.2"], pq[7, "sigma"]), yq[3])
    end

    @testset "Regression" begin
        Random.seed!(5)
        x1, x2 = randn(200), randn(200)
        yreg = 0.3 .+ 0.8 .* x1 .- 0.5 .* x2 .+ 0.4 .* randn(200)
        mreg = Regression(yreg, (b1 = x1, b2 = x2), 1.0, 1.0)
        creg = turing_sample(mreg; ndraws = 500, rng = Xoshiro(5))
        preg = posterior_df(creg)
        @test names(preg) == ["a", "b1", "b2", "sigma"]
        @test turing_summary(creg).mean ≈ [0.3, 0.8, -0.5, 0.4] atol = 0.1
        qreg = turing_quap(mreg)
        @test qreg.names == ["a", "b1", "b2", "sigma"]
        @test qreg.mode ≈ [0.3, 0.8, -0.5, 0.4] atol = 0.1
        @test size(pointwise_loglik(mreg, creg)) == (2000, 200)
        @test size(pointwise_loglik(mreg, qreg; draws = 50)) == (50, 200)
        # The log density by hand
        θ = (a = 0.1, b = [0.2, 0.3], sigma = 0.5)
        lp = logpdf(Normal(0, 1), 0.1) + logpdf(Normal(0, 1), 0.2) + logpdf(Normal(0, 1), 0.3) +
            logpdf(Exponential(1), 0.5) + sum(logpdf.(Normal.(0.1 .+ 0.2 .* x1 .+ 0.3 .* x2, 0.5), yreg))
        @test logjoint(turing_model(mreg), θ) ≈ lp
        # No outcome: the priors
        pr = posterior_df(turing_sample(Regression(Float64[], (b = x1,), 0.2, 0.5); ndraws = 500,
            rng = Xoshiro(1)))
        @test std(pr.a) ≈ 0.2 rtol = 0.2
    end
end

# With flat priors
@model function one_predictor(y, x)
    a ~ Flat()
    b ~ Flat()
    sigma ~ FlatPos(0.0)
    for i in eachindex(y)
        y[i] ~ Normal(a + b * x[i], sigma)
    end
end

@testset "Regression with flat priors" begin
    chn = turing_sample(one_predictor(Y_REG, X_REG); rng = Xoshiro(1))
    post = posterior_df(chn)
    @test names(post) == ["a", "b", "sigma"]
    @test all(turing_summary(chn).rhat .< 1.02)
    @test [mean(post.a), mean(post.b), mean(post.sigma)] ≈ [LS; S_REG] atol = 0.01

    if haskey(ENV, "CMDSTAN")
        prog = "
            data { int N; vector[N] x; vector[N] y; }
            parameters { real a; real b; real<lower=0> sigma; }
            model { y ~ normal(a + b * x, sigma); }"
        res = compare_with_stan("m.test", prog,
            (N = 200, x = X_REG, y = Y_REG), post; seed = 1)
        @test res.comparison.model == fill("m.test", 3)
        @test all(abs.(res.comparison.z) .< 0.15)
        @test res.timing.model == "m.test"
        @test res.timing.turing_s == turing_elapsed(post)
        @test res.timing.stan_s > 0 && res.timing.stan_chains_s > 0 && res.timing.stan_compile_s >= 0
        @test res.model isa StanModel
        # A second fit with the same program
        again = compare_with_stan("again", res.model,
            (N = 200, x = X_REG, y = Y_REG), post; seed = 2)
        @test again.model === res.model && again.timing.stan_compile_s == 0
    else
        @info "CMDSTAN not set: skipping the comparison with Stan"
    end
end

end # module
