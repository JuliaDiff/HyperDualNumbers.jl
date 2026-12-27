using HyperDualNumbers, SpecialFunctions, Test
import NaNMath

# The generated methods (src/rules.jl) against the symbolic derivatives
point(fsym) = fsym in (:acosh, :asec, :acsc, :asecd, :acscd, :acoth) ? 1.7 : 0.4
symbolic(ex) = @eval x -> $ex
hyperapprox(a, b; atol = 0) = all(isapprox(p(a), p(b); atol) for p in (realpart, ε₁part, ε₂part, ε₁ε₂part))

# functions whose derivatives depend on the sign of x (|x| in them): tested at -point too
negative_point(fsym) = fsym in (:asec, :acsc, :asecd, :acscd, :acsch)

@testset "rules agree with the reference list" begin
    for (fsym, dfex, d2fex) in HyperDualNumbers.derivative_reference_list, sgn in (1, -1)
        isdefined(SpecialFunctions, fsym) || isdefined(Base, fsym) || continue
        sgn == -1 && !negative_point(fsym) && continue
        f = isdefined(SpecialFunctions, fsym) ? getfield(SpecialFunctions, fsym) : getfield(Base, fsym)
        x, y, z, w = sgn * point(fsym), 0.3, -0.7, 0.2
        df, d2f = Base.invokelatest(symbolic(dfex), x), Base.invokelatest(symbolic(d2fex), x)
        h = f(Hyper(x, y, z, w))
        @test realpart(h) ≈ f(x)
        @test ε₁part(h) ≈ y * df
        @test ε₂part(h) ≈ z * df
        @test isapprox(ε₁ε₂part(h), w * df + y * z * d2f; atol = 1e-14, rtol = 1e-12)
        @test f(Hyper(Float32(x), 1.0f0, 1.0f0, 0.0f0)) isa Hyper{Float32}
    end
end

@testset "NaNMath rules" begin
    for fsym in HyperDualNumbers.nanmath_rules
        f, g = getfield(NaNMath, fsym), getfield(Base, fsym)
        x = point(fsym)
        h = Hyper(x, 0.3, -0.7, 0.2)
        @test hyperapprox(f(h), g(h))
        @test isnan(realpart(f(Hyper(-2.0, 1.0, 1.0, 0.0)))) || fsym in (:sin, :cos, :tan)
    end
end

@testset "NaNMath sin and cos at Inf" begin
    @test isnan(realpart(NaNMath.sin(Hyper(Inf, 1.0, 1.0, 0.0))))
    @test isnan(realpart(NaNMath.cos(Hyper(Inf, 1.0, 1.0, 0.0))))
    @test_throws DomainError sin(Hyper(Inf, 1.0, 1.0, 0.0))
end

@testset "degree inverse functions" begin
    x = 0.3
    @test ε₁part(asind(Hyper(x, 1.0, 1.0, 0.0))) ≈ rad2deg(1.0) / sqrt(1 - x^2)
    @test ε₁part(asecd(Hyper(1.7, 1.0, 1.0, 0.0))) ≈ rad2deg(1.0) / (1.7 * sqrt(1.7^2 - 1))
end

# d/dx asec(x) = 1/(|x| sqrt(x² - 1)) > 0 for x < -1 too, and the second derivative is odd
@testset "asec, acsc, acsch for x < 0" begin
    for (f, x) in ((asec, 2.0), (acsc, 2.0), (asecd, 2.0), (acscd, 2.0), (acsch, 0.4))
        hp, hm = f(Hyper(x, 1.0, 1.0, 0.0)), f(Hyper(-x, 1.0, 1.0, 0.0))
        @test ε₁part(hm) ≈ ε₁part(hp)
        @test ε₁ε₂part(hm) ≈ -ε₁ε₂part(hp)
    end
    @test ε₁part(asecd(Hyper(-2.0, 1.0, 0.0, 0.0))) ≈ rad2deg(1.0) / (2 * sqrt(3))
end

@testset "deprecated symbolic list" begin
    @test_deprecated HyperDualNumbers.symbolic_derivatives()
    @test Base.isdeprecated(HyperDualNumbers, :symbolic_derivative_list)
end

# to_nanmath runs while the package is precompiled, which coverage does not see: called here too
@testset "to_nanmath" begin
    @test HyperDualNumbers.to_nanmath(:(sqrt(x) + log(y) * z)) == :(NaNMath.sqrt(x) + NaNMath.log(y) * z)
    @test HyperDualNumbers.to_nanmath(:x) === :x
end
