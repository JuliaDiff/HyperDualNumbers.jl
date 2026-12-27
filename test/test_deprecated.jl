# The old names still work, and warn where Julia lets them.

@testset "Deprecated functions" begin
    h = Hyper(1.0, 2.0, 3.0, 4.0)
    @test (@test_deprecated eps1(h)) == 2.0
    @test (@test_deprecated eps2(h)) == 3.0
    @test (@test_deprecated eps1eps2(h)) == 4.0
    @test (@test_deprecated eps1(1.5)) == 0.0
end

@testset "Deprecated type aliases" begin
    for (old, new) in ((:hyper, :Hyper), (:hyper256, :Hyper256), (:hyper128, :Hyper128), (:hyper64, :Hyper64),
                       (:hyperComplex512, :HyperComplex512), (:hyperComplex256, :HyperComplex256),
                       (:hyperComplex128, :HyperComplex128))
        @test Base.isdeprecated(HyperDualNumbers, old)
        @test Base.isexported(HyperDualNumbers, old)
        @test getfield(HyperDualNumbers, old) === getfield(HyperDualNumbers, new)
    end
end
