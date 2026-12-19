#=
Rules used to generate the methods `f(h::Hyper)`.

Each rule is `fsym => body`. The body is evaluated with `x` bound to the value of
the hyperdual and must assign `f` (the value f(x)), `df` (f'(x)) and `d2f` (f''(x)).
Unlike `derivative_reference_list` (the deprecated `symbolic_derivative_list`), a rule reuses `f`, `df` and named temporaries, so
the rules do the common-subexpression work themselves instead of leaving it to the
compiler: each transcendental call, `sqrt` and division is written once, and the
second derivative is expressed through the first (log'' = -log'^2, asin'' = x asin'^3).
At most one division per rule, besides the ones inside the called functions.
Constants are Irrationals (IrrationalConstants or src/constants.jl), always multiplied by
a value and never by each other or negated, so Float32 inputs stay Float32.
=#

# |x| on the real line, for the derivatives of asec, acsc, acsch (and the degree forms): 1/(|x| sqrt(x² - 1)).
# For a complex x the sign of its real part: z sqrt(z² - 1) is z² sqrt(1 - 1/z²), the principal branch, for Re z > 0,
# and -z sqrt(z² - 1) is for Re z < 0. The second derivatives, -x (2x² - 1) f'³, take the sign through f'.
absre(x) = ifelse(real(x) < 0, -x, x)

const hyper_rules = [
    :sqrt => :(f = sqrt(x); df = inv(2f); d2f = -2df * df * df),
    :cbrt => :(f = cbrt(x); df = inv(3 * f * f); d2f = -6f * df * df * df),
    :abs2 => :(f = abs2(x); df = 2x; d2f = 2one(x)),
    :inv => :(f = inv(x); df = -f * f; d2f = -2f * df),
    :log => :(f = log(x); df = inv(x); d2f = -df * df),
    :log10 => :(f = log10(x); df = inv(logten * x); d2f = -df * (logten * df)),
    :log2 => :(f = log2(x); df = inv(logtwo * x); d2f = -df * (logtwo * df)),
    :log1p => :(f = log1p(x); df = inv(x + 1); d2f = -df * df),
    :exp2 => :(f = exp2(x); df = logtwo * f; d2f = logtwo * df),
    :exp10 => :(f = exp10(x); df = logten * f; d2f = logten * df),
    :expm1 => :(f = expm1(x); df = f + 1; d2f = df),
    :sin => :((f, df) = sincos(x); d2f = -f),
    :cos => :((s, f) = sincos(x); df = -s; d2f = -f),
    :tan => :(f = tan(x); df = muladd(f, f, 1); d2f = 2f * df),
    :sec => :((s, c) = sincos(x); f = inv(c); t = s * f; df = f * t; d2f = f * muladd(t, t, f * f)),
    :csc => :((s, c) = sincos(x); f = inv(s); k = c * f; df = -f * k; d2f = f * muladd(k, k, f * f)),
    :cot => :(f = cot(x); df = -muladd(f, f, 1); d2f = -2f * df),
    :sind => :((f, c) = sincosd(x); df = degtorad * c; d2f = -(degtoradsq * f)),
    :cosd => :((s, f) = sincosd(x); df = -(degtorad * s); d2f = -(degtoradsq * f)),
    :tand => :(f = tand(x); df = degtorad * muladd(f, f, 1); d2f = degtorad * (2f * df)),
    :secd => :((s, c) = sincosd(x); f = inv(c); t = s * f; df = degtorad * (f * t); d2f = degtoradsq * (f * muladd(t, t, f * f))),
    :cscd => :((s, c) = sincosd(x); f = inv(s); k = c * f; df = -(degtorad * (f * k)); d2f = degtoradsq * (f * muladd(k, k, f * f))),
    :cotd => :(f = cotd(x); df = -(degtorad * muladd(f, f, 1)); d2f = degtorad * (-2f * df)),
    :asin => :(f = asin(x); df = inv(sqrt(muladd(-x, x, 1))); d2f = x * df * df * df),
    :acos => :(f = acos(x); g = inv(sqrt(muladd(-x, x, 1))); df = -g; d2f = -x * g * g * g),
    :atan => :(f = atan(x); df = inv(muladd(x, x, 1)); d2f = -2x * df * df),
    :asec => :(f = asec(x); df = inv(sqrt(muladd(x, x, -1)) * absre(x)); d2f = -x * muladd(2x, x, -1) * df * df * df),
    :acsc => :(f = acsc(x); df = -inv(sqrt(muladd(x, x, -1)) * absre(x)); d2f = -x * muladd(2x, x, -1) * df * df * df),
    :acot => :(f = acot(x); df = -inv(muladd(x, x, 1)); d2f = 2x * df * df),
    :asind => :(f = asind(x); g = inv(sqrt(muladd(-x, x, 1))); df = radtodeg * g; d2f = x * df * g * g),
    :acosd => :(f = acosd(x); g = inv(sqrt(muladd(-x, x, 1))); df = -(radtodeg * g); d2f = x * df * g * g),
    :atand => :(f = atand(x); g = inv(muladd(x, x, 1)); df = radtodeg * g; d2f = -2x * df * g),
    :asecd => :(f = asecd(x); g = inv(sqrt(muladd(x, x, -1)) * absre(x)); df = radtodeg * g; d2f = -x * muladd(2x, x, -1) * df * g * g),
    :acscd => :(f = acscd(x); g = inv(sqrt(muladd(x, x, -1)) * absre(x)); df = -(radtodeg * g); d2f = -x * muladd(2x, x, -1) * df * g * g),
    :acotd => :(f = acotd(x); g = inv(muladd(x, x, 1)); df = -(radtodeg * g); d2f = -2x * df * g),
    # sinh and cosh (and the pairs below) are two calls: one exp and 1/exp would lose
    # accuracy near 0 and overflow early for large x
    :sinh => :(f = sinh(x); df = cosh(x); d2f = f),
    :cosh => :(f = cosh(x); df = sinh(x); d2f = f),
    :tanh => :(f = tanh(x); df = muladd(-f, f, 1); d2f = -2f * df),
    :sech => :(f = sech(x); t = tanh(x); df = -f * t; d2f = f * muladd(2t, t, -1)),
    :csch => :(f = inv(sinh(x)); k = cosh(x) * f; df = -k * f; d2f = f * muladd(k, k, f * f)),
    :coth => :(s = inv(sinh(x)); f = cosh(x) * s; df = -s * s; d2f = -2f * df),
    :asinh => :(f = asinh(x); g = inv(sqrt(muladd(x, x, 1))); df = g; d2f = -x * g * g * g),
    :acosh => :(f = acosh(x); g = inv(sqrt(muladd(x, x, -1))); df = g; d2f = -x * g * g * g),
    :atanh => :(f = atanh(x); df = inv(muladd(-x, x, 1)); d2f = 2x * df * df),
    :asech => :(f = asech(x); df = -inv(sqrt(muladd(-x, x, 1)) * x); d2f = x * muladd(2x, x, -1) * df * df * df),
    :acsch => :(f = acsch(x); df = -inv(sqrt(muladd(x, x, 1)) * absre(x)); d2f = -x * muladd(2x, x, 1) * df * df * df),
    :acoth => :(f = acoth(x); df = inv(muladd(-x, x, 1)); d2f = 2x * df * df),
    :deg2rad => :(f = deg2rad(x); df = degtorad * one(x); d2f = zero(x)),
    :rad2deg => :(f = rad2deg(x); df = radtodeg * one(x); d2f = zero(x)),
    :erf => :(f = erf(x); df = invsqrtπ * (2exp(-x * x)); d2f = -2x * df),
    :erfinv => :(f = erfinv(x); df = halfsqrtpi * exp(f * f); d2f = 2f * df * df),
    :erfc => :(f = erfc(x); df = -(invsqrtπ * (2exp(-x * x))); d2f = -2x * df),
    :erfi => :(f = erfi(x); df = invsqrtπ * (2exp(x * x)); d2f = 2x * df),
    :cospi => :((s, f) = sincospi(x); df = -(π * s); d2f = -(pisq * f)),
    :sinpi => :((f, c) = sincospi(x); df = π * c; d2f = -(pisq * f)),
    :tanpi => :(f = tanpi(x); df = π * muladd(f, f, 1); d2f = 2f * (π * df)),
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
    @inline function $fname(h::Hyper)
        x = value(h)
        $body
        return chain_hyper(h, f, df, d2f)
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
