using Plots
using LinearAlgebra
using Random

# 씨앗점들의 들로네 삼각분할을 구하고, 삼각형마다 원자를 하나씩 두어
# 이웃한 삼각형끼리 결합시키면 모든 원자가 이웃 셋과 결합한 2차원 그물 구조를 얻는다.
# 씨앗점이 삼각 격자이면 벌집 구조(결정), 무질서하면 연속 무작위 그물 구조(비정질)가 된다.

function circumcircle(a, b, c)
    d = 2 * (a[1] * (b[2] - c[2]) + b[1] * (c[2] - a[2]) + c[1] * (a[2] - b[2]))
    ux = (dot(a, a) * (b[2] - c[2]) + dot(b, b) * (c[2] - a[2]) + dot(c, c) * (a[2] - b[2])) / d
    uy = (dot(a, a) * (c[1] - b[1]) + dot(b, b) * (a[1] - c[1]) + dot(c, c) * (b[1] - a[1])) / d
    return [ux, uy], norm([ux, uy] - a)
end

function delaunay(P; rmax=1.5)
    n = length(P)
    T = NTuple{3,Int}[]
    for i in 1:n, j in i+1:n
        norm(P[i] - P[j]) > 2rmax && continue
        for k in j+1:n
            (norm(P[i] - P[k]) > 2rmax || norm(P[j] - P[k]) > 2rmax) && continue
            abs(det([P[j] - P[i] P[k] - P[i]])) < 1e-9 && continue
            c, r = circumcircle(P[i], P[j], P[k])
            r > rmax && continue
            all(l -> l in (i, j, k) || norm(P[l] - c) > r - 1e-9, 1:n) && push!(T, (i, j, k))
        end
    end
    return T
end

function network(P; relax=200)
    T = delaunay(P)
    X = [(P[i] + P[j] + P[k]) / 3 for (i, j, k) in T]
    B = Tuple{Int,Int}[]
    for a in eachindex(T), b in a+1:length(T)
        length(intersect(T[a], T[b])) == 2 && push!(B, (a, b))
    end
    # 결합 길이가 고르게 되도록 완화
    ℓ = sum(norm(X[a] - X[b]) for (a, b) in B) / length(B)
    for _ in 1:relax
        F = [zeros(2) for _ in X]
        for (a, b) in B
            d = X[b] - X[a]
            f = (norm(d) - ℓ) * d / norm(d)
            F[a] += f
            F[b] -= f
        end
        for a in eachindex(X), b in a+1:length(X)      # 결합하지 않은 원자끼리의 반발
            d = X[b] - X[a]
            r = norm(d)
            if r < 1.4ℓ && !((a, b) in B)
                f = (1.4ℓ - r) * d / r
                F[a] -= f
                F[b] += f
            end
        end
        X .+= 0.1 .* F
    end
    return X, B, ℓ
end

function poissondisc(L, dmin; rng)
    P = Vector{Float64}[]
    miss = 0
    while miss < 20000
        p = L .* rand(rng, 2)
        if all(q -> norm(p - q) > dmin, P)
            push!(P, p)
            miss = 0
        else
            miss += 1
        end
    end
    return P
end

L = 13.0
crystal = [[i + j / 2, j * √3 / 2] for i in -8:14, j in 0:15 if 0 ≤ i + j / 2 ≤ L && 0 ≤ j * √3 / 2 ≤ L]
amorphous = poissondisc(L, 0.86; rng=MersenneTwister(3934))

function draw(P, title)
    X, B, ℓ = network(P)
    c = [L / 2, L / 2]
    X = [(x - c) / ℓ for x in X]                       # 결합 길이를 1로 맞춤
    w = 6.2
    p = plot(aspect_ratio=1, xlims=(-w, w), ylims=(-w, w), axis=false, ticks=false, legend=false,
        title=title, titlefontsize=14, framestyle=:none)
    for (a, b) in B
        plot!(p, [X[a][1], X[b][1]], [X[a][2], X[b][2]], lc=:gray40, lw=1.5)
    end
    scatter!(p, first.(X), last.(X), ms=5, mc=:royalblue, msc=:black, msw=0.5)
    return p
end

plot(draw(crystal, "(a)"), draw(amorphous, "(b)"), layout=(1, 2), size=(900, 460), dpi=300)
savefig(joinpath(@__DIR__, "3934_1.png"))
