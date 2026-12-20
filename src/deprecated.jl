# Old names, to be removed in v5.0. Both macros also export the old name.

# Functions rather than deprecated bindings: since Julia 1.12 a deprecated binding
# gives no warning when the name comes from `using HyperDualNumbers`.
@deprecate eps1(h) ε₁part(h)
@deprecate eps2(h) ε₂part(h)
@deprecate eps1eps2(h) ε₁ε₂part(h)

# These must stay bindings, because they are also used as types (`x::hyper256`, `hyper{Float64}`).
Base.@deprecate_binding hyper Hyper
Base.@deprecate_binding hyper256 Hyper256
Base.@deprecate_binding hyper128 Hyper128
Base.@deprecate_binding hyper64 Hyper64
Base.@deprecate_binding hyperComplex512 HyperComplex512
Base.@deprecate_binding hyperComplex256 HyperComplex256
Base.@deprecate_binding hyperComplex128 HyperComplex128
