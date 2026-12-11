using Plots
using LaTeXStrings

# 물의 상도표. 상 경계 곡선은 IAPWS의 상관식을 사용
Tt, pt = 273.16, 611.657          # 삼중점 [K], [Pa]
Tc, pc = 647.096, 22.064e6        # 임계점 [K], [Pa]

# 기화 곡선 (Wagner-Pruß, IAPWS-95)
function p_vap(T)
    τ = 1 - T / Tc
    a = (-7.85951783, 1.84408259, -11.7866497, 22.6807411, -15.9618719, 1.80122502)
    return pc * exp(Tc / T * (a[1] * τ + a[2] * τ^1.5 + a[3] * τ^3 + a[4] * τ^3.5 + a[5] * τ^4 + a[6] * τ^7.5))
end

# 승화 곡선 (Wagner et al., 1994)
p_sub(T) = pt * exp(-13.928169 * (1 - (T / Tt)^(-1.5)) + 34.7078238 * (1 - (T / Tt)^(-1.25)))

# 얼음 Ih의 융해 곡선 (Wagner et al., 1994), 251.165 K ≤ T ≤ 273.16 K
p_melt(T) = pt * (1 - 0.626e6 * (1 - (T / Tt)^(-3)) + 0.197135e6 * (1 - (T / Tt)^(21.2)))

println("p_vap(373.124 K) = ", p_vap(373.124), " Pa")      # 1기압에서의 끓는점
println("p_melt(273.1525 K) = ", p_melt(273.1525), " Pa")  # 1기압에서의 녹는점

Ts = 200:0.1:Tt
Tm = range(251.165, Tt, length=5000)
Tv = Tt:0.1:Tc
atm = 101325

ymin, ymax = 1e1, p_melt(251.165)      # 위쪽 끝은 얼음 Ih 융해 곡선의 끝(약 210 MPa)
Tmax = 750
cl(p) = clamp(p, ymin, ymax)

# 각 상의 영역 (경계 곡선을 따라 다각형을 구성)
solid = Shape([Ts; reverse(Tm); 200], [cl.(p_sub.(Ts)); cl.(p_melt.(reverse(Tm))); ymax])
liquid = Shape([reverse(Tm); Tc; reverse(Tv)], [cl.(p_melt.(reverse(Tm))); ymax; p_vap.(reverse(Tv))])
gas = Shape([Ts; Tv; Tmax; Tmax; 200], [cl.(p_sub.(Ts)); p_vap.(Tv); pc; ymin; ymin])
scf = Shape([Tc, Tmax, Tmax, Tc], [pc, pc, ymax, ymax])

begin
    plot(solid, fc=:lightskyblue, lw=0, label="", dpi=300)
    plot!(liquid, fc=:palegreen, lw=0, label="")
    plot!(gas, fc=:moccasin, lw=0, label="")
    plot!(scf, fc=:plum1, lw=0, label="")
    plot!(Ts, p_sub.(Ts), lw=2.5, lc=:black, label="")
    plot!(Tm, p_melt.(Tm), lw=2.5, lc=:black, label="")
    plot!(Tv, p_vap.(Tv), lw=2.5, lc=:black, label="")
    plot!([Tc, Tc], [pc, ymax], lw=1, ls=:dash, lc=:gray30, label="")
    plot!([Tc, Tmax], [pc, pc], lw=1, ls=:dash, lc=:gray30, label="")
    hline!([atm], lw=1, ls=:dot, lc=:gray30, label="")
    scatter!([Tt, Tc], [pt, pc], ms=6, mc=:tomato, msc=:black, label="")
    scatter!([273.1525, 373.124], [atm, atm], ms=4, mc=:white, msc=:black, label="")
    annotate!(232, 2e5, text("solid", 14))
    annotate!(420, 2e7, text("liquid", 14))
    annotate!(520, 3e3, text("gas", 14))
    annotate!(699, 7e7, text("supercritical\nfluid", 10))
    annotate!(Tt + 8, pt / 2.2, text("triple point", 10, :left))
    annotate!(Tc - 8, pc * 2.2, text("critical point", 10, :right))
    annotate!(742, atm * 1.7, text("1 atm", 9, :right))
    annotate!(273.15 + 6, atm * 2.2, text("0 °C", 9, :left))
    annotate!(373.124 + 6, atm / 2.2, text("100 °C", 9, :left))
    plot!(xlims=(200, Tmax), ylims=(ymin, ymax), yscale=:log10, yticks=10.0 .^ (1:8),
        xlabel=L"T\ [\mathrm{K}]", ylabel=L"p\ [\mathrm{Pa}]", guidefontsize=14, tickfontsize=10,
        size=(700, 450), framestyle=:box, grid=false, legend=false, left_margin=3Plots.mm, bottom_margin=3Plots.mm)
end
savefig(joinpath(@__DIR__, "3932_1.png"))
