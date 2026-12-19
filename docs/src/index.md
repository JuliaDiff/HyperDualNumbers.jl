# HyperDualNumbers

Hyper-dual numbers can be used to compute first and second derivatives numerically without the cancellation errors of finite-differencing schemes.

The initial Julia implementation (and up to v3.0.1) is directly based on the C++ implementation by Jeffrey Fike and Juan J Alonso, both of Stanford University, department of Aeronautics and Astronautics and is described in the paper:

[The Development of Hyper-Dual Numbers for Exact Second Derivative Calculations](https://doi.org/10.2514/6.2011-886), AIAA 2011-886 ([archived free copy](https://web.archive.org/web/20220119155330/http://adl.stanford.edu/hyperdual/Fike_AIAA-2011-886.pdf))

The early versions have been derived/written by Rob J Goedman (goedman@icloud.com).

HyperDualNumbers.jl v4.0.0 has been completely redone by Benoit Pasquier and follows the structure of the [JuliaDiff/DualNumbers](https://github.com/JuliaDiff/DualNumbers.jl) package.]


```@meta
CurrentModule = HyperDualNumbers
```

## Creation of a HyperDualNumber
```@docs
HyperDualNumbers.Hyper()
```

## Symbolic derivative list (deprecated)
```@docs
HyperDualNumbers.derivative_reference_list
```

## Fields of a HyperDualNumber
```@docs
HyperDualNumbers.ɛ₁
HyperDualNumbers.ɛ₂
HyperDualNumbers.ε₁ɛ₂
```

## Index
```@index
```
