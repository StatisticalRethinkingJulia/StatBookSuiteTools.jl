using Documenter, StatBookSuiteTools

# Load the packages that activate StatBookSuiteTools.jl's extensions, so the
# docstrings of the extension methods are included as well.
using CmdStan, CairoMakie, DynamicHMC, Turing, MCMCChains

makedocs(
    modules = [StatBookSuiteTools; [Base.get_extension(StatBookSuiteTools, e)
        for e in (:CmdStanExt, :DynamicHMCExt, :TuringExt, :MakieExt)]],
    format = Documenter.HTML(; prettyurls = haskey(ENV, "GITHUB_ACTIONS"), edit_link = "main"),
    authors = "Rob J Goedman and contributors.",
    sitename = "StatBookSuiteTools.jl",
    repo = Remotes.GitHub("StatisticalRethinkingJulia", "StatBookSuiteTools.jl"),
    pages = [
        "Home" => "index.md",
        "Using a sampler" => "samplers.md",
        "In a book suite" => "suites.md",
        "References" => "references.md",
        "Functions" => "functions.md",
    ],
    checkdocs = :exports,
)

deploydocs(
    repo = "github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl.git",
    devbranch = "main",
    push_preview = true,
)
