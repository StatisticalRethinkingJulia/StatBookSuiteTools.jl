# In a book suite

How the package of a book suite uses StatBookSuiteTools.jl, and what to do when shared code changes.

## Loading and exporting

The package of the suite has StatBookSuiteTools.jl in its `[deps]`, and exports the functions that its notebooks use:

```julia
module MyBook

using StatBookSuiteTools

export
    posterior_df,
    dhmc_sample,
    turing_sample

end
```

The `using` lines of the notebooks stay as they are. With `using MyBook, CmdStan`, Julia loads the CmdStan extension of StatBookSuiteTools.jl, so the suite needs no extension for it.

A function that the suite does not export is not visible in its notebooks.

## Functions of one suite

A function that only one suite uses stays in the package of that suite. If it needs a sampler, the suite has an extension of its own next to the shared one. That extension can add methods to the shared functions.

An error hint says which package to load when a function of an extension has no method yet. It works for the functions of StatBookSuiteTools.jl; a suite with extension functions of its own registers its own hint.

## Changing shared code

* A function moves here when a second suite needs it.
* StatBookSuiteTools.jl stays at version 0.x. A change in results or in behaviour gets a new minor version (0.1 to 0.2); a fix or an addition gets a patch version.
* A suite allows one minor version in its `[compat]`. So a change in results reaches the notebooks of a suite only when the suite allows the new version, after its notebooks have run with it.
