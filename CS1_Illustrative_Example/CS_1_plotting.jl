using Plots, ImplicitEquations, LaTeXStrings

if with_control_variable == 0
    m1 = value.(x)[1]
    m2 = value.(x)[2]

    ξ1min = value.(y)[1]
    ξ1max = value.(y)[2]
    ξ2min = value.(y)[3]
    ξ2max = value.(y)[4]

    f1(x, y) = 5(y-10)-m1*x
    f2(x, y) = 10(10-y)-m1*x
    f3(x, y) = -m2+3x+y

    g1(x, y) = -x + ξ1min
    g2(x, y) = x - ξ1max
    g3(x, y) = -y + ξ2min
    g4(x, y) = y - ξ2max

    r1 = (f1 ≦ 0) & (f2 ≦ 0) & (f3 ≦ 0)
    r2 = (g1 ≦ 0) & (g2 ≦ 0) & (g3 ≦ 0) & (g4 ≦ 0)

    plot(r1, 
        xlims = (0, 47), 
        ylims = (0, 47),
        fillcolor = :blue,
        fillalpha = 0.2,  

        label = "Feasible region",  
        legend = :outerbottom,

        framestyle = :box,

        guidefont = font(14, "bold"),
        legendfont = font(12, "bold"),
        tickfont = font(11),
        left_margin = 2Plots.mm,
        bottom_margin = -8Plots.mm,
        # title = "With recourse in the control variable",
        # title = L"\alpha = [0, 1] \quad \beta = 1 \quad x_1^{min} = 1",
        titlefont = font(15),
        
    )

    plot!(r2,
        xlims = (0, 47), 
        ylims = (0, 47),
        fillcolor = :red,
        fillalpha = 0.7,
        legend = :outerbottom,

        label = "Uncertainty set",
    )
    xlabel!(L"\theta_1")
    ylabel!(L"\theta_2")

elseif with_control_variable == 1 && with_recourse == 0
    m1 = value.(x)[1]
    m2 = value.(x)[2]

    ξ1min = value.(y)[1]
    ξ1max = value.(y)[2]
    ξ2min = value.(y)[3]
    ξ2max = value.(y)[4]

    m3 = value.(x)[3]

    f1(x, y) = 5(y-10)-m1*x
    f2(x, y) = 10(10-y)-m1*x
    f3(x, y) = -m2+3x+y

    g1(x, y) = -x + ξ1min
    g2(x, y) = x - ξ1max
    g3(x, y) = -y + ξ2min
    g4(x, y) = y - ξ2max

    h1(x, y) = y-m1-5-4*(x-2*m3)
    h2(x, y) = y-m1-5+2*(x-2*m3)

    r1 = (f1 ≦ 0) & (f2 ≦ 0) & (f3 ≦ 0)
    r2 = (g1 ≦ 0) & (g2 ≦ 0) & (g3 ≦ 0) & (g4 ≦ 0)
    r3 = (h1 ≦ 0) & (h2 ≦ 0)

    plot(r1, 
        xlims = (0, 47), 
        ylims = (0, 47),
        fillcolor = :blue,
        fillalpha = 0.2,  

        label = "Feasible region: design",  
        legend = :outerbottom,

        framestyle = :box,

        guidefont = font(14, "bold"),
        legendfont = font(12, "bold"),
        tickfont = font(11),
        left_margin = 2Plots.mm,
        bottom_margin = -8Plots.mm,
        # title = "With recourse in the control variable",
        # title = L"\alpha = [0, 1] \quad \beta = 1 \quad x_1^{min} = 1",
        titlefont = font(15),
        
    )

    plot!(r3,
        xlims = (0, 47), 
        ylims = (0, 47),
        fillcolor = :green,
        fillalpha = 0.3,

        label = "Feasible region: control",
        legend = :topright,
    )

    plot!(r2,
        xlims = (0, 47), 
        ylims = (0, 47),
        fillcolor = :red,
        fillalpha = 0.7,
        legend = :outerbottom,

        label = "Uncertainty set",
    )

    xlabel!(L"\theta_1")
    ylabel!(L"\theta_2")

elseif with_control_variable == 1 && with_recourse == 1
    m1 = value.(x)[1]
    m2 = value.(x)[2]

    ξ1min = value.(y)[1]
    ξ1max = value.(y)[2]
    ξ2min = value.(y)[3]
    ξ2max = value.(y)[4]

    m3 = value.(x)[3] + ξ1min*value.(x)[4] + ξ2min*value.(x)[5]

    f1(x, y) = 5(y-10)-m1*x
    f2(x, y) = 10(10-y)-m1*x
    f3(x, y) = -m2+3x+y

    g1(x, y) = -x + ξ1min
    g2(x, y) = x - ξ1max
    g3(x, y) = -y + ξ2min
    g4(x, y) = y - ξ2max

    h1(x, y) = y-m1-5-4*(x-2*m3)
    h2(x, y) = y-m1-5+2*(x-2*m3)

    r1 = (f1 ≦ 0) & (f2 ≦ 0) & (f3 ≦ 0)
    r2 = (g1 ≦ 0) & (g2 ≦ 0) & (g3 ≦ 0) & (g4 ≦ 0)
    r3 = (h1 ≦ 0) & (h2 ≦ 0)

    plot(r1, 
        xlims = (0, 47), 
        ylims = (0, 47),
        fillcolor = :blue,
        fillalpha = 0.2,  

        label = "Feasible region: design",  
        legend = :outerbottom,

        framestyle = :box,

        guidefont = font(14, "bold"),
        legendfont = font(12, "bold"),
        tickfont = font(11),
        left_margin = 2Plots.mm,
        bottom_margin = -8Plots.mm,
        # title = "With recourse in the control variable",
        # title = L"\alpha = [0, 1] \quad \beta = 1 \quad x_1^{min} = 1",
        titlefont = font(15),
        
    )

    plot!(r3,
        xlims = (0, 47), 
        ylims = (0, 47),
        fillcolor = :green,
        fillalpha = 0.3,

        label = "Feasible region: control",
        legend = :topright,
    )

    plot!(r2,
        xlims = (0, 47), 
        ylims = (0, 47),
        fillcolor = :red,
        fillalpha = 0.7,
        legend = :outerbottom,

        label = "Uncertainty set",
    )

    xlabel!(L"\theta_1")
    ylabel!(L"\theta_2")
end
