# JuliaDiff/HyperDualNumbers


| **Documentation**                                                               | **Build Status**                                                                                |
|:-------------------------------------------------------------------------------:|:-----------------------------------------------------------------------------------------------:|
| [![][docs-stable-img]][docs-stable-url] [![][docs-dev-img]][docs-dev-url] | [![][CI-build]][CI-url] [![][codecov-img]][codecov-url] |


Hyper-dual numbers can be used to compute first and second derivatives numerically without the cancellation errors of finite-differencing schemes. 

The initial Julia implementation (up to v3.0.1) is directly based on the C++ implementation by Jeffrey Fike and Juan J Alonso, both of Stanford University, department of Aeronautics and Astronautics as described in the paper:

[The Development of Hyper-Dual Numbers for Exact Second Derivative Calculations](https://doi.org/10.2514/6.2011-886), AIAA 2011-886 ([archived free copy](https://web.archive.org/web/20220119155330/http://adl.stanford.edu/hyperdual/Fike_AIAA-2011-886.pdf))

Up to v3.0.1 the Julia versions have been derived/written by Rob J Goedman (goedman@icloud.com).

HyperDualNumbers.jl v4.0.0 has been completely redone by Benoit Pasquier and follows the structure of the [JuliaDiff/DualNumbers](https://github.com/JuliaDiff/DualNumbers.jl) package.

## Quick start

Install the package with `Pkg.add("HyperDualNumbers")`. To get the value and the first and second derivative of `f` at `x`, evaluate `f(Hyper(x, 1.0, 1.0, 0.0))`:

```julia
using HyperDualNumbers

f(x) = ℯ^x / sqrt(sin(x)^3 + cos(x)^3)
y = f(Hyper(1.5, 1.0, 1.0, 0.0))

realpart(y)   # f(1.5)   = 4.497780053946162
ε₁part(y)     # f'(1.5)  = 4.053427893898621 (ε₂part(y) gives the same)
ε₁ε₂part(y)   # f''(1.5) = 9.463073681596603
```

For a walk-through, see [STEPBYSTEP.md](https://github.com/JuliaDiff/HyperDualNumbers.jl/blob/master/STEPBYSTEP.md).

## Versions

Latest tagged versions:

*  v1.1.0 (Julia 0.5 & 0.6, Oct 2017)
*  v2.0.0 (Julia v0.7-, Oct 2017)
*  v3.0.1 (Julia v0.7 & Julia v1.0), Aug 2018, Pkg(3))
*  v4.0.0 (Julia v1.0, Nov 2018)
*  v4.0.9 (Julia 1.9-DEV, May 2022)
*  v4.2.0 (Julia 1.10 and later, Dec 2026)
*  v5.0.0 (Julia 1.10 and later, Dec 2026), removes the old names, see [below](#old-names-removed-in-v50)

For details see [VERSIONS.md](https://github.com/JuliaDiff/HyperDualNumbers.jl/blob/master/VERSIONS.md) and the [release notes](https://github.com/JuliaDiff/HyperDualNumbers.jl/releases).

## Functions and types

The following functions are specific to hyperdual numbers:

* `Hyper`, and its aliases `Hyper256`, `Hyper128`, `Hyper64`, `HyperComplex512`, `HyperComplex256`, `HyperComplex128`
* `ishyper`
* `hyper_show`
* `realpart`
* `ε₁part`
* `ε₂part`
* `ε₁ε₂part`

Type `ε₁part` in the REPL as `\varepsilon<tab>\_1<tab>part`.

## Old names removed in v5.0

Version 5.0 removed these names. They were aliases, so replacing them is the only change needed:

| Removed | Use instead |
|---|---|
| `eps1`, `eps2`, `eps1eps2` | `ε₁part`, `ε₂part`, `ε₁ε₂part` |
| `hyper` | `Hyper` |
| `hyper256`, `hyper128`, `hyper64` | `Hyper256`, `Hyper128`, `Hyper64` |
| `hyperComplex512`, `hyperComplex256`, `hyperComplex128` | `HyperComplex512`, `HyperComplex256`, `HyperComplex128` |

## Documentation

- [**STABLE**][docs-stable-url] &mdash; **documentation of the most recently tagged version.**
- [**DEVEL**][docs-dev-url] &mdash; *documentation of the in-development version.*

## Questions and issues

Question and contributions are very welcome, as are feature requests and suggestions. Please open an [issue][issues-url] if you encounter any problems or have a question. 

[docs-dev-img]: https://img.shields.io/badge/docs-dev-blue.svg
[docs-dev-url]: https://juliadiff.org/HyperDualNumbers.jl/dev

[docs-stable-img]: https://img.shields.io/badge/docs-stable-blue.svg
[docs-stable-url]: https://juliadiff.org/HyperDualNumbers.jl/stable

[CI-build]: https://github.com/JuliaDiff/HyperDualNumbers.jl/actions/workflows/CI.yml/badge.svg?branch=master
[CI-url]: https://github.com/JuliaDiff/HyperDualNumbers.jl/actions/workflows/CI.yml

[codecov-img]: https://codecov.io/gh/JuliaDiff/HyperDualNumbers.jl/branch/master/graph/badge.svg
[codecov-url]: https://codecov.io/gh/JuliaDiff/HyperDualNumbers.jl

[issues-url]: https://github.com/JuliaDiff/HyperDualNumbers.jl/issues

