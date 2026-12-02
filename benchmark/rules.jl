# Times every generated rule on one Hyper{Float64}:
#   julia --project=. benchmark/rules.jl > out.tsv   (BenchmarkTools from the global environment)
using HyperDualNumbers, BenchmarkTools, SpecialFunctions
import NaNMath

point(fsym) = fsym in (:acosh, :asec, :acsc, :asecd, :acscd, :acoth) ? 1.7 : 0.4
fun(fsym) = isdefined(SpecialFunctions, fsym) ? getfield(SpecialFunctions, fsym) : getfield(Base, fsym)

cases = [(string(fsym), fun(fsym), point(fsym)) for (fsym, _, _) in HyperDualNumbers.derivative_reference_list]
for fsym in (:sin, :cos, :tan, :asin, :acos, :acosh, :atanh, :log, :log2, :log10, :log1p)
    push!(cases, ("NaNMath." * string(fsym), getfield(NaNMath, fsym), point(fsym)))
end
for (name, f, x) in cases
    h = Ref(Hyper(x, 1.0, 1.0, 0.0))
    t = try
        @belapsed $f($h[])
    catch err
        println(name, "	", nameof(typeof(err)))
        continue
    end
    println(name, '\t', round(t * 1e9; digits = 2))
end
