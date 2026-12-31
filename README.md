# StatBookSuiteTools.jl

![Lifecycle](https://img.shields.io/badge/lifecycle-active-green.svg)
[![Docs stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://statisticalrethinkingjulia.github.io/StatBookSuiteTools.jl/stable)
[![Docs dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://statisticalrethinkingjulia.github.io/StatBookSuiteTools.jl/dev)
[![CI](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl/actions/workflows/CI.yml)
[![Coverage](https://codecov.io/gh/StatisticalRethinkingJulia/StatBookSuiteTools.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/StatisticalRethinkingJulia/StatBookSuiteTools.jl)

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

The [documentation](https://statisticalrethinkingjulia.github.io/StatBookSuiteTools.jl/dev/) has these pages: [using a sampler](https://statisticalrethinkingjulia.github.io/StatBookSuiteTools.jl/dev/samplers/), [how a suite uses this package](https://statisticalrethinkingjulia.github.io/StatBookSuiteTools.jl/dev/suites/), the [references](https://statisticalrethinkingjulia.github.io/StatBookSuiteTools.jl/dev/references/) and the [functions](https://statisticalrethinkingjulia.github.io/StatBookSuiteTools.jl/dev/functions/).

## License

MIT, see [LICENSE.md](LICENSE.md).

## References

The four suites are focused on:

1. [Gelman, Hill: Data Analysis Using Regression and Multilevel/Hierarchical Models](http://www.stat.columbia.edu/~gelman/arm/)
2. [McElreath: Statistical Rethinking, 2nd edition](https://xcelab.net/rm/statistical-rethinking/)
3. [Gelman, Hill, Vehtari: Regression and Other Stories](https://avehtari.github.io/ROS-Examples/)
4. [Gelman, Vehtari, McElreath et al.: Bayesian Workflow](https://github.com/avehtari/Bayesian-Workflow) (CRC Press, 2026)

There is no shortage of other good books on Bayesian statistics. A few of my favorites are:

5. [Bolstad: Introduction to Bayesian statistics](http://www.wiley.com/WileyCDA/WileyTitle/productCd-1118593227.html)
6. [Bolstad: Understanding Computational Bayesian Statistics](http://www.wiley.com/WileyCDA/WileyTitle/productCd-0470046090.html)
7. [Kruschke: Doing Bayesian Data Analysis](https://sites.google.com/site/doingbayesiandataanalysis/what-s-new-in-2nd-ed)
8. [Lee, Wagenmakers: Bayesian Cognitive Modeling](https://www.cambridge.org/us/academic/subjects/psychology/psychology-research-methods-and-statistics/bayesian-cognitive-modeling-practical-course?format=PB&isbn=9781107603578)
9. [Betancourt: A Conceptual Introduction to Hamiltonian Monte Carlo](https://arxiv.org/abs/1701.02434)
10. [Gelman, Carlin, and others: Bayesian Data Analysis](http://www.stat.columbia.edu/~gelman/book/)
11. [Pearl, Glymour, Jewell: Causal Inference in Statistics: A Primer](https://www.wiley.com/en-us/Causal+Inference+in+Statistics%3A+A+Primer-p-9781119186847)
12. [Pearl, Judea and MacKenzie, Dana: The Book of Why](https://www.basicbooks.com/titles/judea-pearl/the-book-of-why/9780465097616/)
13. [Scott Cunningham: Causal Inference - the mixtapes](https://mixtape.scunning.com)

A good book to understand most of the Julia constructs used in the notebooks is:

14. [Bogumił Kamiński: Julia for Data Analysis](https://www.manning.com/books/julia-for-data-analysis).
