# # converting solution to plot-able form

# design choices
y_k = value.(x)[vars_des+1:vars_des+vars_des_bin]
tank_capacities = Dict(k => zeros(size(materials[k])[1]) for k in combs)
compressor_capacities = Dict(k => zeros(size(processes[k])[1]) for k in combs)
for k in combs
    tank_capacities[k] = value.(x)[sum(size(materials[kk])[1] for kk = 1:(k-1); init = 0)+1:sum(size(materials[kk])[1] for kk = 1:k; init = 0)]
    compressor_capacities[k] = value.(x)[sum(size(materials[k])[1] for k in combs) + sum(size(processes[kk])[1] for kk = 1:(k-1); init = 0)+1:sum(size(materials[k])[1] for k in combs) + sum(size(processes[kk])[1] for kk = 1:k; init = 0)]
end

conf_sol = findall(==(1), y_k)[1]

IL = value.(x)[vars_des+vars_des_bin+1:vars_des+vars_des_bin+vars_op_IL]

# production rates
prod_nominal = Dict((k, i, j) => zeros(T) for k in combs for i in processes[k] for j in materials[k])
for k in combs, i in processes[k], j in materials[k]
    idx = vars_des+vars_des_bin+vars_op_IL+vars_op_IL_bin+(sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*T
    prod_nominal[k, i, j] = value.(x)[idx+1:idx+T]
end

# nominal
Flowrate = Dict((i, j, t) => 0.0 for i in processes[conf_sol], j in materials[conf_sol], t in 1:T) # no need to specify material as only one material is flowing through each compressor
Flowrate_recourse = Dict((i, j, t) => 0.0 for i in processes[conf_sol], j in materials[conf_sol], t in 1:T) # no need to specify material as only one material is flowing through each compressor

recourse_coeff = Dict((k, i, j, t, tt) => 0.0 for k in combs for i in processes[k] for j in materials[k] for t in 1:T for tt in 1:t)
for k in combs, i in processes[k], j in materials[k], t in 1:T, tt in 1:t-length_of_day*Int(floor((t-1)/length_of_day))
# for i in processes, j in materials, t in 1:T, tt in max(1, t-length_of_day*Int(floor((t-1)/length_of_day))-ζ_):t-length_of_day*Int(floor(t/length_of_day))
    idx = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:T; init = 0) + sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:(t-1); init = 0) + tt
    recourse_coeff[k, i, j, t, tt] = value.(x)[vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx]
end

for i in processes[conf_sol], j in materials[conf_sol], t in 1:T
    idx = sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(conf_sol-1); init = 0)*T +  (i-1)*size(materials[conf_sol])[1]*T+(j-1)*T+t
    Flowrate[i, j, t] = value.(x)[vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + idx]
    # Flowrate_recourse[i, j, t] = sum(value.(y)[tt]*recourse_coeff[conf_sol, i, j, t, tt] for tt in 1:t)
end

# electricity and inventory
Electricity = Dict(i => zeros(T) for i in processes[conf_sol])
for t in 1:T, i in processes[conf_sol]
    Electricity[i][t] = (δ[conf_sol, i] + sum(γ[conf_sol, i, j]*Flowrate[i, j, t] for j in materials[conf_sol]))
end

Inventory = Dict(j => zeros(T) for j in materials[conf_sol])
# Inventory_recourse = Dict(j => zeros(T) for j in materials[conf_sol])
for j in materials[conf_sol]
    Inventory[j][1] = Qini[conf_sol, j] + sum(prod_nominal[conf_sol, i, j][1] for i in Ihat[conf_sol, j]; init = 0) - sum(prod_nominal[conf_sol, i, j][1] for i in Ibar[conf_sol, j]; init = 0) - Demand[conf_sol, j, 1]
    # Inventory_recourse[j][1] = sum(Flowrate_recourse[i, j, 1] for i in Ihat[conf_sol, j]; init = 0) - sum(Flowrate_recourse[i, j, 1] for i in Ibar[conf_sol, j]; init = 0)
end
for t in 2:T, j in materials[conf_sol]
    Inventory[j][t] = Inventory[j][t-1] + sum(prod_nominal[conf_sol, i, j][t] for i in Ihat[conf_sol, j]; init = 0) - sum(prod_nominal[conf_sol, i, j][t] for i in Ibar[conf_sol, j]; init = 0) - Demand[conf_sol, j, t]
    # Inventory_recourse[j][t] = Inventory_recourse[j][t-1] + sum(Flowrate_recourse[i, j, t] for i in Ihat[conf_sol, j]; init = 0) - sum(Flowrate_recourse[i, j, t] for i in Ibar[conf_sol, j]; init = 0)
end

using Plots; gr()
using Plots.PlotMeasures, StatsPlots, LaTeXStrings

# # bar(Inventory[1][:],
# #     framestyle = :box,
# #     size = (600, 400),

# #     linecolor = :match,
# #     color = :lightsalmon2,

# #     ylabel = "Inventory level [t]",
# #     label = "Tank 1",
# #     ylims = (0, 20),

# #     left_margin = 2Plots.mm,
# #     )
# # xlims!(1, T, widen = true)
# # xticks!(0:6:T)
# # xlabel!("Time [h]")



p1 = bar(IL[1:length_of_day],
    framestyle = :box,
    # size = (700, 400),
    legend = :topleft,

    color = :aquamarine3,
    linecolor = :match,
    ylims = (0,60), 

    label = "",
    ylabel = "Electricity consumption [MWh]",
    yguidefont = font(13, "times bold"),
    left_margin = 8Plots.mm,
    bottom_margin = 5Plots.mm,
    right_margin = -2Plots.mm,
    # top_margin = 2Plots.mm,

    xtickfontsize = 10,
    title = "Winter",
    titlefont = font(13, "times bold"),
    xlabel = "Time [h]",
    xguidefont = font(10, "times"),
    tickfont = font(9, :times),
    tickfontvalign = :left,
)
# ylabel!("Electricity consumption [MWh]", labelweight = :bold)
plot!(p1, (Electricity[1]+Electricity[2])[1:length_of_day],
    color = :blue,
    linewidth = 2,
    label = "",
)
axis2 = twinx()
plot!(axis2, α_E[1:length_of_day],
    framestyle = :box,
    legend = :topright,

    color = :black,
    linewidth = 2.5, 
    label = "", 
    ylims = (0,200), 
    ylabel = "",
    yformatter=_->"",
)
plot!(axis2, α_IL[1:length_of_day],
    color = :red,
    line = (2.5, :dash), 
    label = "",
)
xlims!(0, length_of_day, widen = true)
xticks!([0:3:length_of_day;], ["0", "6", "12", "18", "24"])
# xticks!([0:6:T;], ["","Winter","","Spring","","Summer","","Fall"])
# xlabel!("")

p2 = bar(IL[1+length_of_day:2*length_of_day],
    framestyle = :box,
    # size = (700, 400),
    legend = :topleft,

    color = :aquamarine3,
    linecolor = :match,
    ylims = (0,60), 

    label = "",
    ylabel = "",
    left_margin = -2Plots.mm,
    # bottom_margin = 2Plots.mm,
    right_margin = -2Plots.mm,

    yformatter=_->"",
    xtickfontsize = 10,
    xlabel = "Time [h]",
    xguidefont = font(10, "times"),
    title = "Spring",
    titlefont = font(13, "times bold"),
    tickfont = font(9, :times),

)
plot!(p2, (Electricity[1]+Electricity[2])[1+length_of_day:2*length_of_day],
    color = :blue,
    linewidth = 2,
    label = "",
)
axis2 = twinx()
plot!(axis2, α_E[1+length_of_day:2*length_of_day],
    legend = :topright,

    color = :black,
    linewidth = 2.5, 
    label = "", 
    ylims = (0,200), 
    yformatter=_->"",
    ylabel = "",
)
plot!(axis2, α_IL[1+length_of_day:2*length_of_day],
    color = :red,
    line = (2.5, :dash), 
    label = "",
)
xlims!(0, length_of_day, widen = true)
xticks!([0:3:length_of_day;], ["0", "6", "12", "18", "24"])
# xticks!(0:6:length_of_day)
# xticks!([0:6:T;], ["","Winter","","Spring","","Summer","","Fall"])
# xlabel!("")


p3 = bar(IL[1+2*length_of_day:3*length_of_day],
    framestyle = :box,
    # size = (700, 400),
    legend = :topleft,

    color = :aquamarine3,
    linecolor = :match,
    ylims = (0,60), 

    label = "",
    ylabel = "",
    left_margin = -2Plots.mm,
    # bottom_margin = 2Plots.mm,
    right_margin = -2Plots.mm,

    yformatter=_->"",
    xtickfontsize = 10,
    xlabel = "Time [h]",
    xguidefont = font(10, "times"),
    title = "Summer",
    titlefont = font(13, "times bold"),
    tickfont = font(9, :times),
)
plot!(p3, (Electricity[1]+Electricity[2])[1+2*length_of_day:3*length_of_day],
    color = :blue,
    linewidth = 2,
    label = "",
)
axis2 = twinx()
plot!(axis2, α_E[1+2*length_of_day:3*length_of_day],
    legend = :topright,

    color = :black,
    linewidth = 2.5, 
    label = "", 
    ylims = (0,200), 
    yformatter=_->"",
    ylabel = "",
)
plot!(axis2, α_IL[1+2*length_of_day:3*length_of_day],
    color = :red,
    line = (2.5, :dash), 
    label = "",
)
xlims!(0, length_of_day, widen = true)
xticks!([0:3:length_of_day;], ["0", "6", "12", "18", "24"])
# xticks!(0:6:length_of_day)
# xticks!([0:6:T;], ["","Winter","","Spring","","Summer","","Fall"])
# xlabel!("Time [h]")

p4 = bar(IL[1+3*length_of_day:4*length_of_day],
    framestyle = :box,
    # size = (700, 400),
    legend = :topleft,

    color = :aquamarine3,
    linecolor = :match,
    ylims = (0,60), 

    label = "",
    ylabel = "",
    left_margin = -2Plots.mm,
    right_margin = 8Plots.mm,
    # bottom_margin = 2Plots.mm,

    yformatter=_->"",
    xtickfontsize = 10,
    xlabel = "Time [h]",
    xguidefont = font(10, "times"),
    title = "Fall",
    titlefont = font(13, "times bold"),
    tickfont = font(9, :times),
)
plot!(p4, (Electricity[1]+Electricity[2])[1+3*length_of_day:4*length_of_day],
    color = :blue,
    linewidth = 2,
    label = "",
)
axis2 = twinx()
plot!(axis2, α_E[1+3*length_of_day:4*length_of_day],
    legend = :topright,

    color = :black,
    linewidth = 2.5, 
    label = "", 
    ylims = (0,200), 
    ylabel = "Price [\$/MWh]",
    yguidefont = font(12, "times bold"),
)
plot!(axis2, α_IL[1+3*length_of_day:4*length_of_day],
    color = :red,
    line = (2.5, :dash), 
    label = "",
)
xlims!(0, length_of_day, widen = true)
xticks!([0:3:length_of_day;], ["0", "6", "12", "18", "24"])
# # xticks!(0:6:length_of_day)
# # xticks!([0:6:T;], ["","Winter","","Spring","","Summer","","Fall"])
# # xlabel!("Time [h]")


p5 = plot(1,
    color = :black,
    linewidth = 3,
    label = "Electricity price",
    legendfontsize = 11,
    framestyle = :none,
    foreground_color_legend = nothing,
    legend = :topright
)
plot!(p5, 1,
    color = :red,
    line = (3, :dash),
    label = "Interruptible load price",
    top_margin = 0Plots.mm,
    bottom_margin = 1Plots.mm,
    legendfont = font(12, "times bold"),
)
axis2 = twinx()
bar!(axis2, 1,
    color = :aquamarine3,
    linecolor = :match,
    label = "Interruptible load provided",
    foreground_color_legend = nothing,
    framestyle = :none,
)
plot!(axis2, 1,
    color = :blue,
    linewidth = 2,
    label = "Nominal power consumption",
    legend = :topleft,
    legendfont = font(12, "times bold"),
)

l = @layout [
    grid(1, 4)
    a{0.09h}
]

# plt = plot(p1, p2)
# plt = plot(p1, p2, p5, layout = l, size = (700, 420))
plt = plot(p1, p2, p3, p4, p5, layout = l, size = (1400, 420))
# plt = plot(p1, p2, p3, p4, layout = grid(4,1, heights = (0.96,0.04)))
# savefig("C:/Users/jagan024/Desktop/single-stage_RO_endogenous_uncertainty/Code/CS_5_data_and_results/Polyhedral uncertainty 2/base_case.png")
# savefig("C:/Users/jagan024/Desktop/single-stage_RO_endogenous_uncertainty/Code/CS_5_data_and_results/test_IL.pdf")
savefig("./plots/config-$(config)_T12_high-beta.pdf")


# using XLSX, DataFrames
# for_gamma = XLSX.readxlsx("./results_T12_high-beta.xlsx")
# sheet_gamma = for_gamma["Config 1"]
# Gamma = sheet_gamma["C3:C50"]

# p1 = bar(Gamma[1:length_of_day],
#     framestyle = :box,
#     # size = (700, 400),
#     legend = :topleft,

#     color = :cornflowerblue,
#     linecolor = :match,
#     ylims = (0,15), 

#     label = "",
#     ylabel = L"\Gamma_{st}",
#     yguidefont = font(14),
#     # yguidefont = font(13, "times bold"),
#     left_margin = 8Plots.mm,
#     bottom_margin = 7Plots.mm,
#     right_margin = -2Plots.mm,
#     # top_margin = 2Plots.mm,

#     xtickfontsize = 10,
#     title = "Winter",
#     titlefont = font(13, "times bold"),
#     xlabel = "Time [h]",
#     xguidefont = font(10, "times"),
#     tickfont = font(9, :times),
#     tickfontvalign = :left,
# )
# # ylabel!("Electricity consumption [MWh]", labelweight = :bold)
# axis2 = twinx()
# plot!(axis2, α_IL[1:length_of_day],
#     color = :red,
#     line = (2.5, :dash), 
#     label = "",
#     yformatter=_->"",
#     ylabel = "",
#     ylims = (0, 170),
# )
# xlims!(0, length_of_day, widen = true)
# xticks!([0:3:length_of_day;], ["0", "6", "12", "18", "24"])

# p2 = bar(Gamma[1+length_of_day:2*length_of_day],
#     framestyle = :box,
#     # size = (700, 400),
#     legend = :topleft,
#     color = :cornflowerblue,
#     linecolor = :match,
#     ylims = (0,15), 

#     label = "",
#     ylabel = "",
#     left_margin = -2Plots.mm,
#     # bottom_margin = 2Plots.mm,
#     right_margin = -2Plots.mm,

#     yformatter=_->"",
#     xtickfontsize = 10,
#     xlabel = "Time [h]",
#     xguidefont = font(10, "times"),
#     title = "Spring",
#     titlefont = font(13, "times bold"),
#     tickfont = font(9, :times),

# )
# axis2 = twinx()
# plot!(axis2, α_IL[1+length_of_day:2*length_of_day],
#     color = :red,
#     line = (2.5, :dash), 
#     label = "",
#     yformatter=_->"",
#     ylabel = "",
#     ylims = (0, 170),
# )
# xlims!(0, length_of_day, widen = true)
# xticks!([0:3:length_of_day;], ["0", "6", "12", "18", "24"])


# p3 = bar(Gamma[1+2*length_of_day:3*length_of_day],
#     framestyle = :box,
#     # size = (700, 400),
#     legend = :topleft,

#     color = :cornflowerblue,
#     linecolor = :match,
#     ylims = (0, 15), 

#     label = "",
#     ylabel = "",
#     left_margin = -2Plots.mm,
#     # bottom_margin = 2Plots.mm,
#     right_margin = -2Plots.mm,

#     yformatter=_->"",
#     xtickfontsize = 10,
#     xlabel = "Time [h]",
#     xguidefont = font(10, "times"),
#     title = "Summer",
#     titlefont = font(13, "times bold"),
#     tickfont = font(9, :times),
# )
# axis2 = twinx()
# plot!(axis2, α_IL[1+2*length_of_day:3*length_of_day],
#     color = :red,
#     line = (2.5, :dash), 
#     label = "",
#     yformatter=_->"",
#     ylabel = "",
#     ylims = (0, 170),
# )
# xlims!(0, length_of_day, widen = true)
# xticks!([0:3:length_of_day;], ["0", "6", "12", "18", "24"])


# p4 = bar(Gamma[1+3*length_of_day:4*length_of_day],
#     framestyle = :box,
#     # size = (700, 400),
#     legend = :topleft,

#     color = :cornflowerblue,
#     linecolor = :match,
#     ylims = (0, 15), 

#     label = "",
#     ylabel = "",
#     left_margin = -2Plots.mm,
#     right_margin = 8Plots.mm,
#     # bottom_margin = 2Plots.mm,

#     yformatter=_->"",
#     xtickfontsize = 10,
#     xlabel = "Time [h]",
#     xguidefont = font(10, "times"),
#     title = "Fall",
#     titlefont = font(13, "times bold"),
#     tickfont = font(9, :times),
# )
# axis2 = twinx()
# plot!(axis2, α_IL[1+3*length_of_day:4*length_of_day],
#     color = :red,
#     line = (2.5, :dash), 
#     label = "",
#     ylabel = "Interruptible load price [\$/MWh]",
#     yguidefont = font(12, "times bold"),
#     ylims = (0, 170),
# )
# xlims!(0, length_of_day, widen = true)
# xticks!([0:3:length_of_day;], ["0", "6", "12", "18", "24"])


# # p5 = plot(1,
# #     color = :black,
# #     linewidth = 3,
# #     label = "Electricity price",
# #     legendfontsize = 11,
# #     framestyle = :none,
# #     foreground_color_legend = nothing,
# #     legend = :topright
# # )
# # plot!(p5, 1,
# #     color = :red,
# #     line = (3, :dash),
# #     label = "Interruptible load price",
# #     top_margin = 0Plots.mm,
# #     bottom_margin = 1Plots.mm,
# #     legendfont = font(12, "times bold"),
# # )
# # axis2 = twinx()
# # bar!(axis2, 1,
# #     color = :aquamarine3,
# #     linecolor = :match,
# #     label = "Interruptible load provided",
# #     foreground_color_legend = nothing,
# #     framestyle = :none,
# # )
# # plot!(axis2, 1,
# #     color = :blue,
# #     linewidth = 2,
# #     label = "Nominal power consumption",
# #     legend = :topleft,
# #     legendfont = font(12, "times bold"),
# # )

# l = @layout [
#     grid(1, 4)
# ]

# # plt = plot(p1, p2)
# # plt = plot(p1, p2, p5, layout = l, size = (700, 420))
# # plt = plot(p1, p2, p3, p4, p5, layout = l, size = (1400, 420))
# plt = plot(p1, p2, p3, p4, layout = l, size = (1400, 360))
# # savefig("./gamma_high-beta.pdf")