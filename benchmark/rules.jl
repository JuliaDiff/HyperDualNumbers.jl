# Times the generated rules: julia --project=. benchmark/rules.jl  (BenchmarkTools from the global env)
using HyperDualNumbers, BenchmarkTools, NaNMath, SpecialFunctions
const FUNS = [(sqrt, 0.7), (cbrt, 0.7), (log, 0.7), (log1p, 0.7), (inv, 0.7), (tan, 0.7), (sec, 0.7), (csc, 0.7),
              (asin, 0.3), (acos, 0.3), (atan, 0.7), (asinh, 0.7), (acosh, 1.7), (atanh, 0.3), (sinh, 0.7), (cosh, 0.7),
              (tanh, 0.7), (erf, 0.7), (tand, 20.0), (NaNMath.log, 0.7), (NaNMath.acosh, 1.7), (NaNMath.asin, 0.3)]
for (f, x) in FUNS
    h = Ref(Hyper(x, 1.0, 1.0, 0.0))
    t = @belapsed $f($h[])
    println(rpad(string(f), 16), round(t * 1e9; digits = 2), " ns")
end
