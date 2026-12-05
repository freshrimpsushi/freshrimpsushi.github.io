using Plots
using LinearAlgebra
using Random

Random.seed!(3927)

σ, ℓ = 0.1, 0.2
f(x) = sin(2π * x)
k(x, y) = exp(-(x - y)^2 / (2ℓ^2))
kmat(a, b) = [k(aᵢ, bⱼ) for aᵢ in a, bⱼ in b]

# 관측 데이터
n = 200
x = sort(rand(n))
y = f.(x) + σ * randn(n)
z = range(-0.35, 1.35, length=300)

# 가우스 과정 회귀
function gpr(z)
    A = kmat(x, x) + σ^2 * I
    Kzx = kmat(z, x)
    m = Kzx * (A \ y)
    v = [k(zᵢ, zᵢ) for zᵢ in z] - vec(sum(Kzx' .* (A \ Kzx'), dims=1))
    return m, sqrt.(max.(v, 0))
end

# 희소 가우스 과정 회귀: 유도점 u
function sgpr(z, u)
    Kmm = kmat(u, u) + 1e-10 * I
    Kmn = kmat(u, x)
    Kzm = kmat(z, u)
    Q = σ^2 * Kmm + Kmn * Kmn'
    m = Kzm * (Q \ (Kmn * y))
    v = [k(zᵢ, zᵢ) for zᵢ in z] - vec(sum(Kzm' .* (Kmm \ Kzm'), dims=1)) +
        σ^2 * vec(sum(Kzm' .* (Q \ Kzm'), dims=1))
    return m, sqrt.(max.(v, 0))
end

# 유도점 20개만으로도 가우스 과정 회귀(n = 200)와 거의 같은 결과를 얻는지 확인
m₀, s₀ = gpr(z)
m₁, s₁ = sgpr(z, range(0, 1, length=20))
println("M = 20: max |Δm| = ", maximum(abs.(m₀ - m₁)), ", max |Δs| = ", maximum(abs.(s₀ - s₁)))

ps = []
for M in [3, 5, 10]
    u = range(0, 1, length=M)
    m, s = sgpr(z, u)
    p = plot(z, m, ribbon=1.96s, fillalpha=0.2, lw=2, lc=:royalblue, fc=:royalblue, label="",
        title="M = $M", titlefontsize=11, xlims=(-0.35, 1.35), ylims=(-3, 3),
        framestyle=:box, grid=false, tickfontsize=8)
    scatter!(p, x, y, ms=1.5, msw=0, mc=:gray, ma=0.5, label="")
    plot!(p, z, m₀, lw=1.5, ls=:dash, lc=:black, label="")
    scatter!(p, u, fill(-2.7, M), marker=:utriangle, ms=5, mc=:tomato, msw=0, label="")
    push!(ps, p)
end
plot(ps..., layout=(1, 3), size=(1000, 300), dpi=300, margin=3Plots.mm,
    plot_title=" ", plot_titlevspan=0.05)
savefig(joinpath(@__DIR__, "3927_1.png"))
