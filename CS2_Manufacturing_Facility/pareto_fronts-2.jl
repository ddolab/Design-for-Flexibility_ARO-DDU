# Pareto fronts
# Value of flexibility in demand and supply is considered
# ϵ-CONSTRAINT METHOD

θnom = [1; 50; 50; 20]

using JuMP, Gurobi, LinearAlgebra, SparseArrays

function pareto_epsilon_step1(ϵ_d, ϵ_s)
    reform_dff = Model(Gurobi.Optimizer)
    # set_optimizer_attribute(reform_dff, "DualReductions", 0)
    # set_optimizer_attribute(reform_dff, "TimeLimit", 2000)
    set_optimizer_attribute(reform_dff, "MIPGap", 0.01)

    @variables(reform_dff, begin
        d[1:nd]
        y[1:ny]
        z_bin[1:nz_bin]
        η
        # δ[1:M] >= 0
        Zbar_cont[1:nz_cont, 1:nθ]
    end)
    set_binary.(z_bin)
    set_upper_bound(
        η,
        20 * (
            sum(c_FIX[i, k] for i in I for k in K[i]) +
            sum(c_PRD[i, k] * C_max[i] for i in I for k in K[i]) +
            sum(c_PRC[j] * O_sup[j] for j = 1:5) +
            c_PRC[6] * yb_cons[12]
        ),
    )
    set_lower_bound(η, -20 * (P_sale[3] * yb_cons[2] + P_sale[5] * yb_cons[7]))
    # other dual variables
    ζ = Dict(n => @variable(reform_dff, [1:M], lower_bound = 0.0) for n = 1:N)

    # constraints
    @constraints(
        reform_dff,
        begin
            # dot(δ, v + U * y) <= η - dot(r_bin, z_bin)
            # W'δ .>= Zbar_cont'r_cont + r_θ
            dot(r_bin, z_bin) + dot(r_cont, Zbar_cont*θnom) <= η

            [n in 1:N], dot(ζ[n], v + U * y) <= -dot(b_bin[n], z_bin)
            [n in 1:N], W'ζ[n] .>= A[n] * d + Zbar_cont'b_cont[n] - c[n]

            # constraints on design variable
            D_cons * d .<= db_cons

            # constraints on flexibility parameters
            Y_cons * y .<= yb_cons

            y[1] == 50
            y[2] == 50

            y[4] == 50
            y[4] - y[3] >= ϵ_d

            y[6] == 20
            y[6] - y[5] >= ϵ_s

        end
    )
    @objective(reform_dff, Min, dot(p, d) + η)
    optimize!(reform_dff)

    return dot(p, value.(d)) + value.(η), value.(y), value.(d), value.(z_bin)
end

function pareto_epsilon_step2(profit, ϵ_s)
    reform_dff = Model(Gurobi.Optimizer)
    # set_optimizer_attribute(reform_dff, "DualReductions", 0)
    # set_optimizer_attribute(reform_dff, "TimeLimit", 2000)
    set_optimizer_attribute(reform_dff, "MIPGap", 0.01)

    @variables(reform_dff, begin
        d[1:nd]
        y[1:ny]
        z_bin[1:nz_bin]
        η
        # δ[1:M] >= 0
        Zbar_cont[1:nz_cont, 1:nθ]
    end)
    set_binary.(z_bin)
    set_upper_bound(
        η,
        20 * (
            sum(c_FIX[i, k] for i in I for k in K[i]) +
            sum(c_PRD[i, k] * C_max[i] for i in I for k in K[i]) +
            sum(c_PRC[j] * O_sup[j] for j = 1:5) +
            c_PRC[6] * yb_cons[12]
        ),
    )
    set_lower_bound(η, -20 * (P_sale[3] * yb_cons[2] + P_sale[5] * yb_cons[7]))
    # other dual variables
    ζ = Dict(n => @variable(reform_dff, [1:M], lower_bound = 0.0) for n = 1:N)

    # constraints
    @constraints(
        reform_dff,
        begin
            # dot(δ, v + U * y) <= η - dot(r_bin, z_bin)
            # W'δ .>= Zbar_cont'r_cont + r_θ
            dot(r_bin, z_bin) + dot(r_cont, Zbar_cont*θnom) <= η

            [n in 1:N], dot(ζ[n], v + U * y) <= -dot(b_bin[n], z_bin)
            [n in 1:N], W'ζ[n] .>= A[n] * d + Zbar_cont'b_cont[n] - c[n]

            # constraints on design variable
            D_cons * d .<= db_cons

            # constraints on flexibility parameters
            Y_cons * y .<= yb_cons

            y[1] == 50
            y[2] == 50

            y[4] == 50

            y[6] == 20
            y[6] - y[5] >= ϵ_s

            # fixing upper limit on profit (profit here is negative of true value)
            dot(p, d) + η <= round.(profit, digits = 3, RoundUp)
        end
    )
    @objective(reform_dff, Max, y[4] - y[3])
    optimize!(reform_dff)

    return dot(p, value.(d)) + value.(η), value.(y), value.(d), value.(z_bin)
end

function pareto_epsilon_step3(profit, ϵ_d)
    reform_dff = Model(Gurobi.Optimizer)
    set_optimizer_attribute(reform_dff, "DualReductions", 0)
    # set_optimizer_attribute(reform_dff, "TimeLimit", 2000)
    set_optimizer_attribute(reform_dff, "MIPGap", 0.01)

    @variables(reform_dff, begin
        d[1:nd]
        y[1:ny]
        z_bin[1:nz_bin]
        η
        # δ[1:M] >= 0
        Zbar_cont[1:nz_cont, 1:nθ]
    end)
    set_binary.(z_bin)
    set_upper_bound(
        η,
        20 * (
            sum(c_FIX[i, k] for i in I for k in K[i]) +
            sum(c_PRD[i, k] * C_max[i] for i in I for k in K[i]) +
            sum(c_PRC[j] * O_sup[j] for j = 1:5) +
            c_PRC[6] * yb_cons[12]
        ),
    )
    set_lower_bound(η, -20 * (P_sale[3] * yb_cons[2] + P_sale[5] * yb_cons[7]))
    # other dual variables
    ζ = Dict(n => @variable(reform_dff, [1:M], lower_bound = 0.0) for n = 1:N)

    # constraints
    @constraints(
        reform_dff,
        begin
            # dot(δ, v + U * y) <= η - dot(r_bin, z_bin)
            # W'δ .>= Zbar_cont'r_cont + r_θ
            dot(r_bin, z_bin) + dot(r_cont, Zbar_cont*θnom) <= η

            [n in 1:N], dot(ζ[n], v + U * y) <= -dot(b_bin[n], z_bin)
            [n in 1:N], W'ζ[n] .>= A[n] * d + Zbar_cont'b_cont[n] - c[n]

            # constraints on design variable
            D_cons * d .<= db_cons

            # constraints on flexibility parameters
            Y_cons * y .<= yb_cons

            y[1] == 50
            y[2] == 50

            y[4] == 50
            y[4] - y[3] >= ϵ_d

            y[6] == 20

            # fixing upper limit on profit (profit here is negative of true value)
            dot(p, d) + η <= round.(profit, digits = 3, RoundUp)
        end
    )
    @objective(reform_dff, Max, y[6] - y[5])
    optimize!(reform_dff)

    return dot(p, value.(d)) + value.(η), value.(y), value.(d), value.(z_bin)
end

# ϵ_d and ϵ_s ranges
ϵd = 1:1:49
ϵs = 1:0.5:19

# step1_profits = spzeros(size(ϵd)[1], size(ϵs)[1])
# step1_params = Dict((i, j) => spzeros(6) for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1])
# step1_design = Dict((i, j) => spzeros(9) for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1])
# step1_capacities = Dict((i, j) => spzeros(4) for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1])

# step2_profits = spzeros(size(ϵd)[1], size(ϵs)[1])
# step2_params = Dict((i, j) => spzeros(6) for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1])
# step2_design = Dict((i, j) => spzeros(9) for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1])
# step2_capacities = Dict((i, j) => spzeros(4) for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1])

step3_profits = spzeros(size(ϵd)[1], size(ϵs)[1])
step3_params = Dict((i, j) => [] for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1])
step3_design = Dict((i, j) => [] for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1])
step3_capacities = Dict((i, j) => spzeros(4) for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1])

# for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1]
#     step1_profits[i, j], step1_params[i, j], step1_capacities[i, j], step1_design[i, j] = pareto_epsilon_step1(ϵd[i], ϵs[j])

#     step2_profits[i, j], step2_params[i, j], step2_capacities[i, j], step2_design[i, j] = pareto_epsilon_step2(step1_profits[i, j], ϵs[j])   

#     step3_profits[i, j], step3_params[i, j], step3_capacities[i, j], step3_design[i, j] = pareto_epsilon_step3(step2_profits[i, j], round(step2_params[i, j][4] - step2_params[i, j][3], digits = 3, RoundDown))
# end

# # for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1]
# #     step1_profits[i, j], step1_params[i, j], step1_capacities[i, j], step1_design[i, j] = pareto_epsilon_step1(ϵd[i], ϵs[j])

# #     step3_profits[i, j], step3_params[i, j], step3_capacities[i, j], step3_design[i, j] = pareto_epsilon_step3(step1_profits[i, j], ϵd[i])

# #     step2_profits[i, j], step2_params[i, j], step2_capacities[i, j], step2_design[i, j] = pareto_epsilon_step2(step3_profits[i, j], round(step3_params[i, j][6] - step3_params[i, j][5], digits = 3, RoundDown))   
# # end


using XLSX
f = XLSX.readxlsx("./Results/pareto_front_epsilon.xlsx")

sheet = f["Worst-case profit"]
step3_profits = sheet["A1:AK49"]

sheet = f["Flexibility parameters"]
for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1]
    step3_params[i, j] = vec(sheet["C$((i-1)*size(ϵs)[1]+j+1):H$((i-1)*size(ϵs)[1]+j+1)"])
end

sheet = f["Design choices"]
for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1]
    step3_design[i, j] = Int.(round.(vec(sheet["C$((i-1)*size(ϵs)[1]+j+1):K$((i-1)*size(ϵs)[1]+j+1)"])))
end

################
# PARETO FRONT
using Plots; pyplot();
using LaTeXStrings

design_1 = [1, 0, 0, 0, 0, 0, 0, 0, 1]
design_4 = [1, 1, 0, 0, 0, 0, 0, 0, 1]
design_3 = [1, 0, 0, 1, 0, 0, 0, 0, 1] # not present
design_2 = [1, 0, 0, 0, 0, 1, 0, 0, 1]

#############################################
# 3D PLOT
p1 = plot3d(
    camera = (-60, 20),
    framestyle = :box,
    legend = :outerright,
    foreground_color_legend = nothing,
    background_color_legend = nothing,
    xlabel = L"O^{min}_6",
    ylabel = L"D^{min}_5",
    zlabel = "Profit [\$]",
    zguidefontrotation = 90,
    xguidefontrotation = 27,
    yguidefontrotation = -16,
    zlims = [0, 220],
    xlims = [0, 20], 
    ylims = [0, 50],
    # left_margin = -5Plots.mm,
    legendfontsize = 12,
    labelfontsize = 11,
    # title = L"Profit → O_6^{min} → D_3^{min}",
)
for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1]
    if round.(Vector(step3_design[i, j])) == design_1
        scatter!(p1, 
            [step3_params[i, j][5]], [step3_params[i, j][3]], [-step3_profits[i, j]],
            markercolor = nothing,
            markerstrokecolor = :springgreen3,
            markerstrokewidth = 1.5,
            markershape = :rect,
            markersize = 4,
            label = "",
        )
    elseif round.(Vector(step3_design[i, j])) == design_2
        scatter!(p1, 
            [step3_params[i, j][5]], [step3_params[i, j][3]], [-step3_profits[i, j]],
            markercolor = nothing,
            markerstrokecolor = :crimson,
            markerstrokewidth = 1.5,
            markershape = :circle,
            markersize = 4,
            label = "",
        )
    elseif round.(Vector(step3_design[i, j])) == design_3
        scatter!(p1, 
            [step3_params[i, j][5]], [step3_params[i, j][3]], [-step3_profits[i, j]],
            markercolor = :black,
            markerstrokecolor = :black,
            markerstrokewidth = 2,
            markershape = :diamond,
            markersize = 10,
            label = "",
        )
        println("D3")
    elseif round.(Vector(step3_design[i, j])) == design_4
        scatter!(p1, 
            [step3_params[i, j][5]], [step3_params[i, j][3]], [-step3_profits[i, j]],
            markercolor = nothing,
            markerstrokecolor = :dodgerblue,
            markershape = :utriangle,
            # markerstrokewidth = 2,
            markersize = 4,
            label = "",
        )
    else
        scatter!(p1, 
            [step3_params[i, j][5]], [step3_params[i, j][3]], [-step3_profits[i, j]],
            markercolor = :black,
            markerstrokecolor = :black,
            markershape = :cross,
            markersize = 2,
            label = "",
        )
        println("other:", step3_design[i, j])
    end
end
scatter!(p1, [1e3], [1e3], [1e3],
    markercolor = nothing,
    markerstrokecolor = :springgreen3,
    markershape = :rect,
    markersize = 5,
    markerstrokewidth = 2,
    label = "Design 1",
)
scatter!(p1, [1e3], [1e3], [1e3],
    markercolor = nothing,
    markerstrokecolor = :crimson,
    markershape = :circle,
    markerstrokewidth = 2,
    markersize = 5,
    label = "Design 2",
)
# scatter!(p1, [1e3], [1e3], [1e3],
#     markercolor = :black,
#     markerstrokecolor = :black,
#     markershape = :diamond,
#     markersize = 10,
#     label = "Design 3",
# )
scatter!(p1, [1e3], [1e3], [1e3],
    markercolor = nothing,
    markerstrokecolor = :dodgerblue,
    markershape = :utriangle,
    # markerstrokewidth = 2,
    markersize = 5,
    label = "Design 3",
)
display(p1)
# savefig("./Results/CS2_pareto_epsilon.pdf")
######################################################

######################################################
# # CONTOUR PLOT
# D3min = zeros(size(ϵd)[1], size(ϵs)[1])
# O6min = zeros(size(ϵd)[1], size(ϵs)[1])

# for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1]
#     D3min[i, j] = step3_params[i, j][3]
#     O6min[i, j] = step3_params[i, j][5]
# end

# contour(-step3_profits, O6min, D3min,
#     xlabel = "Profit [\$]",
#     # ylabel = L"D^{min}_5",
#     # colorbar_title = L"O^{min}_6",
#     ylabel = L"O^{min}_6",
#     colorbar_title = L"D^{min}_5",
#     # colormap = :hawaii50,
#     labelfontsize = 11,
#     linewidth = 2,
#     # title = L"Profit → O_6^{min} → D_5^{min}",
# )
# # savefig("./Results/CS2_contour_d_epsilon-2.pdf")

# #############################################################
# p1 = plot(
#     framestyle = :box,
#     # legend = :outerright,
#     foreground_color_legend = nothing,
#     background_color_legend = nothing,
#     xlabel = L"O^{min}_6",
#     ylabel = L"D^{min}_5",
#     # xguidefontrotation = 27,
#     # yguidefontrotation = -16,
#     xlims = [0, 20], 
#     ylims = [0, 50],
#     # left_margin = -5Plots.mm,
#     legendfontsize = 12,
#     labelfontsize = 11,
#     # title = L"Profit → O_6^{min} → D_3^{min}",
# )
# for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1]
#     if round.(Vector(step2_design[i, j])) == design_1
#         scatter!(p1, 
#             [step2_params[i, j][5]], [step2_params[i, j][3]],
#             markercolor = :springgreen3,
#             markerstrokecolor = :springgreen3,
#             markershape = :rect,
#             markersize = 4,
#             label = "",
#         )
#     elseif round.(Vector(step2_design[i, j])) == design_2
#         scatter!(p1, 
#             [step2_params[i, j][5]], [step2_params[i, j][3]],
#             markercolor = :dodgerblue,
#             markerstrokecolor = :dodgerblue,
#             markershape = :circle,
#             markersize = 4,
#             label = "",
#         )
#     elseif round.(Vector(step2_design[i, j])) == design_3
#         scatter!(p1, 
#             [step2_params[i, j][5]], [step2_params[i, j][3]],
#             markercolor = :black,
#             markerstrokecolor = :black,
#             markershape = :diamond,
#             markersize = 10,
#             label = "",
#         )
#         println("D3")
#     elseif round.(Vector(step2_design[i, j])) == design_4
#         scatter!(p1, 
#             [step2_params[i, j][5]], [step2_params[i, j][3]],
#             markercolor = nothing,
#             markerstrokecolor = :crimson,
#             markershape = :utriangle,
#             markersize = 4,
#             label = "",
#         )
#     else
#         scatter!(p1, 
#             [step2_params[i, j][5]], [step2_params[i, j][3]],
#             markercolor = :black,
#             markerstrokecolor = :black,
#             markershape = :cross,
#             markersize = 2,
#             label = "",
#         )
#         println("other")
#     end
# end
# scatter!(p1, [1e3], [1e3], 
#     markercolor = :springgreen3,
#     markerstrokecolor = :springgreen3,
#     markershape = :rect,
#     markersize = 5,
#     label = "Design 1",
# )
# scatter!(p1, [1e3], [1e3], 
#     markercolor = :dodgerblue,
#     markerstrokecolor = :dodgerblue,
#     markershape = :circle,
#     markersize = 5,
#     label = "Design 2",
# )
# scatter!(p1, [1e3], [1e3],
#     markercolor = :black,
#     markerstrokecolor = :black,
#     markershape = :diamond,
#     markersize = 10,
#     label = "Design 3",
# )
# scatter!(p1, [1e3], [1e3],
#     markercolor = nothing,
#     markerstrokecolor = :crimson,
#     markershape = :utriangle,
#     markersize = 5,
#     label = "Design 4",
# )
# display(p1)
