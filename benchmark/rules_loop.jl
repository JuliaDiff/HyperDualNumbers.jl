# Times every rule over a vector of 1000 hyperduals (map!), in ns per element.
using HyperDualNumbers, BenchmarkTools, SpecialFunctions
import NaNMath
point(fsym) = fsym in (:acosh, :asec, :acsc, :asecd, :acscd, :acoth) ? 1.7 : 0.4
fun(fsym) = isdefined(SpecialFunctions, fsym) ? getfield(SpecialFunctions, fsym) : getfield(Base, fsym)
cases = [(string(fsym), fun(fsym), point(fsym)) for (fsym, _, _) in HyperDualNumbers.derivative_reference_list]
for fsym in (:sin, :cos, :tan, :asin, :acos, :acosh, :atanh, :log, :log2, :log10, :log1p)
    push!(cases, ("NaNMath." * string(fsym), getfield(NaNMath, fsym), point(fsym)))
end
for (name, f, x) in cases
    v = [Hyper(x * (1 + 0.01 * rand()), 1.0, 1.0, 0.0) for _ in 1:1000]
    out = similar(v)
    t = try
        @belapsed map!($f, $out, $v)
    catch err
        println(name, '\t', nameof(typeof(err)))
        continue
    end
    println(name, '\t', round(t * 1e9 / length(v); digits = 2))
end
