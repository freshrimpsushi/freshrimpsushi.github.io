using Plots

rbf(d, ℓ; σ=1.0) = σ^2 * exp(-d^2 / (2ℓ^2))

# 왼쪽: 두 점의 차이 x - x′에 대한 커널 값
d = range(-5, 5, length=500)
p₁ = plot(d, rbf.(d, 0.3), lw=2, label="ℓ = 0.3", xlabel="x - x′", ylabel="k(x, x′)")
plot!(p₁, d, rbf.(d, 1.0), lw=2, label="ℓ = 1")
plot!(p₁, d, rbf.(d, 3.0), lw=2, label="ℓ = 3")
plot!(p₁, xlims=(-5, 5), ylims=(0, 1.05), framestyle=:box, grid=false, legend=:topright)

# 오른쪽: [-5, 5]의 100개의 점에 대한 공분산 행렬 (ℓ = 1)
x = range(-5, 5, length=100)
K = [rbf(xᵢ - xⱼ, 1.0) for xᵢ in x, xⱼ in x]
p₂ = heatmap(x, x, K, c=:viridis, aspect_ratio=1, xlims=(-5, 5), ylims=(-5, 5),
    xlabel="x", ylabel="x′", yflip=true, framestyle=:box, colorbar_title="k(x, x′)")

plot(p₁, p₂, layout=(1, 2), size=(1000, 400), dpi=300, margin=5Plots.mm)
savefig(joinpath(@__DIR__, "3925_1.png"))
