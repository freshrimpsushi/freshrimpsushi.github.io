using Plots
using LaTeXStrings

ϵ, σ = 140, 0.33
V(r) = 4ϵ * ((σ / r)^12 - (σ / r)^6)
rep(r) = 4ϵ * (σ / r)^12
att(r) = -4ϵ * (σ / r)^6

r = 0.3:0.001:1.0
rₘ = 2^(1 / 6) * σ

begin
    plot(r, rep.(r), lw=2, ls=:dash, lc=:tomato, label=L"4\epsilon (\sigma / r)^{12}", dpi=300)
    plot!(r, att.(r), lw=2, ls=:dash, lc=:seagreen, label=L"-4\epsilon (\sigma / r)^{6}")
    plot!(r, V.(r), lw=3, lc=:royalblue, label=L"V(r)")
    hline!([0], lc=:black, lw=1, label="")
    hline!([-ϵ], lc=:gray, lw=1, ls=:dot, label="")
    vline!([rₘ], lc=:gray, lw=1, ls=:dot, label="")
    scatter!([σ, rₘ], [0, -ϵ], mc=:royalblue, msc=:royalblue, ms=5, label="")
    annotate!(σ + 0.005, 10, text(L"\sigma", 14, :left))
    annotate!(rₘ, -ϵ + 10, text(L"-\epsilon", 14))
    plot!(xlims=(0.3, 1.0), ylims=(-160, 160), xticks=([σ, 1.5σ, 2σ, 2.5σ, 3σ], [L"\sigma", L"1.5\sigma", L"2\sigma", L"2.5\sigma", L"3\sigma"]),
        yticks=([-ϵ, -0.5ϵ, 0, 0.5ϵ, ϵ], [L"-\epsilon", L"-0.5\epsilon", L"0", L"0.5\epsilon", L"\epsilon"]),
        xlabel=L"r", ylabel=L"V(r)", legend=:topright, legendfontsize=11, guidefontsize=14, tickfontsize=10,
        size=(700, 400), framestyle=:box, grid=false)
end
savefig(joinpath(@__DIR__, "3935_1.png"))
