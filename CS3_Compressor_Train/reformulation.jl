using JuMP, Gurobi, LinearAlgebra
# Single stage RO problem with decision-dependent uncertainty set (simplified)
# minimize     c'x
# subject to   a_n'x + ξ'̄A_n x + d_n'y + ξ'̄D_ny ≤ b_n + ξ'̄b_n ∀ n \in N, ξ \in Ξ(y)
#              ̃Ax + ̃Dy ≤ ̃b

# with Ξ(y) = {ξ: Wξ ≤ v + Uy}


reform_simple = Model(Gurobi.Optimizer)
set_optimizer_attribute(reform_simple, "DualReductions", 0)
# set_optimizer_attribute(reform_simple, "TimeLimit", 36000)
set_optimizer_attribute(reform_simple, "MIPGap", 0.005)
# set_optimizer_attribute(reform_simple, MOI.Silent(), true)

# model variables
@variables(reform_simple, begin
    x[1:nx]
    y[1:ny] >= 0.0
end)

# binary variables
set_binary.(x[vars_des+1:vars_des+vars_des_bin])
set_binary.(x[vars_des+vars_des_bin+vars_op_IL+1:vars_des+vars_des_bin+vars_op_IL+vars_op_IL_bin])

# # positive variables
# set_lower_bound.(x[1:vars_des], 0.0)
# set_lower_bound.(x[vars_des+vars_des_bin+1:vars_des+vars_des_bin+vars_op_IL], 0.0)
# set_lower_bound.(x[vars_des+vars_des_bin+vars_op_IL+vars_op_IL_bin+1:vars_des+vars_des_bin+vars_op_IL+vars_op_IL_bin+vars_op_flo_nominal], 0.0)

# dual and linearization variables
p = Dict(n => @variable(reform_simple, [1:size(v)[1]], lower_bound = 0.0) for n = 1:ncons)

@constraints(
    reform_simple,
    begin
        Atilde * x + Dtilde * y .<= btilde
        [n in 1:ncons], W'p[n] .== Abar[n] * x + Dbar[n] * y - bbar[n]

        # Constraints with bilinear terms
        [n in 1:ncons], dot(v + U * y, p[n]) <= b[n] - dot(a[n], x) - dot(d[n], y)

        # [n in 1:ncons], p[n] .<= 100
        x[vars_des+1:vars_des+vars_des_bin] .== 1
    end
)

@objective(reform_simple, Min, cx'x + cy'y)
optimize!(reform_simple)