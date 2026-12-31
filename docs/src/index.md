# StatBookSuiteTools.jl

The code that four suites of [Pluto](https://plutojl.org) notebooks share. Each suite translates the models of a book to Julia, for three samplers (CmdStan.jl, DynamicHMC.jl and Turing.jl):

| Book | Package of the suite |
|:--|:--|
| *Statistical Rethinking* | [StatisticalRethinking.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl) |
| *Regression and Other Stories* | [RegressionAndOtherStories.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl) |
| *Data Analysis Using Regression and Multilevel/Hierarchical Models* | [ARMModeling.jl](https://github.com/ARMModelingJulia/ARMModeling.jl) |
| *Bayesian Workflow* | [BayesianWorkflow.jl](https://github.com/BayesianWorkflowCmdStanJulia/BayesianWorkflow.jl) |

If you want to run the notebooks of a book, you don't need this page: install a notebook project of the suite. The package of the suite loads StatBookSuiteTools.jl and exports the functions that its notebooks use.

## What is in it

* The draws of a fit as a table with the same layout for the three samplers (`posterior_df`), summaries (`model_summary`, `hpdi`), predictions (`link`, `simulate`) and comparisons (`compare_posteriors`, `compare_with_stan`).
* Sampling with Stan's defaults: `dhmc_sample` and `turing_sample`, and the quadratic approximations `dhmc_quap` and `turing_quap`.
* Log probabilities written as Stan's (`binomial_logit_lpmf`, …), and model comparison with `lppd`, `psisloo` and `waic`.
* Plots of the chains (`trankplot`, `plot_chains`) and the layout of the notebooks (`notebook_layout`).

The code for a sampler and the plots are package extensions; see [Using a sampler](@ref). All functions are in [Functions](@ref).

## What is not in it

The datasets, and the functions that only one suite uses. They are in the package of that suite. See [In a book suite](@ref).
