using Plots
using LinearAlgebra
using Random

x = range(-5, 5, length=400)
n = length(x)

# 평균이 0이고 커널이 k인 가우시안 프로세스에서 표본함수 m개를 샘플링
function sample_gp(k; m=5)
    K = [k(xᵢ, xⱼ) for xᵢ in x, xⱼ in x]
    L = cholesky(Symmetric(K + 1e-6 * I)).L
    return L * randn(n, m)
end

rbf(ℓ) = (x, y) -> exp(-(x - y)^2 / (2ℓ^2))
periodic(p, ℓ) = (x, y) -> exp(-2 * sin(π * abs(x - y) / p)^2 / ℓ^2)
linear(σb, σv) = (x, y) -> σb^2 + σv^2 * x * y
white(σ) = (x, y) -> σ^2 * (x == y)

function draw(kernels, titles, ylim, file)
    ps = []
    for (k, t) in zip(kernels, titles)
        p = plot(x, sample_gp(k), lw=1.5, label="", title=t, titlefontsize=11,
            xlims=(-5, 5), ylims=ylim, framestyle=:box, grid=false, tickfontsize=8)
        push!(ps, p)
    end
    plot(ps..., layout=(1, 3), size=(1000, 300), dpi=300, margin=3Plots.mm,
        plot_title=" ", plot_titlevspan=0.05)
    savefig(joinpath(@__DIR__, file))
end

# 그림 1: RBF 커널에서 길이 척도 ℓ의 효과
Random.seed!(3924)
draw([rbf(0.3), rbf(1.0), rbf(3.0)], ["ℓ = 0.3", "ℓ = 1", "ℓ = 3"], (-3.5, 3.5), "3924_1.png")

# 그림 2: 커널의 조합
Random.seed!(3924)
k₁ = (x, y) -> linear(0.5, 0.5)(x, y) + 0.3^2 * periodic(2.0, 1.0)(x, y)
k₂ = (x, y) -> rbf(2.0)(x, y) * periodic(2.0, 1.0)(x, y)
k₃ = (x, y) -> rbf(1.0)(x, y) + white(0.2)(x, y)
draw([k₁, k₂, k₃], ["Linear + Periodic", "RBF × Periodic", "RBF + White noise"], (-4, 4), "3924_2.png")
