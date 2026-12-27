using HyperDualNumbers, Test
import NaNMath

# Division and powers against the previous closed forms (Taylor expansions from sage)
parts(h) = (realpart(h), ε₁part(h), ε₂part(h), ε₁ε₂part(h))
close(h, r) = all(isapprox(p, q; rtol = 1e-13, atol = 1e-13) || (isnan(p) && isnan(q)) for (p, q) in zip(parts(h), r))

div_ref(x, y, z, w, a, b, c, d) = (x/a, y/a - b*x/a^2, z/a - c*x/a^2, w/a + 2*b*c*x/a^3 - d*x/a^2 - c*y/a^2 - b*z/a^2)
pow_ref(x, y, z, w, a, b, c, d) = (x^a, a*x^(a - 1)*y + b*x^a*log(x), a*x^(a - 1)*z + c*x^a*log(x),
    a^2*x^(a - 2)*y*z + a*c*x^(a - 1)*y*log(x) + a*b*x^(a - 1)*z*log(x) + b*c*x^a*log(x)^2 - a*x^(a - 2)*y*z + a*w*x^(a - 1) + c*x^(a - 1)*y + b*x^(a - 1)*z + d*x^a*log(x))
powc_ref(x, y, z, w, a) = (x^a, a*x^(a - 1)*y, a*x^(a - 1)*z, a^2*x^(a - 2)*y*z - a*x^(a - 2)*y*z + a*w*x^(a - 1))
cpow_ref(x, a, b, c, d) = (x^a, b*x^a*log(x), c*x^a*log(x), b*c*x^a*log(x)^2 + d*x^a*log(x))

@testset "division" begin
    for (x, a) in ((0.7, 1.3), (-2.0, 0.4), (3.0, -1.5), (0.0, 2.0))
        y, z, w, b, c, d = 0.3, -0.7, 0.2, 1.1, -0.4, 0.6
        @test close(Hyper(x, y, z, w) / Hyper(a, b, c, d), div_ref(x, y, z, w, a, b, c, d))
        @test close(2.5 / Hyper(a, b, c, d), div_ref(2.5, 0, 0, 0, a, b, c, d))
    end
    h = Hyper(1.7, 0.3, -0.7, 0.2)
    @test realpart(h / h) == 1
    @test close(Hyper(1.0 + 2im, 0.3, -0.7im, 0.2) / Hyper(0.5 - 1im, 1.1, 0.4, -0.6), div_ref(1.0 + 2im, 0.3, -0.7im, 0.2, 0.5 - 1im, 1.1, 0.4, -0.6))
end

@testset "powers" begin
    y, z, w, b, c, d = 0.3, -0.7, 0.2, 1.1, -0.4, 0.6
    for (x, a) in ((0.7, 1.3), (2.0, -0.5), (1.5, 3.0))
        @test close(Hyper(x, y, z, w)^Hyper(a, b, c, d), pow_ref(x, y, z, w, a, b, c, d))
        @test close(NaNMath.pow(Hyper(x, y, z, w), Hyper(a, b, c, d)), pow_ref(x, y, z, w, a, b, c, d))
        @test close(Hyper(x, y, z, w)^a, powc_ref(x, y, z, w, a))
        @test close(NaNMath.pow(Hyper(x, y, z, w), a), powc_ref(x, y, z, w, a))
        @test close(x^Hyper(a, b, c, d), cpow_ref(x, a, b, c, d))
        @test close(NaNMath.pow(x, Hyper(a, b, c, d)), cpow_ref(x, a, b, c, d))
    end
    for (x, n) in ((-1.5, 5), (0.0, 4), (2.0, -3), (0.7, 2), (-0.7, 3))
        @test close(Hyper(x, y, z, w)^n, powc_ref(x, y, z, w, n))
    end
    for x in (-1.5, 0.0, 0.7)
        h = Hyper(x, y, z, w)
        @test close(h^2, parts(h * h))
        @test close(h^3, parts(h * h * h))
    end
    @test close(Hyper(0.0, y, z, w)^2.5, powc_ref(0.0, y, z, w, 2.5))
    # at 0 the old form gave Inf - Inf = NaN in the ε₁ε₂ part; a (a-1) x^(a-2) y z gives the infinite limit
    h = Hyper(0.0, y, z, w)^(1//2)
    @test all(parts(h)[1:3] .== powc_ref(0.0, y, z, w, 1//2)[1:3]) && isinf(ε₁ε₂part(h))
    # x^(a-2) under- or overflows while x^a is fine: the three powers are taken separately
    for (x, a) in ((1e300, 0.1), (1e-300, 1.5), (1e-200, 0.5))
        @test realpart(Hyper(x, y, z, w)^a) == x^a && ε₁part(Hyper(x, y, z, w)^a) ≈ a * x^(a - 1) * y
    end
    for a in (1, 2, 3, 0.5, 2.5)
        h = Hyper(0.0, y, z, w)^a
        @test realpart(h) == 0.0^a && ε₁part(h) == a * 0.0^(a - 1) * y
    end
    @test close(ℯ^Hyper(0.4, b, c, d), cpow_ref(ℯ, 0.4, b, c, d))
    @test close(exp(Hyper(0.4, b, c, d)), cpow_ref(ℯ, 0.4, b, c, d))
    @test isnan(realpart(NaNMath.pow(Hyper(-2.0, y, z, w), Hyper(0.5, b, c, d))))
end

@testset "cis" begin
    a, b, c, d = 0.4, 1.1, -0.4, 0.6
    h = cis(Hyper(a, b, c, d))
    @test close(h, parts(cos(Hyper(a, b, c, d)) + im * sin(Hyper(a, b, c, d))))
end

@testset "checkindex and convert" begin
    @test checkindex(Bool, 1:3, Hyper(2, 0, 0, 0))
    @test !checkindex(Bool, 1:3, Hyper(5, 0, 0, 0))
    @test convert(Float64, Hyper(2.0, 0.0, 0.0, 0.0)) === 2.0
    @test_throws InexactError convert(Float64, Hyper(2.0, 1.0, 0.0, 0.0))
end

@testset "sincospi, sincosd, atan, hypot, h/n, negative powers, abs" begin
    h = Hyper(0.4, 0.3, -0.7, 0.2)
    g = Hyper(-1.3, 1.1, 0.4, -0.6)
    s, c = sincospi(h)
    @test close(s, parts(sinpi(h))) && close(c, parts(cospi(h)))
    s, c = sincosd(h)
    @test close(s, parts(sind(h))) && close(c, parts(cosd(h)))
    # atan(y, x) = atan(y/x) for x > 0 (-g has a positive value)
    @test close(atan(h, -g), parts(atan(h / -g)))
    @test close(atan(g, Hyper(2.0, 0.5, -0.1, 0.3)), parts(atan(g / Hyper(2.0, 0.5, -0.1, 0.3))))
    @test close(atan(h, 2.0), parts(atan(h / 2.0)))
    @test close(atan(0.7, -g), parts(atan(0.7 / -g)))
    @test close(hypot(h, g), parts(sqrt(h * h + g * g)))
    @test close(hypot(h, 2.0), parts(sqrt(h * h + 4.0)))
    @test close(hypot(2.0, g), parts(sqrt(4.0 + g * g)))
    # as Base at r = 0 and r = Inf: no NaN in the ε parts
    @test parts(hypot(Hyper(0.0), Hyper(0.0))) == (0.0, 0.0, 0.0, 0.0)
    @test parts(hypot(Hyper(0.0, 1.0, 0.0, 0.0), 0.0)) == (0.0, 1.0, 0.0, 0.0)
    @test parts(hypot(Hyper(Inf), Hyper(1.0, 1.0, 1.0, 0.0))) == (Inf, 0.0, 0.0, 0.0)
    @test parts(hypot(Hyper(1.0, 1.0, 1.0, 0.0), -Inf)) == (Inf, 0.0, 0.0, 0.0)
    # x^(a-2) subnormal: x^a and x^(a-1) taken apart, at full precision
    # (a variable exponent: a literal ^-1 is inv(h) and never reaches pow_ladder)
    a = -1
    for x in (1e104, 1e106, 1e107)
        hx = Hyper(x, 1.0, 1.0, 0.0)^a # not h: the tests below use the h of this testset
        @test realpart(hx) ≈ inv(x) rtol = 2eps()
        @test ε₁part(hx) ≈ -inv(x)^2 rtol = 4eps()
    end
    @test close(h / 3, parts(h * (1 / 3)))
    @test realpart(h / 3) == 0.4 / 3
    @test (Hyper(1.0f0, 1.0f0, 1.0f0, 0.0f0) / 3) isa Hyper{Float32}
    @test close(h^-1, parts(inv(h)))
    @test close(h^-2, parts(inv(h * h)))
    @test close(g^-2, parts(inv(g * g)))
    old_abs(h) = ((a, b, c, d) = parts(h); ((a > 0) - (a < 0) + (a == 0) * ((b + c > 0) - (b + c < 0) + (b + c == 0) * ((d ≥ 0) - (d < 0)))) * h)
    for t in (h, g, Hyper(0.0, 1.0, -2.0, 0.5), Hyper(0.0, 1.0, -1.0, -0.5), Hyper(0.0, 1.0, -1.0, 0.5), Hyper(0.0, 0.0, 0.0, 0.0), Hyper(-0.0, 0.0, 0.0, -1.0))
        @test isequal(abs(t), old_abs(t))
    end
    isdefined(Base, :tanpi) && @test close(tanpi(h), parts(sinpi(h) / cospi(h)))
end
