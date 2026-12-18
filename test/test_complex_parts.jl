# real, imag and conj of a hyperdual with complex parts act on every part, and sincos equals (sin, cos)
using HyperDualNumbers, Test

@testset "real, imag, conj of Hyper{<:Complex}" begin
    h = Hyper(1.0 + 2.0im, 3.0 - 1.0im, -0.5 + 4.0im, 2.0 + 0.25im)
    for (op, f) in ((real, real), (imag, imag), (conj, conj))
        r = op(h)
        @test realpart(r) == f(realpart(h))
        @test ε₁part(r) == f(ε₁part(h))
        @test ε₂part(r) == f(ε₂part(h))
        @test ε₁ε₂part(r) == f(ε₁ε₂part(h))
    end
    @test real(h) + im * imag(h) == h
    @test isequal(real(h) + im * imag(h), h)
    @test isequal(conj(conj(h)), h)
    # a complex function of a real parameter: the parts of real(f(x)) are the second-order derivatives of real ∘ f
    f(x) = exp((0.3 + 1.2im) * x) * (x^2 + im)
    x = Hyper(0.7, 1.0, 1.0, 0.0)
    g(x) = real(f(x))
    d1(x) = real(exp((0.3 + 1.2im) * x) * ((0.3 + 1.2im) * (x^2 + im) + 2x))
    @test isapprox(ε₁part(g(x)), d1(0.7))
    @test isapprox(ε₁ε₂part(g(x)), (d1(0.7 + 1e-6) - d1(0.7 - 1e-6)) / 2e-6; rtol = 1e-7)
    # real hyperduals
    y = Hyper(1.5, 2.0, 3.0, 4.0)
    @test isequal(real(y), y)
    @test isequal(imag(y), zero(y))
    @test isequal(conj(y), y)
end

@testset "sincos, sin, cos" begin
    for h in (Hyper(0.3, 1.0, 2.0, 0.5), Hyper(-1.2, 0.0, 1.0, 0.0), Hyper(0.4 + 0.2im, 1.0 - 1.0im, 0.5im, 2.0))
        a, b, c, d = realpart(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h)
        s, co = sincos(h)
        # f(a) + f'(a) (b ε₁ + c ε₂ + d ε₁ε₂) + f''(a) b c ε₁ε₂, with sin'' = -sin and cos'' = -cos
        @test realpart(s) ≈ sin(a) && ε₁part(s) ≈ cos(a) * b && ε₂part(s) ≈ cos(a) * c && ε₁ε₂part(s) ≈ cos(a) * d - sin(a) * b * c
        @test realpart(co) ≈ cos(a) && ε₁part(co) ≈ -sin(a) * b && ε₂part(co) ≈ -sin(a) * c && ε₁ε₂part(co) ≈ -sin(a) * d - cos(a) * b * c
        @test isequal(sin(h), s) && isequal(cos(h), co)
    end
end
