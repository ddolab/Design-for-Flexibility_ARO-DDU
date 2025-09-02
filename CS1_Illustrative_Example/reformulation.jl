# load case study
with_control_variable = 0 # 0 if case study without control variables needs to be solved
with_recourse = 1 # 1 if case study with recourse needs to be solved

include("./CS_1_illustrative_example.jl")

nx, ny, nξ, ncons, nxcons, Atilde, Dtilde, btilde, a, Abar, d, Dbar, b, bbar, cx, β, W, U, v = parameters(with_control_variable, with_recourse)

using JuMP, Gurobi, LinearAlgebra
# Single stage RO problem with decision-dependent uncertainty set (simplified)
# minimize     c'x
# subject to   a_n'x + ξ'̄A_n x + d_n'y + ξ'̄D_ny ≤ b_n + ξ'̄b_n ∀ n \in N, ξ \in Ξ(y)
#              ̃Ax + ̃Dy ≤ ̃b

# with Ξ(y) = {ξ: Wξ ≤ v + Uy}

reform_simple = Model(Gurobi.Optimizer)
# set_optimizer_attribute(reform_simple, "DualReductions", 0)
set_optimizer_attribute(reform_simple, "TimeLimit", 7200)
set_optimizer_attribute(reform_simple, "MIPGap", 0.001)
# set_optimizer_attribute(reform_simple, "MIPFocus", 3)
# set_optimizer_attribute(reform_simple, MOI.Silent(), true)

# model variables
@variables(reform_simple, begin
    x[1:nx]
    y[1:ny]
end)


# dual variables
p = Dict(n => @variable(reform_simple, [1:size(v)[1]], lower_bound = 0.0) for n = 1:ncons)


@constraints(
    reform_simple,
    begin
        Atilde * x + Dtilde * y .<= btilde
        [n in 1:ncons], W'p[n] .== Abar[n] * x + Dbar[n] * y - bbar[n]

        # Constraints with bilinear terms
        [n in 1:ncons], dot(v + U * y, p[n]) <= b[n] - dot(a[n], x) - dot(d[n], y)
    end
)

@objective(reform_simple, Min, cx'x - β[1]*(y[2]-y[1])*(y[4]-y[3]))
optimize!(reform_simple)