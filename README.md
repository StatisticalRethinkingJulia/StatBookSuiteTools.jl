# StatBookSuiteTools.jl

The code that four suites of Pluto notebooks share. Each suite translates the models of a book to Julia, for CmdStan.jl, DynamicHMC.jl and Turing.jl:

* [StatisticalRethinking.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl) for *Statistical Rethinking*
* [RegressionAndOtherStories.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl) for *Regression and Other Stories*
* [ARMModeling.jl](https://github.com/ARMModelingJulia/ARMModeling.jl) for *Data Analysis Using Regression and Multilevel/Hierarchical Models*
* [BayesianWorkflow.jl](https://github.com/BayesianWorkflowCmdStanJulia/BayesianWorkflow.jl) for *Bayesian Workflow*

To run the notebooks of a book, install a notebook project of its suite; you don't need this package yourself.

## What is in it

Functions that at least two suites use: the draws of a fit as a table (`posterior_df`), summaries, predictions, sampling with Stan's defaults (`dhmc_sample`, `turing_sample`), quadratic approximations, comparisons with Stan (`compare_with_stan`), log probabilities written as Stan's, PSIS and WAIC, and plots of the chains.

The code for a sampler loads with its package: `using CmdStan`, `using DynamicHMC`, or `using Turing, MCMCChains`. The plots load with Makie or CairoMakie.

The datasets, and the functions that only one suite uses, are in the package of that suite.

## Versions

A change in results or in behaviour gets a new minor version (0.1 to 0.2). Each suite allows one minor version, and moves to the next one after its notebooks have run with it.

## Documentation

`docs/src` has the pages: using a sampler, how a suite uses this package, and the functions.

## License

MIT, see [LICENSE.md](LICENSE.md).
