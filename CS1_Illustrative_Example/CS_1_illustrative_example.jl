# illustrative example parameters
# uncertain parameters are represented by ξ instead of θ

# parameters for cases with and without recourse can be adjusted in this file
# reformulation.jl uses the function from this file
function parameters(with_control_variable, with_recourse)
    if with_control_variable == 0
        nx = 2 # x_1, x_2
        ny = 4 # θ^{min}_1, θ^{max}_1, θ^{min}_2, θ^{max}_2
        nξ = 2

        α = [100; 1; 0; 0; 0]
        β = [2; 2]

        ncons = 3
        nxcons = 14

        # constraints that do not have uncertain parameters
        # Atilde x + Dtilde y ≤ btilde
        Atilde = zeros(nxcons, nx)
        Dtilde = zeros(nxcons, ny)
        btilde = zeros(nxcons)

        # constraints that have uncertain parameters
        # a_n'x + ξ'̄A_n x + d_n'y + ξ'̄D_ny ≤ b_n + ξ'̄b_n
        a = Dict(n => zeros(nx) for n = 1:ncons)
        Abar = Dict(n => zeros(nξ, nx) for n = 1:ncons)
        d = Dict(n => zeros(ny) for n = 1:ncons)
        Dbar = Dict(n => zeros(nξ, ny) for n = 1:ncons)
        b = Dict(n => 0.0 for n = 1:ncons)
        bbar = Dict(n => zeros(nξ) for n = 1:ncons)

        # objective function: c'x
        cx = zeros(nx)

        cx = α[1:nx]

        # a x + d y + ξ Abar x + ξ Dbar y ≤ b + ξ bbar
        # -ξ1 x1 ≤ 50 - 5 ξ2
        Abar[1][1, 1] = -1
        b[1] = 50
        bbar[1][2] = -5

        # -ξ1 x1 ≤ -100 + 10 ξ2
        Abar[2][1, 1] = -1
        b[2] = -100
        bbar[2][2] = 10

        # -x2 ≤ -3ξ1 - ξ2
        a[3][2] = -1
        bbar[3][1] = -3
        bbar[3][2] = -1

        # limits on design variables x_1, x_2
        Atilde[1, 1] = -1
        btilde[1] = -1

        Atilde[2, 1] = 1
        btilde[2] = 10

        Atilde[3, 2] = -1
        btilde[3] = -50

        Atilde[4, 2] = 1
        btilde[4] = 100

        ξmin_lower = 2
        ξmin_upper = 40

        # limits on uncertainty affecting variables
        Dtilde[5, 1] = -1 # \xi_min_1 >= 10
        btilde[5] = -ξmin_lower

        Dtilde[6, 1] = 1 # \xi_min_1 <= 50
        btilde[6] = ξmin_upper

        Dtilde[7, 2] = -1 # \xi_max_1 >= 10
        btilde[7] = -ξmin_lower

        Dtilde[8, 2] = 1 # \xi_max_1 <= 50
        btilde[8] = ξmin_upper

        Dtilde[9, 3] = -1 # \xi_min_2 >= 10
        btilde[9] = -ξmin_lower

        Dtilde[10, 3] = 1 # \xi_min_2 <= 50
        btilde[10] = ξmin_upper

        Dtilde[11, 4] = -1 # \xi_max_2 >= 10
        btilde[11]= -ξmin_lower

        Dtilde[12, 4] = 1 # \xi_max_2 <= 50
        btilde[12] = ξmin_upper

        Dtilde[13, 1] = 1
        Dtilde[13, 2] = -1
        # btilde[13] = -1

        Dtilde[14, 3] = 1
        Dtilde[14, 4] = -1
        # btilde[14] = -1

        # Uncertainty set
        # Ξ(y) = {ξ: Wξ ≤ v + Uy, ̄Wξ ≤ ̄v}
        W = zeros(4, nξ)
        v = zeros(4)
        U = zeros(4, ny)

        W[1, 1] = -1
        U[1, 1] = -1

        W[2, 1] = 1
        U[2, 2] = 1

        W[3, 2] = -1
        U[3, 3] = -1

        W[4, 2] = 1
        U[4, 4] = 1

        return nx, ny, nξ, ncons, nxcons, Atilde, Dtilde, btilde, a, Abar, d, Dbar, b, bbar, cx, β, W, U, v

    elseif with_control_variable == 1 && with_recourse == 0
        nx = 5 # x_1, x_2, ̄y0, y1, η
        ny = 4 # θ^{min}_1, θ^{max}_1, θ^{min}_2, θ^{max}_2
        nξ = 2

        α = [100; 1; 0; 0; 5]
        β = [2; 1]

        ncons = 5
        nxcons = 16

        # constraints that do not have uncertain parameters
        # Atilde x + Dtilde y ≤ btilde
        Atilde = zeros(nxcons, nx)
        Dtilde = zeros(nxcons, ny)
        btilde = zeros(nxcons)

        # constraints that have uncertain parameters
        # a_n'x + ξ'̄A_n x + d_n'y + ξ'̄D_ny ≤ b_n + ξ'̄b_n
        a = Dict(n => zeros(nx) for n = 1:ncons)
        Abar = Dict(n => zeros(nξ, nx) for n = 1:ncons)
        d = Dict(n => zeros(ny) for n = 1:ncons)
        Dbar = Dict(n => zeros(nξ, ny) for n = 1:ncons)
        b = Dict(n => 0.0 for n = 1:ncons)
        bbar = Dict(n => zeros(nξ) for n = 1:ncons)

        # objective function: c'x
        cx = zeros(nx)

        cx = α[1:nx]

        # a x + d y + ξ Abar x + ξ Dbar y ≤ b + ξ bbar
        # -ξ1 x1 ≤ 50 - 5 ξ2
        Abar[1][1, 1] = -1
        b[1] = 50
        bbar[1][2] = -5

        # -ξ1 x1 ≤ -100 + 10 ξ2
        Abar[2][1, 1] = -1
        b[2] = -100
        bbar[2][2] = 10

        # -x2 ≤ -3ξ1 - ξ2
        a[3][2] = -1
        bbar[3][1] = -3
        bbar[3][2] = -1

        # constraints with control variable
        # without recourse
        a[4][1] = -1
        a[4][3] = 8
        bbar[4][1] = 4
        bbar[4][2] = -1
        b[4] = 5

        a[5][1] = -1
        a[5][3] = -4
        bbar[5][1] = -2
        bbar[5][2] = -1
        b[5] = 5

        # limits when no recourse
        Atilde[15, 3] = -1
        btilde[15] = -1

        Atilde[16, 3] = 1
        btilde[16] = 10


        # limits on design variables x_1, x_2
        Atilde[1, 1] = -1
        btilde[1] = -1

        Atilde[2, 1] = 1
        btilde[2] = 10

        Atilde[3, 2] = -1
        btilde[3] = -50

        Atilde[4, 2] = 1
        btilde[4] = 100

        ξmin_lower = 2
        ξmin_upper = 40

        # limits on uncertainty affecting variables
        Dtilde[5, 1] = -1 # \xi_min_1 >= 10
        btilde[5] = -ξmin_lower

        Dtilde[6, 1] = 1 # \xi_min_1 <= 50
        btilde[6] = ξmin_upper

        Dtilde[7, 2] = -1 # \xi_max_1 >= 10
        btilde[7] = -ξmin_lower

        Dtilde[8, 2] = 1 # \xi_max_1 <= 50
        btilde[8] = ξmin_upper

        Dtilde[9, 3] = -1 # \xi_min_2 >= 10
        btilde[9] = -ξmin_lower

        Dtilde[10, 3] = 1 # \xi_min_2 <= 50
        btilde[10] = ξmin_upper

        Dtilde[11, 4] = -1 # \xi_max_2 >= 10
        btilde[11]= -ξmin_lower

        Dtilde[12, 4] = 1 # \xi_max_2 <= 50
        btilde[12] = ξmin_upper

        Dtilde[13, 1] = 1
        Dtilde[13, 2] = -1
        # btilde[13] = -1

        Dtilde[14, 3] = 1
        Dtilde[14, 4] = -1
        # btilde[14] = -1

        # Uncertainty set
        # Ξ(y) = {ξ: Wξ ≤ v + Uy, ̄Wξ ≤ ̄v}
        W = zeros(4, nξ)
        v = zeros(4)
        U = zeros(4, ny)

        W[1, 1] = -1
        U[1, 1] = -1

        W[2, 1] = 1
        U[2, 2] = 1

        W[3, 2] = -1
        U[3, 3] = -1

        W[4, 2] = 1
        U[4, 4] = 1

        return nx, ny, nξ, ncons, nxcons, Atilde, Dtilde, btilde, a, Abar, d, Dbar, b, bbar, cx, β, W, U, v

    elseif with_control_variable == 1 && with_recourse == 1
        nx = 5 # x_1, x_2, ̄y0, y1, η
        ny = 4 # θ^{min}_1, θ^{max}_1, θ^{min}_2, θ^{max}_2
        nξ = 2

        α = [100; 1; 0; 0; 5]
        β = [2; 1]

        ncons = 8
        nxcons = 20

        # constraints that do not have uncertain parameters
        # Atilde x + Dtilde y ≤ btilde
        Atilde = zeros(nxcons, nx)
        Dtilde = zeros(nxcons, ny)
        btilde = zeros(nxcons)

        # constraints that have uncertain parameters
        # a_n'x + ξ'̄A_n x + d_n'y + ξ'̄D_ny ≤ b_n + ξ'̄b_n
        a = Dict(n => zeros(nx) for n = 1:ncons)
        Abar = Dict(n => zeros(nξ, nx) for n = 1:ncons)
        d = Dict(n => zeros(ny) for n = 1:ncons)
        Dbar = Dict(n => zeros(nξ, ny) for n = 1:ncons)
        b = Dict(n => 0.0 for n = 1:ncons)
        bbar = Dict(n => zeros(nξ) for n = 1:ncons)

        # objective function: c'x
        cx = zeros(nx)

        cx = α[1:nx]

        # a x + d y + ξ Abar x + ξ Dbar y ≤ b + ξ bbar
        # -ξ1 x1 ≤ 50 - 5 ξ2
        Abar[1][1, 1] = -1
        b[1] = 50
        bbar[1][2] = -5

        # -ξ1 x1 ≤ -100 + 10 ξ2
        Abar[2][1, 1] = -1
        b[2] = -100
        bbar[2][2] = 10

        # -x2 ≤ -3ξ1 - ξ2
        a[3][2] = -1
        bbar[3][1] = -3
        bbar[3][2] = -1

        # constraints with control variable
        # with recourse
        a[4][1] = -1
        a[4][3] = 8
        Abar[4][1, 4] = 8
        # Abar[4][2, 5] = 8
        bbar[4][1] = 4
        bbar[4][2] = -1
        b[4] = 5

        a[5][1] = -1
        a[5][3] = -4
        Abar[5][1, 4] = -4
        # Abar[5][2, 5] = -4
        bbar[5][1] = -2
        bbar[5][2] = -1
        b[5] = 5

        # constraints on control variable
        # 1 ≤ ̄y0 + ̄y1 ξ1≤ 10
        a[6][3] = -1
        Abar[6][1, 4] = -1
        # Abar[6][2, 5] = -1
        b[6] = -0

        a[7][3] = 1
        Abar[7][1, 4] = 1
        # Abar[7][2, 5] = 1
        b[7] = 10

        # epigraph
        a[8][nx] = -1
        a[8][3] = 1
        Abar[8][1, 4] = 1
        # Abar[8][2, 5] = 1

        Atilde[15, nx] = -1
        btilde[15] = -0

        Atilde[16, nx] = 1
        btilde[16] = 10

        bigM = 100

        Atilde[17, 3] = -1
        btilde[17] = bigM

        Atilde[18, 3] = 1
        btilde[18] = bigM

        Atilde[19, 4] = -1
        btilde[19] = bigM

        Atilde[20, 4] = 1
        btilde[20] = bigM


        # limits on design variables x_1, x_2
        Atilde[1, 1] = -1
        btilde[1] = -1

        Atilde[2, 1] = 1
        btilde[2] = 10

        Atilde[3, 2] = -1
        btilde[3] = -50

        Atilde[4, 2] = 1
        btilde[4] = 100

        ξmin_lower = 2
        ξmin_upper = 40

        # limits on uncertainty affecting variables
        Dtilde[5, 1] = -1 # \xi_min_1 >= 10
        btilde[5] = -ξmin_lower

        Dtilde[6, 1] = 1 # \xi_min_1 <= 50
        btilde[6] = ξmin_upper

        Dtilde[7, 2] = -1 # \xi_max_1 >= 10
        btilde[7] = -ξmin_lower

        Dtilde[8, 2] = 1 # \xi_max_1 <= 50
        btilde[8] = ξmin_upper

        Dtilde[9, 3] = -1 # \xi_min_2 >= 10
        btilde[9] = -ξmin_lower

        Dtilde[10, 3] = 1 # \xi_min_2 <= 50
        btilde[10] = ξmin_upper

        Dtilde[11, 4] = -1 # \xi_max_2 >= 10
        btilde[11]= -ξmin_lower

        Dtilde[12, 4] = 1 # \xi_max_2 <= 50
        btilde[12] = ξmin_upper

        Dtilde[13, 1] = 1
        Dtilde[13, 2] = -1
        # btilde[13] = -1

        Dtilde[14, 3] = 1
        Dtilde[14, 4] = -1
        # btilde[14] = -1

        # Uncertainty set
        # Ξ(y) = {ξ: Wξ ≤ v + Uy, ̄Wξ ≤ ̄v}
        W = zeros(4, nξ)
        v = zeros(4)
        U = zeros(4, ny)

        W[1, 1] = -1
        U[1, 1] = -1

        W[2, 1] = 1
        U[2, 2] = 1

        W[3, 2] = -1
        U[3, 3] = -1

        W[4, 2] = 1
        U[4, 4] = 1

        return nx, ny, nξ, ncons, nxcons, Atilde, Dtilde, btilde, a, Abar, d, Dbar, b, bbar, cx, β, W, U, v
    else
        print("Incorrect input for control and recourse preference!")
    end
end