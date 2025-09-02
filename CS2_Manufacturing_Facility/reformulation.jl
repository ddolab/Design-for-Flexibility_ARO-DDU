# Reformulated model for the Design for Flexibility problem
# with only conitnuous control variables

# minimize_{d ∈ D, y ∈ Y}    dot(p, d) - dot(q, y) + Q(d, y)

# where Q(d, y) is given by the following model:
# minimize_{z ∈ Z}   dot(r_z, z) + dot(r_θ, θ)
# subject to         dot(θ, A_n d) + dot(b_n, z) ≤ dot(θ, c_n) ∀ n = 1:N, θ ∈ T(y)

# In this file, we consider the case where the control variables 'z'
# can be only continuous

# Mixed-integer recourse in control variables is achieved using affine
# linear decision rules 

# flexibility parameters data
β_d = 3.1
β_s = 0.1
q = [-β_d; β_d; -β_d; β_d; -β_s; β_s]

θnom = [50; 20]

using JuMP, Gurobi, LinearAlgebra

# flexibility index
Fd = 0.2

reform_dff = Model(Gurobi.Optimizer)
set_optimizer_attribute(reform_dff, "DualReductions", 0)
# set_optimizer_attribute(reform_dff, "TimeLimit", 2000)
set_optimizer_attribute(reform_dff, "MIPGap", 0.01)
# set_optimizer_attribute(reform_dff, "NumericFocus", 3)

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
# set_lower_bound.(Zbar_cont, -500)
# set_upper_bound.(Zbar_cont, 500)

# other dual variables
ζ = Dict(n => @variable(reform_dff, [1:M], lower_bound = 0.0) for n = 1:N)

# constraints
@constraints(reform_dff, begin
    # dot(δ, v + U * y) <= η - dot(r_bin, z_bin)

    # W'δ .>= Zbar_cont'r_cont + r_θ

    dot(r_bin, z_bin) + dot(r_cont, Zbar_cont*θnom) <= η

    [n in 1:N], dot(ζ[n], v + U * y) <= -dot(b_bin[n], z_bin)

    [n in 1:N], W'ζ[n] .>= A[n] * d + Zbar_cont'b_cont[n] - c[n]

    # constraints on design variable
    D_cons * d .<= db_cons

    # constraints on flexibility parameters
    Y_cons * y .<= yb_cons

    # y[1] == θ_min[2]
    # y[2] == θ_max[2]
    # y[3] == θ_min[3]
    # y[4] == θ_max[3]
    # y[5] == θ_min[4]
    # y[6] == θ_max[4]

    # # y[3] == 30
    # # y[4] == 30
    # y[1] == 50
    # y[2] == 50
    # # y[1] == 50
    # y[4] == 50
    # # y[5] == 10
    # y[6] == 20

    # y[3] == 40 - 2*Fd
    # y[4] == 40 + 4*Fd
    # y[1] <= 50-7*Fd
    # y[2] >= 50+5*Fd
    # y[3] <= 40-2*Fd
    # y[4] >= 40+4*Fd
    # y[5] <= 10-1*Fd
    # y[6] >= 10+4*Fd
    # y[2] == 60
    # y[6] == 20

    # y[1] == 50 - 7 * Fd
    # y[2] == 50 + 5 * Fd

    y[3] == 45 - 2 * Fd
    y[4] == 45 + 3 * Fd
    y[5] == 15 - 1 * Fd
    y[6] == 15 + 3 * Fd

    # y[2] - y[1] >= 12*Fd
    # y[6] - y[5] >= 7*Fd
    # y[4] - y[3] >= 24*Fd

    # fixing upper limit on profit
    # dot(p, d) + η <= -180.598

    y[1] == 50
    y[2] == 50

    # y[4] == 50
    # y[4] - y[3] >= 25.06

    # y[6] == 20

    # fixing upper limit on profit (profit here is negative of true value)
    # dot(p, d) + η <= -121.15485436893259
end)

# @objective(reform_dff, Min, -dot(q, y))
@objective(reform_dff, Min, dot(p, d) - dot(q, y) + η)
# @objective(reform_dff, Max, y[6] - y[5])
# @objective(reform_dff, Min, dot(p, d) - β_s*(y[2]-y[1])*(y[6]-y[5]) + η)
optimize!(reform_dff)

# println("y: ", value.(y))
# println("Profit: ", -dot(p, value.(d)) - value.(η))


# # amounts of each product purchased
# purch = Dict(j => 0.0 for j in J)
# uncert = [1; 40; 36; 25]

# for j in J
#     purch[j] = sum(
#         sum(
#             μ[i, j, k] *
#             dot(value.(Zbar_cont)[sum(size(K[i])[1] for i = 1:(i-1); init = 0)+k, :],
#             uncert) for k in K_C[j, i]; init = 0
#         ) - 
#         sum(
#             μ[i, j, k] *
#             dot(value.(Zbar_cont)[sum(size(K[i])[1] for i = 1:(i-1); init = 0)+k, :],
#             uncert) for k in K_P[j, i]; init = 0 
#         ) for i in I
#     )
# end

# purch[3] = purch[3] + uncert[2]
# purch[5] = purch[5] + uncert[3]