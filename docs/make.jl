using Documenter, BookSuiteTools

# Load the packages that activate BookSuiteTools.jl's extensions, so the
# docstrings of the extension methods are included as well.
using CmdStan, CairoMakie, DynamicHMC, Turing, MCMCChains

makedocs(
    modules = [BookSuiteTools; [Base.get_extension(BookSuiteTools, e)
        for e in (:CmdStanExt, :DynamicHMCExt, :TuringExt, :MakieExt)]],
    format = Documenter.HTML(; prettyurls = haskey(ENV, "GITHUB_ACTIONS"), edit_link = "main"),
    authors = "Rob J Goedman and contributors.",
    sitename = "BookSuiteTools.jl",
    repo = Remotes.GitHub("StatisticalRethinkingJulia", "BookSuiteTools.jl"),
    pages = [
        "Home" => "index.md",
        "Using a sampler" => "samplers.md",
        "In a book suite" => "suites.md",
        "Functions" => "functions.md",
    ],
    checkdocs = :exports,
)

deploydocs(
    repo = "github.com/StatisticalRethinkingJulia/BookSuiteTools.jl.git",
    devbranch = "main",
    push_preview = true,
)
