module HyperDualNumbers

using SpecialFunctions, LinearAlgebra
import NaNMath
import IrrationalConstants
using IrrationalConstants: logtwo, logten, invsqrtπ
import Calculus

include("derivatives_list.jl")
include("constants.jl")
include("hyperdual.jl")
include("rules.jl")
include("deprecated.jl")

export
    Hyper,
    Hyper256,
    Hyper128,
    Hyper64,
    HyperComplex512,
    HyperComplex256,
    HyperComplex128,
    realpart,
    ɛ₁part,
    ɛ₂part,
    ɛ₁ε₂part,
    ishyper,
    hyper_show,
    conjhyper,
    abshyper,
    abs2hyper,
    ɛ₁,
    ɛ₂,
    ɛ₁ε₂,
    imɛ₁,
    imɛ₂,
    imɛ₁ε₂

end # module
