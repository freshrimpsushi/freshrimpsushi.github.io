using Plots, LaTeXStrings

# 질량중심을 원점으로 둔 두 입자계 (m2 = 2 m1)
m1, m2 = 1.0, 2.0
r1 = [2.5, 0.8]
r2 = -(m1 / m2) .* r1            # m1 r1 + m2 r2 = 0
u = r1 ./ hypot(r1...)           # r 방향 단위벡터
n = [-u[2], u[1]]                # 수직 방향 단위벡터

# 화살표: 선분 + 채워진 삼각형 머리
function vec!(p, a, b; c=:black, lw=2.5, hl=0.26, hw=0.085)
    t = (b .- a) ./ hypot((b .- a)...)
    s = [-t[2], t[1]]
    base = b .- hl .* t
    plot!(p, [a[1], base[1] + 0.02t[1]], [a[2], base[2] + 0.02t[2]]; c=c, lw=lw, label="")
    q1, q2 = base .+ hw .* s, base .- hw .* s
    plot!(p, Shape([b[1], q1[1], q2[1]], [b[2], q1[2], q2[2]]); fc=c, lc=c, lw=0.5, label="")
end

p = plot(aspect_ratio=:equal, axis=false, grid=false, ticks=false, legend=false,
         xlims=(-2.42, 3.58), ylims=(-0.72, 1.28), size=(600, 200), dpi=300, margin=0Plots.mm)

# r1, r2 (질량중심에서 출발), 입자 가장자리에서 끝난다
vec!(p, [0.0, 0.0], r1 .- 0.11 .* u; c=:royalblue)
vec!(p, [0.0, 0.0], r2 .+ 0.17 .* u; c=:firebrick)

# r = r1 - r2 (입자 2에서 입자 1로), 겹치지 않도록 수직 방향으로 평행이동
d = 0.42 .* n
plot!(p, [r2[1], r2[1] + d[1]], [r2[2], r2[2] + d[2]]; c=:gray, ls=:dot, lw=1)
plot!(p, [r1[1], r1[1] + d[1]], [r1[2], r1[2] + d[2]]; c=:gray, ls=:dot, lw=1)
vec!(p, r2 .+ d, r1 .+ d; c=:black)

scatter!(p, [r1[1]], [r1[2]]; ms=9, c=:royalblue, msw=0)
scatter!(p, [r2[1]], [r2[2]]; ms=14, c=:firebrick, msw=0)
scatter!(p, [0.0], [0.0]; ms=5, c=:black, msw=0)

annotate!(p, r1[1] + 0.28, r1[2] + 0.12, text(L"m_{1}", 14))
annotate!(p, r2[1] - 0.38, r2[2] - 0.12, text(L"m_{2}", 14))
annotate!(p, 0.1, -0.17, text("center of mass", 10, :left))
annotate!(p, (0.5 .* r1 .- 0.28 .* n)..., text(L"\mathbf{r}_{1}", 14, :royalblue))
annotate!(p, (0.5 .* r2 .- 0.28 .* n)..., text(L"\mathbf{r}_{2}", 14, :firebrick))
annotate!(p, (0.5 .* (r1 .+ r2) .+ d .+ 0.36 .* n)..., text(L"\mathbf{r} = \mathbf{r}_{1} - \mathbf{r}_{2}", 14))

savefig(p, joinpath(@__DIR__, "3946_1.png"))
