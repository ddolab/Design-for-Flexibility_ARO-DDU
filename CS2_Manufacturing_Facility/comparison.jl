# In this case study, we only want to show how additional flexibility may be discovered
# using our approach as compared to traditional flexibility analysis.

# flexibility parameters data
β_d = 40
β_s = 1
q = [-β_d; β_d; -β_d; β_d; -β_s; β_s]

Demand_3 = 30
Demand_5 = 30
Supply_6 = 10


using JuMP, Gurobi, LinearAlgebra, Plots
# function to find the worst-case profit for fixed flexibility requirements
function fixed_flexibility(flex_index)
    reform_dff = Model(Gurobi.Optimizer)
    # set_optimizer_attribute(reform_dff, "DualReductions", 0)
    set_optimizer_attribute(reform_dff, "TimeLimit", 2000)
    set_optimizer_attribute(reform_dff, "MIPGap", 0.01)

    @variables(reform_dff, begin
        d[1:nd]
        y[1:ny]
        z_bin[1:nz_bin]
        η
        δ[1:M] >= 0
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
    # set_lower_bound.(Zbar_cont, -500)
    # set_upper_bound.(Zbar_cont, 500)

    # other dual variables
    ζ = Dict(n => @variable(reform_dff, [1:M], lower_bound = 0.0) for n = 1:N)

    # constraints
    @constraints(
        reform_dff,
        begin
            dot(δ, v + U * y) <= η - dot(r_bin, z_bin)

            W'δ .>= Zbar_cont'r_cont + r_θ

            [n in 1:N], dot(ζ[n], v + U * y) <= -dot(b_bin[n], z_bin)

            [n in 1:N], W'ζ[n] .>= A[n] * d + Zbar_cont'b_cont[n] - c[n]

            # constraints on design variable
            D_cons * d .<= db_cons

            # constraints on flexibility parameters
            Y_cons * y .<= yb_cons

            # y[3] == Demand_5
            # y[4] == Demand_5
            y[3] == Demand_5 - 8 * flex_index
            y[4] == Demand_5 + 6 * flex_index

            # y[1] == 50 - 7 * flex_index
            # y[2] == 50 + 5 * flex_index
            y[1] == Demand_3
            y[2] == Demand_3

            y[5] == Supply_6 - 5 * flex_index
            y[6] == Supply_6 + 2 * flex_index
        end
    )

    @objective(reform_dff, Min, dot(p, d) - dot(q, y) + η)
    optimize!(reform_dff)

    return dot(p, value.(d)) + value.(η)
end

# we find the largest possible uncertainty by requiring the model to achieve atleast the worst-case
# amount profit we obtained from the function above
function largest_uncertainty(profit, flex_index)
    reform_dff = Model(Gurobi.Optimizer)
    set_optimizer_attribute(reform_dff, "DualReductions", 0)
    set_optimizer_attribute(reform_dff, "TimeLimit", 2000)
    set_optimizer_attribute(reform_dff, "MIPGap", 0.01)

    @variables(reform_dff, begin
        d[1:nd]
        y[1:ny]
        z_bin[1:nz_bin]
        η
        δ[1:M] >= 0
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
    # set_lower_bound.(Zbar_cont, -500)
    # set_upper_bound.(Zbar_cont, 500)

    # other dual variables
    ζ = Dict(n => @variable(reform_dff, [1:M], lower_bound = 0.0) for n = 1:N)

    # constraints
    @constraints(
        reform_dff,
        begin
            dot(δ, v + U * y) <= η - dot(r_bin, z_bin)
            W'δ .>= Zbar_cont'r_cont + r_θ
            [n in 1:N], dot(ζ[n], v + U * y) <= -dot(b_bin[n], z_bin)
            [n in 1:N], W'ζ[n] .>= A[n] * d + Zbar_cont'b_cont[n] - c[n]

            # constraints on design variable
            D_cons * d .<= db_cons

            # constraints on flexibility parameters
            Y_cons * y .<= yb_cons

            # y[3] == Demand_5
            # y[4] == Demand_5
            # y[3] == 30 - 18*Fd
            # y[4] == 30 + 6*Fd
            y[1] == Demand_3
            y[2] == Demand_3

            # requires the uncertainty set to be a superset of the uncertainty
            # set from flexibility analysis
            # y[1] <= 50 - 7 * flex_index
            # y[2] >= 50 + 5 * flex_index
            y[3] <= Demand_5 - 8 * flex_index
            y[4] >= Demand_5 + 6 * flex_index
            y[5] <= Supply_6 - 5 * flex_index
            y[6] >= Supply_6 + 2 * flex_index

            # y[1] <= 50
            # y[2] >= 50
            # y[3] <= 30
            # y[4] >= 30
            # y[5] <= 10
            # y[6] >= 10

            # fixing upper limit on profit
            dot(p, d) + η <= profit
        end
    )

    @objective(reform_dff, Min, -dot(q, y))
    optimize!(reform_dff)

    return value.(y), dot(p, value.(d)) + value.(η)
end

# Fix the range of flexibility indices
flex_indices = 0.2:0.2:1.2
profits_flex = Dict(flex_index => 0.0 for flex_index in flex_indices)
profits = Dict(flex_index => 0.0 for flex_index in flex_indices)
flex_params = Dict(flex_index => zeros(4) for flex_index in flex_indices)

for flex_index in flex_indices
    profits_flex[flex_index] = round(fixed_flexibility(flex_index), digits = 4, RoundUp)

    flex_params[flex_index], profits[flex_index] =
        largest_uncertainty(profits_flex[flex_index], flex_index)
end


# PLOTS
plot_x = []
for flex_index in flex_indices
    append!(plot_x, -profits[flex_index])
end

# Uncertain parameter 1: Demand
# min_flex_1 = -7 * flex_indices .+ 50
# max_flex_1 = 5 * flex_indices .+ 50

min_flex_1 = -8 * flex_indices .+ Demand_5
max_flex_1 = 6 * flex_indices .+ Demand_5

min_dff_1 = []
max_dff_1 = []
for flex_index in flex_indices
    # append!(min_dff_1, flex_params[flex_index][1])
    # append!(max_dff_1, flex_params[flex_index][2])
    append!(min_dff_1, flex_params[flex_index][3])
    append!(max_dff_1, flex_params[flex_index][4])
end

# Uncertain parameter 2: Supply limit
min_flex_2 = -5 * flex_indices .+ Supply_6
max_flex_2 = 2 * flex_indices .+ Supply_6

min_dff_2 = []
max_dff_2 = []
for flex_index in flex_indices
    append!(min_dff_2, flex_params[flex_index][5])
    append!(max_dff_2, flex_params[flex_index][6])
end

# Plots
# Plot - 1
p1 = bar(
    plot_x,
    min_dff_1,
    fillto = max_dff_1,
    bar_width = 2,
    color = :red,
    linecolor = :match,
    fillalpha = 0.6,
    linealpha = 0.6,
    foreground_color_legend = nothing,
    background_color_legend = nothing,
    label = "Multiple flexibility indicators",
    xlabel = "Profit [\$]",
    # ylabel = "Feasible values for D₃",
    ylabel = "Feasible values for D₅",
    legendposition = :bottomright
)
bar!(
    p1,
    plot_x,
    min_flex_1,
    fillto = max_flex_1,
    bar_width = 4,
    color = :blue,
    linecolor = :match,
    fillalpha = 0.4,
    linealpha = 0.4,
    label = "Single flexibility index",
)
display(p1)
# savefig("./Results/CS2_comparison_D5.pdf")

# Plot - 2
p2 = bar(
    plot_x,
    min_dff_2,
    fillto = max_dff_2,
    bar_width = 2,
    color = :red,
    linecolor = :match,
    fillalpha = 0.6,
    linealpha = 0.6,
    foreground_color_legend = nothing,
    background_color_legend = nothing,
    label = "Multiple flexibility indicators",
    xlabel = "Profit [\$]",
    ylabel = "Feasible values for O₆ˢᵘᵖ",
)
bar!(
    p2,
    plot_x,
    min_flex_2,
    fillto = max_flex_2,
    bar_width = 4,
    color = :blue,
    linecolor = :match,
    fillalpha = 0.4,
    linealpha = 0.4,
    label = "Single flexibility index",
)
display(p2)
# savefig("./Results/CS2_comparison_O6.pdf")

