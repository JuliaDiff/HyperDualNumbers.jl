#=
Rules used to generate the methods `f(h::Hyper)`.

Each rule is `fsym => body`. The body is evaluated with `x` bound to the value of
the hyperdual and must assign `f` (the value f(x)), `df` (f'(x)) and `d2f` (f''(x)).
Unlike `symbolic_derivative_list`, a rule may reuse `f` and `df` and any temporary,
so every transcendental call is made once: e.g. log'' = -(log')^2, tan' = 1 + tan^2.
Constants are IrrationalConstants (logtwo, invsqrtπ, ...) or built from `one(x)`,
and an Irrational is always multiplied by a value first, so Float32 inputs stay Float32.
=#
const hyper_rules = [
    :sqrt => :(f = sqrt(x); df = inv(2f); d2f = -df / (2x)),
    :cbrt => :(f = cbrt(x); df = inv(3 * f * f); d2f = -2df / (3x)),
    :abs2 => :(f = abs2(x); df = 2x; d2f = 2one(x)),
    :inv => :(f = inv(x); df = -f * f; d2f = -2f * df),
    :log => :(f = log(x); df = inv(x); d2f = -df * df),
    :log10 => :(f = log10(x); df = inv(logten * x); d2f = -df / x),
    :log2 => :(f = log2(x); df = inv(logtwo * x); d2f = -df / x),
    :log1p => :(f = log1p(x); df = inv(x + 1); d2f = -df * df),
    :exp2 => :(f = exp2(x); df = f * logtwo; d2f = df * logtwo),
    :exp10 => :(f = exp10(x); df = f * logten; d2f = df * logten),
    :expm1 => :(f = expm1(x); df = f + 1; d2f = df),
    :sin => :((f, df) = sincos(x); d2f = -f),
    :cos => :((s, f) = sincos(x); df = -s; d2f = -f),
    :tan => :(f = tan(x); df = muladd(f, f, 1); d2f = 2f * df),
    :sec => :((s, c) = sincos(x); f = inv(c); t = s * f; df = f * t; d2f = f * muladd(t, t, f * f)),
    :csc => :((s, c) = sincos(x); f = inv(s); k = c * f; df = -f * k; d2f = f * muladd(k, k, f * f)),
    :cot => :(f = cot(x); df = -muladd(f, f, 1); d2f = -2f * df),
    :sind => :(r = deg2rad(one(x)); (f, c) = sincosd(x); df = r * c; d2f = -(r * r) * f),
    :cosd => :(r = deg2rad(one(x)); (s, f) = sincosd(x); df = -r * s; d2f = -(r * r) * f),
    :tand => :(r = deg2rad(one(x)); f = tand(x); df = r * muladd(f, f, 1); d2f = 2r * f * df),
    :secd => :(r = deg2rad(one(x)); (s, c) = sincosd(x); f = inv(c); t = s * f; df = r * f * t; d2f = (r * r) * f * muladd(t, t, f * f)),
    :cscd => :(r = deg2rad(one(x)); (s, c) = sincosd(x); f = inv(s); k = c * f; df = -r * f * k; d2f = (r * r) * f * muladd(k, k, f * f)),
    :cotd => :(r = deg2rad(one(x)); f = cotd(x); df = -r * muladd(f, f, 1); d2f = -2r * f * df),
    :asin => :(f = asin(x); df = inv(sqrt(muladd(-x, x, 1))); d2f = x * df * df * df),
    :acos => :(f = acos(x); g = inv(sqrt(muladd(-x, x, 1))); df = -g; d2f = -x * g * g * g),
    :atan => :(f = atan(x); df = inv(muladd(x, x, 1)); d2f = -2x * df * df),
    :asec => :(f = asec(x); p = muladd(x, x, -1); df = inv(sqrt(p) * x); d2f = -df * x * (inv(p) + inv(x * x))),
    :acsc => :(f = acsc(x); p = muladd(x, x, -1); df = -inv(sqrt(p) * x); d2f = -df * x * (inv(p) + inv(x * x))),
    :acot => :(f = acot(x); df = -inv(muladd(x, x, 1)); d2f = 2x * df * df),
    :asind => :(R = rad2deg(one(x)); f = asind(x); g = inv(sqrt(muladd(-x, x, 1))); df = R * g; d2f = x * df * g * g),
    :acosd => :(R = rad2deg(one(x)); f = acosd(x); g = inv(sqrt(muladd(-x, x, 1))); df = -R * g; d2f = x * df * g * g),
    :atand => :(R = rad2deg(one(x)); f = atand(x); g = inv(muladd(x, x, 1)); df = R * g; d2f = -2x * df * g),
    :asecd => :(R = rad2deg(one(x)); f = asecd(x); p = muladd(x, x, -1); df = R * inv(sqrt(p) * x); d2f = -df * x * (inv(p) + inv(x * x))),
    :acscd => :(R = rad2deg(one(x)); f = acscd(x); p = muladd(x, x, -1); df = -R * inv(sqrt(p) * x); d2f = -df * x * (inv(p) + inv(x * x))),
    :acotd => :(R = rad2deg(one(x)); f = acotd(x); g = inv(muladd(x, x, 1)); df = -R * g; d2f = -2x * df * g),
    :sinh => :(f = sinh(x); df = cosh(x); d2f = f),
    :cosh => :(f = cosh(x); df = sinh(x); d2f = f),
    :tanh => :(f = tanh(x); df = muladd(-f, f, 1); d2f = -2f * df),
    :sech => :(f = sech(x); t = tanh(x); df = -f * t; d2f = f * muladd(2t, t, -1)),
    :csch => :(f = inv(sinh(x)); k = cosh(x) * f; df = -k * f; d2f = f * muladd(k, k, f * f)),
    :coth => :(s = inv(sinh(x)); f = cosh(x) * s; df = -s * s; d2f = -2f * df),
    :asinh => :(f = asinh(x); g = inv(sqrt(muladd(x, x, 1))); df = g; d2f = -x * g * g * g),
    :acosh => :(f = acosh(x); g = inv(sqrt(x + 1) * sqrt(x - 1)); df = g; d2f = -x * g * g * g),
    :atanh => :(f = atanh(x); df = inv(muladd(-x, x, 1)); d2f = 2x * df * df),
    :asech => :(f = asech(x); p = muladd(-x, x, 1); df = -inv(sqrt(p) * x); d2f = -df * x * (inv(x * x) - inv(p))),
    :acsch => :(f = acsch(x); p = muladd(x, x, 1); df = -inv(sqrt(p) * x); d2f = -df * x * (inv(p) + inv(x * x))),
    :acoth => :(f = acoth(x); df = inv(muladd(-x, x, 1)); d2f = 2x * df * df),
    :deg2rad => :(f = deg2rad(x); df = deg2rad(one(x)); d2f = zero(x)),
    :rad2deg => :(f = rad2deg(x); df = rad2deg(one(x)); d2f = zero(x)),
    :erf => :(f = erf(x); df = invsqrtπ * (2exp(-x * x)); d2f = -2x * df),
    :erfinv => :(f = erfinv(x); df = sqrtπ * exp(f * f) / 2; d2f = 2f * df * df),
    :erfc => :(f = erfc(x); df = -(invsqrtπ * (2exp(-x * x))); d2f = -2x * df),
    :erfi => :(f = erfi(x); df = invsqrtπ * (2exp(x * x)); d2f = 2x * df),
    :cospi => :((s, f) = sincospi(x); df = -(π * s); d2f = -(π * (π * f))),
    :sinpi => :((f, c) = sincospi(x); df = π * c; d2f = -(π * (π * f))),
]

# Functions whose `NaNMath` version gets a `Hyper` method.
const nanmath_rules = (:sin, :cos, :tan, :asin, :acos, :acosh, :atanh, :log, :log2, :log10, :log1p)

# NaNMath has no sincos, and Base.sincos throws at ±Inf where NaNMath.sin returns NaN,
# so the NaNMath versions of sin and cos use their own bodies.
const nanmath_bodies = Dict(
    :sin => :(f = sin(x); df = cos(x); d2f = -f),
    :cos => :(f = cos(x); df = -sin(x); d2f = -f),
)

# Replace every call to a function NaNMath provides (sqrt, log, ...) by the NaNMath one.
function to_nanmath(ex::Expr)
    args = Any[to_nanmath(a) for a in ex.args]
    if ex.head === :call && ex.args[1] isa Symbol && isdefined(NaNMath, ex.args[1]) &&
       parentmodule(getfield(NaNMath, ex.args[1])) === NaNMath
        args[1] = :(NaNMath.$(ex.args[1]))
    end
    return Expr(ex.head, args...)
end
to_nanmath(ex) = ex

hyper_method(fname, body) = quote
    function $fname(h::Hyper)
        x, y, z, w = value(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h)
        $body
        return Hyper(f, y * df, z * df, muladd(w, df, y * z * d2f))
    end
end

for (fsym, body) in hyper_rules
    mod = isdefined(SpecialFunctions, fsym) ? SpecialFunctions :
          isdefined(Base, fsym)             ? Base             :
          isdefined(Base.Math, fsym)        ? Base.Math        :
          nothing
    if mod !== nothing
        eval(hyper_method(:($mod.$fsym), body))
    end
    if fsym in nanmath_rules
        eval(hyper_method(:(NaNMath.$fsym), to_nanmath(get(nanmath_bodies, fsym, body))))
    end
end
