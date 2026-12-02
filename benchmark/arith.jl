# Times the hand-written arithmetic on one Hyper{Float64}, in ns:
#   julia --project=. benchmark/arith.jl   (BenchmarkTools from the global environment)
using HyperDualNumbers, BenchmarkTools
import NaNMath
a = Ref(Hyper(0.7, 0.3, -0.7, 0.2)); b = Ref(Hyper(1.3, 1.1, -0.4, 0.6))
cases = [
    ("h1 / h2", () -> @belapsed($a[] / $b[])),
    ("n / h", () -> @belapsed(2.5 / $b[])),
    ("h^2", () -> @belapsed($a[]^2)),
    ("h^3", () -> @belapsed($a[]^3)),
    ("h^5", () -> @belapsed($a[]^$(Ref(5))[])),
    ("h^1.3", () -> @belapsed($a[]^$(Ref(1.3))[])),
    ("h1^h2", () -> @belapsed($a[]^$b[])),
    ("NaNMath.pow(h1, h2)", () -> @belapsed(NaNMath.pow($a[], $b[]))),
    ("NaNMath.pow(h, 1.3)", () -> @belapsed(NaNMath.pow($a[], $(Ref(1.3))[]))),
    ("2.5^h", () -> @belapsed($(Ref(2.5))[]^$b[])),
    ("ℯ^h", () -> @belapsed(ℯ^$b[])),
    ("exp", () -> @belapsed(exp($b[]))),
    ("cis", () -> @belapsed(cis($b[]))),
    ("h / 3", () -> @belapsed($a[] / $(Ref(3.0))[])),
    ("h^-1", () -> @belapsed($a[]^-1)),
    ("h^-2", () -> @belapsed($a[]^-2)),
    ("abs", () -> @belapsed(abs($a[]))),
    ("sincosd", () -> @belapsed(sincosd($a[]))),
    ("sincospi", () -> @belapsed(sincospi($a[]))),
    ("atan(h1, h2)", () -> @belapsed(atan($a[], $b[]))),
    ("hypot(h1, h2)", () -> @belapsed(hypot($a[], $b[]))),
]
for (name, run) in cases
    t = try
        run()
    catch err
        println(name, '\t', nameof(typeof(err)))
        continue
    end
    println(name, '\t', round(t * 1e9; digits = 2))
end
