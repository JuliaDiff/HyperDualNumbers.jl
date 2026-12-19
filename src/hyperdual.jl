const ReComp = Union{Real,Complex}

struct Hyper{T<:ReComp} <: Number
    value::T
    epsilon1::T
    epsilon2::T
    epsilon12::T
end
Hyper(x::S, y::T, z::U, w::V) where {S<:ReComp,T<:ReComp,U<:ReComp,V<:ReComp} = Hyper(promote(x,y,z,w)...)
Hyper(x::ReComp) = Hyper(x, zero(x), zero(x), zero(x))
Hyper{T}(x::ReComp) where T<:ReComp = Hyper{T}(T(x), zero(T), zero(T), zero(T))

"""
Creation of a HyperDualNumber

`hn = Hyper(2.0, 1.0, 1.0, 0.0)`

"""
Hyper() = Hyper(false, false, false, false)

const hyper = Hyper

# Some useful constants
"
ɛ₁ contains the first derivative after the evaluation
"
const ɛ₁ = Hyper(false, true, false, false)

"
ɛ₂ contains the first derivative after the evaluation
"
const ɛ₂ = Hyper(false, false, true, false)

"
ɛ₁ɛ₂ contains the second derivative after the evaluation
"
const ε₁ɛ₂ = Hyper(false, false, false, true)

const imɛ₁ = Hyper(Complex(false, false), Complex(false, true), Complex(false, false), Complex(false, false))
const imɛ₂ = Hyper(Complex(false, false), Complex(false, false), Complex(false, true), Complex(false, false))
const imɛ₁ε₂ = Hyper(Complex(false, false), Complex(false, false), Complex(false, false), Complex(false, true))

# Some aliases for backwards compatibility (both `Hyper` and `hyper` must work)
const Hyper256  = Hyper{Float64}
const Hyper128 = Hyper{Float32}
const Hyper64  = Hyper{Float16}
const HyperComplex512  = Hyper{ComplexF64}
const HyperComplex256 = Hyper{ComplexF32}
const HyperComplex128 = Hyper{ComplexF16}

# In the future to be deprecated:
const hyper256 = Hyper256
const hyper128 = Hyper128
const hyper64 = Hyper64
const hyperComplex512 = HyperComplex512
const hyperComplex256 = HyperComplex256
const hyperComplex128 = HyperComplex128

Base.convert(::Type{Hyper{T}}, h::Hyper{T}) where {T<:ReComp} = h
Base.convert(::Type{Hyper{T}}, h::Hyper) where {T<:ReComp} = Hyper{T}(convert(T, value(h)), convert(T, epsilon1(h)), convert(T, epsilon2(h)), convert(T, epsilon12(h)))
Base.convert(::Type{Hyper{T}}, x::Number) where {T<:ReComp} = Hyper{T}(convert(T, x), convert(T, 0), convert(T, 0), convert(T, 0))
Base.convert(::Type{T}, h::Hyper) where {T<:ReComp} = (epsilon1(h)==0 && epsilon2(h)==0 && epsilon12(h)==0 ? convert(T, value(h)) : throw(InexactError(:convert, T, h)))

Base.promote_rule(::Type{Hyper{T}}, ::Type{Hyper{S}}) where {T<:ReComp,S<:ReComp} = Hyper{promote_type(T, S)}
Base.promote_rule(::Type{Hyper{T}}, ::Type{S}) where {T<:ReComp,S<:ReComp} = Hyper{promote_type(T, S)}
Base.promote_rule(::Type{Hyper{T}}, ::Type{T}) where {T<:ReComp} = Hyper{T}

Base.widen(::Type{Hyper{T}}) where {T} = Hyper{widen(T)}

value(h::Hyper) = h.value
epsilon1(h::Hyper) = h.epsilon1
epsilon2(h::Hyper) = h.epsilon2
epsilon12(h::Hyper) = h.epsilon12

value(x::Number) = x
epsilon1(x::Number) = zero(typeof(x))
epsilon2(x::Number) = zero(typeof(x))
epsilon12(x::Number) = zero(typeof(x))


const realpart = value
const ε₁part = epsilon1 # different from `dualpart` but shorter and clearer IMHO?
const ε₂part = epsilon2
const ε₁ε₂part = epsilon12
const eps1 = ε₁part # kepth for backwards compatibility
const eps2 = ε₂part
const eps1eps2 = ε₁ε₂part

Base.isnan(h::Hyper) = isnan(value(h))
Base.isinf(h::Hyper) = isinf(value(h))
Base.isfinite(h::Hyper) = isfinite(value(h))
ishyper(x::Hyper) = true
ishyper(x::Number) = false
Base.eps(h::Hyper) = eps(value(h))
Base.eps(::Type{Hyper{T}}) where {T} = eps(T)

function hyperpart_show(io::IO, yzw::T, compact::Bool, str::String) where T<:Real
    if signbit(yzw)
        yzw = -yzw
        print(io, compact ? "-" : " - ")
    else
        print(io, compact ? "+" : " + ")
    end
    compact ? show(IOContext(io, :compact=>true), yzw) : show(io, yzw)
    printtimes(io, yzw)
    print(io, str)
end

function hyper_show(io::IO, h::Hyper{T}, compact::Bool) where T<:Real
    x, y, z, w = value(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h)
    compact ? show(IOContext(io, :compact=>true), x) : show(io, x)
    hyperpart_show(io, y, compact, "ε₁")
    hyperpart_show(io, z, compact, "ε₂")
    hyperpart_show(io, w, compact, "ε₁ε₂")
end

function hyperpart_show(io::IO, yzw::T, compact::Bool, str::String) where T<:Complex
    yzwr, yzwi = reim(yzw)
    if signbit(yzwr)
        yzwr = -yzwr
        print(io, " - ")
    else
        print(io, " + ")
    end
    if compact
        if signbit(yzwi)
            yzwi = -yzwi
            show(IOContext(io, :compact=>true), yzwr)
            printtimes(io, yzwr)
            print(io, str, "-")
            show(IOContext(io, :compact=>true), yzwi)
        else
            show(IOContext(io, :compact=>true), yzwr)
            print(io, str, "+")
            show(IOContext(io, :compact=>true), yzwi)
        end
    else
        if signbit(yzwi)
            yzwi = -yzwi
            show(io, yzwr)
            printtimes(io, yzwr)
            print(io, str, " - ")
            show(io, yzwi)
        else
            show(io, yzwr)
            print(io, str, " + ")
            show(io, yzwi)
        end
    end
    printtimes(io, yzwi)
    print(io, "im", str)
end

function hyper_show(io::IO, h::Hyper{T}, compact::Bool) where T<:Complex
    x, y, z, w = value(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h)
    compact ? show(IOContext(io, :compact=>true), x) : show(io, x)
    hyperpart_show(io, y, compact, "ε₁")
    hyperpart_show(io, z, compact, "ε₂")
    hyperpart_show(io, w, compact, "ε₁ε₂")
end

function hyper_show(io::IO, h::Hyper{T}, compact::Bool) where T<:Bool
    x, y, z, w = value(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h)
    if !x && y && !z && !w
        print(io, "ɛ₁")
    elseif !x && !y && z && !w
        print(io, "ɛ₂")
    elseif !x && !y && !z && w
        print(io, "ɛ₁ε₂")
    else
        print(io, "Hyper{",T,"}(", x, ",", y, ",", z, ",", w, ")")
    end
end

function hyper_show(io::IO, h::Hyper{Complex{T}}, compact::Bool) where T<:Bool
    x, y, z, w = value(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h)
    xr, xi = reim(x)
    yr, yi = reim(y)
    zr, zi = reim(z)
    wr, wi = reim(w)
    if !xr * xi * !yr * !yi * !zr * !zi * !wr * !wi
        print(io, "im")
    elseif !xr * !xi * yr * !yi * !zr * !zi * !wr * !wi
        print(io, "ɛ₁")
    elseif !xr * !xi * !yr * yi * !zr * !zi * !wr * !wi
        print(io, "imɛ₁")
    elseif !xr * !xi * !yr * !yi * zr * !zi * !wr * !wi
        print(io, "ɛ₂")
    elseif !xr * !xi * !yr * !yi * !zr * zi * !wr * !wi
        print(io, "imɛ₂")
    elseif !xr * !xi * !yr * !yi * !zr * !zi * wr * !wi
        print(io, "ε₁ɛ₂")
    elseif !xr * !xi * !yr * !yi * !zr * !zi * !wr * wi
        print(io, "imε₁ɛ₂")
    else
        print(io, "Hyper{",T,"}(", x, ",", y, ",", z, ",", w, ")")
    end
end

function printtimes(io::IO, x::Real)
    if !(isa(x,Integer) || isa(x,Rational) ||
         isa(x,AbstractFloat) && isfinite(x))
        print(io, "*")
    end
end

Base.show(io::IO, h::Hyper) = hyper_show(io, h, get(IOContext(io), :compact, false))

function Base.read(s::IO, ::Type{Hyper{T}}) where T<:ReComp
    x = read(s, T)
    y = read(s, T)
    z = read(s, T)
    w = read(s, T)
    Hyper{T}(x, y, z, w)
end
function Base.write(s::IO, h::Hyper)
    write(s, value(h))
    write(s, ε₁part(h))
    write(s, ε₂part(h))
    write(s, ε₁ε₂part(h))
end


## Generic functions of hyperdual numbers ##

Base.convert(::Type{Hyper}, h::Hyper) = h
Base.convert(::Type{Hyper}, x::Number) = Hyper(x)

Base.:(==)(h₁::Hyper, h₂::Hyper) = value(h₁) == value(h₂)
Base.:(==)(h::Hyper, x::Number) = value(h) == x
Base.:(==)(x::Number, h::Hyper) = h == x

Base.isequal(h₁::Hyper, h₂::Hyper) = isequal(value(h₁),value(h₂)) && isequal(ε₁part(h₁), ε₁part(h₂)) && isequal(ε₂part(h₁), ε₂part(h₂)) && isequal(ε₁ε₂part(h₁), ε₁ε₂part(h₂))
Base.isequal(h::Hyper, x::Number) = isequal(value(h), x) && isequal(ε₁part(h), zero(x)) && isequal(ε₂part(h), zero(x)) && isequal(ε₁ε₂part(h), zero(x))
Base.isequal(x::Number, h::Hyper) = isequal(h, x)

Base.isless(h₁::Hyper{T}, h₂::Hyper{T}) where {T<:Real} = value(h₁) < value(h₂)
Base.isless(h₁::Real, h₂::Hyper{<:Real}) = h₁ < value(h₂)
Base.isless(h₁::Hyper{<:Real}, h₂::Real) = value(h₁) < h₂

function Base.hash(h::Hyper) # Not sure thtis works
    x = hash(value(h))
    if isequal(h, value(h))
        return x
    else
        y = hash(ε₁part(h))
        z = hash(ε₂part(h))
        w = hash(ε₁ε₂part(h))
        return hash(x, hash(y, hash(z, hash(w))))
    end
end

Base.float(h::Union{Hyper{T}, Hyper{Complex{T}}}) where {T<:AbstractFloat} = h
Base.complex(h::Hyper{<:Complex}) = h
Base.complex(::Type{Hyper{T}}) where {T} = Hyper{complex(T)}

Base.floor(h::Hyper) = floor(value(h))
Base.ceil(h::Hyper)  = ceil(value(h))
Base.trunc(h::Hyper) = trunc(value(h))
Base.round(h::Hyper) = round(value(h))
Base.floor(::Type{T}, h::Hyper) where {T<:Real} = floor(T, value(h))
Base.ceil( ::Type{T}, h::Hyper) where {T<:Real} =  ceil(T, value(h))
Base.trunc(::Type{T}, h::Hyper) where {T<:Real} = trunc(T, value(h))
Base.round(::Type{T}, h::Hyper) where {T<:Real} = round(T, value(h))

for op in (:float, :complex)
    @eval Base.$op(h::Hyper) = Hyper($op(value(h)), $op(ε₁part(h)), $op(ε₂part(h)), $op(ε₁ε₂part(h)))
end

Base.conj(h::Hyper{<:Real}) = Hyper(conj(value(h)), conj(ε₁part(h)), conj(ε₂part(h)), conj(ε₁ε₂part(h)))

# `real`, `imag` and `conj` of a hyperdual with complex parts. The ε₁ and ε₂ directions are
# perturbations of real parameters (a hyperdual `Hyper{<:Complex}` is the value and the
# derivatives of a complex function of real parameters), and these three maps are real-linear,
# so they apply to every part: ∂(real f)/∂x = real(∂f/∂x), and the same for imag and conj.
# They are not holomorphic in the complex argument, which is not what the ε parts differentiate.
for op in (:real, :imag, :conj)
    @eval Base.$op(h::Hyper{<:Complex}) = Hyper($op(value(h)), $op(ε₁part(h)), $op(ε₂part(h)), $op(ε₁ε₂part(h)))
end
Base.real(h::Hyper{<:Real}) = h
Base.imag(h::Hyper{<:Real}) = zero(h)

# The sign of h: of the value, or of ε₁ + ε₂ when the value is 0, or of ε₁ε₂ (0 counts as +)
function Base.abs(h::Hyper{<:Real})
    a, b, c, d = value(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h)
    bc = b + c
    neg = (a < 0) | (iszero(a) & ((bc < 0) | (iszero(bc) & (d < 0))))
    return ifelse(neg, -h, h)
end

# No `abs` or `angle` for hyperdual complex: unlike `real`, `imag` and `conj` above, they are
# not linear, and their derivatives need the value (and are undefined at 0).

# No flipsign so far but maybe I should make it like the `abs` above and
# then have `abs(x) = flipsign(x, x)`?

# No `conjhyper`, `abshyper`, or `abs2hyper` because I don't understand
# their purpose in DualNumbers

# algebra

Base.:+(h₁::Hyper, h₂::Hyper) = Hyper(value(h₁) + value(h₂), ε₁part(h₁) + ε₁part(h₂), ε₂part(h₁) + ε₂part(h₂), ε₁ε₂part(h₁) + ε₁ε₂part(h₂))
Base.:+(n::Number, h::Hyper) = Hyper(n + value(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h))
Base.:+(h::Hyper, n::Number) = n + h

Base.:-(h::Hyper) = Hyper(-value(h), -ε₁part(h), -ε₂part(h), -ε₁ε₂part(h))
Base.:-(h₁::Hyper, h₂::Hyper) = Hyper(value(h₁) - value(h₂), ε₁part(h₁) - ε₁part(h₂), ε₂part(h₁) - ε₂part(h₂), ε₁ε₂part(h₁) - ε₁ε₂part(h₂))
Base.:-(n::Number, h::Hyper) = Hyper(n - value(h), -ε₁part(h), -ε₂part(h), -ε₁ε₂part(h))
Base.:-(h::Hyper, n::Number) = Hyper(value(h) - n, ε₁part(h), ε₂part(h), ε₁ε₂part(h))

# avoid ambiguous definition with Bool*Number
Base.:*(x::Bool, h::Hyper) = ifelse(x, h, ifelse(signbit(real(value(h)))==0, zero(h), -zero(h)))
Base.:*(h::Hyper, x::Bool) = x * h

function Base.:*(h₁::Hyper, h₂::Hyper)
    x, y, z, w = value(h₁), ε₁part(h₁), ε₂part(h₁), ε₁ε₂part(h₁)
    a, b, c, d = value(h₂), ε₁part(h₂), ε₂part(h₂), ε₁ε₂part(h₂)
    return Hyper(a*x, muladd(a, y, b*x), muladd(a, z, c*x), muladd(a, w, muladd(d, x, muladd(c, y, b*z))))
end
Base.:*(n::Number, h::Hyper) = Hyper(n*value(h), n*ε₁part(h), n*ε₂part(h), n*ε₁ε₂part(h))
Base.:*(h::Hyper, n::Number) = n * h

Base.one(h::Hyper) = Hyper(one(realpart(h)))

@inline Base.literal_pow(::typeof(^), x::Hyper, ::Val{0}) = one(typeof(x))
@inline Base.literal_pow(::typeof(^), x::Hyper, ::Val{1}) = x
@inline Base.literal_pow(::typeof(^), h::Hyper, ::Val{-1}) = inv(h)
@inline function Base.literal_pow(::typeof(^), h::Hyper, ::Val{-2})
    i = inv(value(h))
    f = i * i
    return chain_hyper(h, f, -2f * i, 6f * f)
end
@inline function Base.literal_pow(::typeof(^), h::Hyper, ::Val{2})
    x, y, z, w = value(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h)
    tx = 2x
    return Hyper(x * x, tx * y, tx * z, 2muladd(x, w, y * z))
end
@inline function Base.literal_pow(::typeof(^), h::Hyper, ::Val{3})
    x, y, z, w = value(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h)
    x2 = x * x
    df = 3x2
    return Hyper(x2 * x, df * y, df * z, muladd(w, df, y * z * 6x))
end

# Hyper(f(x), f'(x) y, f'(x) z, f'(x) w + f''(x) y z) for h = x + y ε₁ + z ε₂ + w ε₁ε₂
@inline function chain_hyper(h::Hyper, f, df, d2f)
    y, z, w = ε₁part(h), ε₂part(h), ε₁ε₂part(h)
    return Hyper(f, y * df, z * df, muladd(w, df, y * z * d2f))
end

# u = h₁/h₂ solves h₁ = u h₂ part by part: one inverse of the value of h₂,
# and x/a for the value so that it stays correctly rounded
function Base.:/(h₁::Hyper, h₂::Hyper)
    x, y, z, w = value(h₁), ε₁part(h₁), ε₂part(h₁), ε₁ε₂part(h₁)
    a, b, c, d = value(h₂), ε₁part(h₂), ε₂part(h₂), ε₁ε₂part(h₂)
    ia = inv(a)
    u0 = x / a
    u1 = muladd(-b, u0, y) * ia
    u2 = muladd(-c, u0, z) * ia
    u3 = muladd(-d, u0, muladd(-b, u2, muladd(-c, u1, w))) * ia
    return Hyper(u0, u1, u2, u3)
end
function Base.:/(n::Number, h::Hyper)
    x = value(h)
    ix = inv(x)
    f = n * ix
    df = -f * ix
    return chain_hyper(h, f, df, -2df * ix)
end
# the value x/n stays correctly rounded; the other parts are multiplied by 1/n (one(x)/n keeps the type of x)
function Base.:/(h::Hyper, n::Number)
    x = value(h)
    i = one(x) / n
    return Hyper(x / n, ε₁part(h) * i, ε₂part(h) * i, ε₁ε₂part(h) * i)
end

Base.mod(h::Hyper, n::Number) = Hyper(mod(value(h), n), ε₁part(h), ε₂part(h), ε₁ε₂part(h))

# h₁^h₂ = (x + y ε₁ + z ε₂ + w ε₁ε₂)^(a + b ε₁ + c ε₂ + d ε₁ε₂). With f = x^a, l = log(x):
#   ε₁:   a x^(a-1) y + b f l
#   ε₁ε₂: a (a-1) x^(a-2) y z + x^(a-1) (a w + (a l + 1)(c y + b z)) + f l (b c l + d)
# (x^a, x^(a-1), x^(a-2)) from one power: x^(a-2) times x, twice. When x^(a-2) is below floatmin (0, or
# subnormal: its few significant bits would set the precision of x^a, 1e-12 at x = 1e104 for a = -1) or not
# finite (x = 0, or overflow where x^a is fine), the products would lose the values or the limits, e.g.
# Inf * 0 = NaN at x = 0 for a < 2, so there the other two powers are taken separately.
below_floatmin(p::AbstractFloat) = abs(p) < floatmin(p)
below_floatmin(p::Complex{<:AbstractFloat}) = abs(p) < floatmin(real(p))
below_floatmin(p) = iszero(p) # integers and rationals: exact
@inline function pow_ladder(pow, x, a)
    p2 = pow(x, a - 2)
    (below_floatmin(p2) || !isfinite(p2)) && return pow(x, a), pow(x, a - 1), p2
    p1 = p2 * x
    return p1 * x, p1, p2
end

@inline function hyper_pow(h₁::Hyper, h₂::Hyper, pow, log)
    x, y, z, w = value(h₁), ε₁part(h₁), ε₂part(h₁), ε₁ε₂part(h₁)
    a, b, c, d = value(h₂), ε₁part(h₂), ε₂part(h₂), ε₁ε₂part(h₂)
    f, p1, p2 = pow_ladder(pow, x, a)
    l = log(x)
    fl = f * l
    ap1 = a * p1
    e12 = muladd(a * (a - 1) * p2, y * z, muladd(p1, muladd(a, w, muladd(a, l, 1) * muladd(c, y, b * z)), fl * muladd(b * c, l, d)))
    return Hyper(f, muladd(ap1, y, b * fl), muladd(ap1, z, c * fl), e12)
end
Base.:^(h₁::Hyper, h₂::Hyper) = hyper_pow(h₁, h₂, ^, log)
NaNMath.pow(h₁::Hyper, h₂::Hyper) = hyper_pow(h₁, h₂, NaNMath.pow, NaNMath.log)

# h^a for a constant a: f' = a x^(a-1), f'' = a (a-1) x^(a-2)
@inline function hyper_pow(h::Hyper, a::Number, pow)
    f, p1, p2 = pow_ladder(pow, value(h), a)
    return chain_hyper(h, f, a * p1, a * (a - 1) * p2)
end
Base.:^(h::Hyper, a::Integer) = hyper_pow(h, a, ^)
Base.:^(h::Hyper, a::Rational) = hyper_pow(h, a, ^)
Base.:^(h::Hyper, a::Number) = hyper_pow(h, a, ^)
NaNMath.pow(h::Hyper, a::Number) = hyper_pow(h, a, NaNMath.pow)

# x^h for a constant x: f = x^a, f' = f log(x), f'' = f log(x)^2
@inline function hyper_pow(x::Number, h::Hyper, pow, log)
    f = pow(x, value(h))
    l = log(x)
    df = f * l
    return chain_hyper(h, f, df, df * l)
end
# needed to resolve a conflict with the definition in MathConstants.jl; log(ℯ) = 1
Base.:^(::Irrational{:ℯ}, h::Hyper) = exp(h)
Base.:^(x::Number, h::Hyper) = hyper_pow(x, h, ^, log)
NaNMath.pow(x::Number, h::Hyper) = hyper_pow(x, h, NaNMath.pow, NaNMath.log)

# Both from one sincos of the value, sharing the product b*c
function Base.sincos(h::Hyper)
    a, b, c, d = value(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h)
    si, co = sincos(a)
    bc = b*c
    return Hyper(si, co*b, co*c, muladd(co, d, -si*bc)), Hyper(co, -si*b, -si*c, muladd(-si, d, -co*bc))
end
# sincospi and sincosd from one call on the value, like sincos
function Base.sincospi(h::Hyper)
    s, c = sincospi(value(h))
    return chain_hyper(h, s, π * c, -(pisq * s)), chain_hyper(h, c, -(π * s), -(pisq * c))
end
function Base.sincosd(h::Hyper)
    s, c = sincosd(value(h))
    return chain_hyper(h, s, degtorad * c, -(degtoradsq * s)), chain_hyper(h, c, -(degtorad * s), -(degtoradsq * c))
end

# f(u, v) of two hyperduals, from the value f, the first partials fu, fv and the second fuu, fuv, fvv:
# ε₁ε₂ = fu u₁₂ + fv v₁₂ + fuu u₁ u₂ + fuv (u₁ v₂ + v₁ u₂) + fvv v₁ v₂
@inline function chain_hyper2(u::Hyper, v::Hyper, f, fu, fv, fuu, fuv, fvv)
    u1, u2, u12 = ε₁part(u), ε₂part(u), ε₁ε₂part(u)
    v1, v2, v12 = ε₁part(v), ε₂part(v), ε₁ε₂part(v)
    e1 = muladd(fu, u1, fv * v1)
    e2 = muladd(fu, u2, fv * v2)
    e12 = muladd(fu, u12, muladd(fv, v12, muladd(fuu * u1, u2, muladd(fuv, muladd(u1, v2, v1 * u2), fvv * v1 * v2))))
    return Hyper(f, e1, e2, e12)
end

# atan(y, x): with q = 1/(x² + y²), ∂y = x q, ∂x = -y q, ∂yy = -2xy q², ∂xx = 2xy q², ∂xy = (y² - x²) q²
function Base.atan(y::Hyper, x::Hyper)
    a, b = value(y), value(x)
    q = inv(muladd(b, b, a * a))
    fy, fx = b * q, -a * q
    q2 = q * q
    fyy = -2a * b * q2
    return chain_hyper2(y, x, atan(a, b), fy, fx, fyy, muladd(a, a, -b * b) * q2, -fyy)
end
Base.atan(y::Hyper, x::Real) = atan(y, Hyper(x, zero(x), zero(x), zero(x)))
Base.atan(y::Real, x::Hyper) = atan(Hyper(y, zero(y), zero(y), zero(y)), x)

# hypot(x, y) = r: ∂x = x/r, ∂y = y/r, ∂xx = y²/r³, ∂yy = x²/r³, ∂xy = -xy/r³
# As Base, an infinite value gives Inf, and two zero values give abs(x) (hypot is not differentiable there): a/r and
# b/r would be Inf/Inf, x/Inf or 0/0, NaN in every ε part.
function Base.hypot(x::Hyper, y::Hyper)
    a, b = value(x), value(y)
    r = hypot(a, b)
    isinf(r) && return Hyper(r, zero(r), zero(r), zero(r))
    iszero(r) && return abs(x)
    i = inv(r)
    fx, fy = a * i, b * i
    return chain_hyper2(x, y, r, fx, fy, fy * fy * i, -fx * fy * i, fx * fx * i)
end
Base.hypot(x::Hyper, y::Real) = hypot(x, Hyper(y, zero(y), zero(y), zero(y)))
Base.hypot(x::Real, y::Hyper) = hypot(Hyper(x, zero(x), zero(x), zero(x)), y)

# only need to compute exp/cis once (removed exp from derivatives_list)
function Base.exp(h::Hyper)
    f = exp(value(h))
    return chain_hyper(h, f, f, f)
end
function Base.cis(h::Hyper)
    f = cis(value(h))
    df = im * f
    return chain_hyper(h, f, df, -f)
end

# TODO: should be generated in Calculus, sinpi and cospi (erased here)

Base.checkindex(::Type{Bool}, inds::AbstractUnitRange, i::Hyper) = checkindex(Bool, inds, value(i))
