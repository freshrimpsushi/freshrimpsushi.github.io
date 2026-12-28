using Plots

save_dir = "./content/j_/0_recent/3952_구별불가능입자/"

t1, t2 = 1.0, 3.0
xr1, xr2 = 3.0, 3.6   # red particle
xb1, xb2 = 1.2, 1.5   # blue particle
ms = 18

function base_panel(title)
    p = plot(xlim=(0, 4), ylim=(0, 4.6), xticks=([t1, t2], ["\$t_1\$", "\$t_2\$"]), yticks=false,
             xlabel="\$t\$", ylabel="\$x\$", legend=false, framestyle=:origin, title=title,
             grid=false, titlefontsize=12, tickfontsize=12, guidefontsize=12)
    return p
end

# classical: trajectories known
p1 = base_panel("Classical mechanics")
plot!(p1, [t1, t2], [xr1, xr2], ls=:dot, lw=2, lc=:red)
plot!(p1, [t1, t2], [xb1, xb2], ls=:dot, lw=2, lc=:blue)
scatter!(p1, [t1, t2], [xr1, xr2], ms=ms, mc=:red, msw=0)
scatter!(p1, [t1, t2], [xb1, xb2], ms=ms, mc=:blue, msw=0)

# quantum: no trajectories, identity lost
p2 = base_panel("Quantum mechanics")
scatter!(p2, [t1], [xr1], ms=ms, mc=:red, msw=0)
scatter!(p2, [t1], [xb1], ms=ms, mc=:blue, msw=0)
scatter!(p2, [t2, t2], [xr2, xb2], ms=ms, mc=:gray, msw=0)
annotate!(p2, (t1 + t2) / 2, (xr1 + xb1) / 2, text("?", 28, :center, :black))

plot(p1, p2, layout=(1, 2), size=(900, 400), dpi=300, margin=5Plots.mm)
savefig(save_dir * "3952_1.png")
