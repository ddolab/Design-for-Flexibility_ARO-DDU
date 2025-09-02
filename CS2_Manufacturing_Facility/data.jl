# Supply chain design problem
using SparseArrays
big_M = 10

# # flexibility parameters data
# β_d = 0.1
# β_s = 0.1

# supply chain data
I = 1:4 # processes

# design costs and limits # Table 12 and Figure 5 from Wang et. al. (2016)
c_CP = [1; 1.2; 1.5; 1.4]
C_max = 100 * ones(4)
# C_max[2] = 25

# objective function
p = c_CP
# q = [-β_d; β_d; -β_d; β_d; -β_s; β_s]

J = 1:6 # materials

# raw materials costs: Table 11
c_PRC = [0.75; 0.5; big_M; 2; big_M; 0.15]
P_sale = [0; 0; 5; 0; 5; 0]

# Table 10
O_sup = [80; 100; 0; 100; 0] # O_sup[6] is an uncertain parameter

K = Dict(i => [1] for i in I) # schemes
K[2] = 1:2
K[3] = 1:4
K[4] = 1:2

K_C = Dict((j, i) => [] for j in J for i in I)
K_P = Dict((j, i) => [] for j in J for i in I)

K_C[1, 1] = [1]
K_C[1, 2] = [1, 2]
K_C[1, 3] = [1, 2]
K_C[2, 3] = [3, 4]
K_C[3, 4] = [1]
K_C[4, 4] = [2]
K_C[6, 1] = [1]
K_C[6, 2] = [2]

K_P[3, 1] = [1]
K_P[3, 2] = [1]
K_P[3, 3] = [1, 3]
K_P[4, 2] = [2]
K_P[4, 3] = [2, 4]
K_P[5, 4] = [1, 2]
K_P[6, 4] = [1, 2]

# Table 9
J_M = Dict((i, k) => 1 for i in I for k in K[i])
J_M[1, 1] = 3
J_M[2, 1] = 3
J_M[2, 2] = 4
J_M[3, 1] = 3
J_M[3, 2] = 4
J_M[3, 3] = 3
J_M[3, 4] = 4
J_M[4, 1] = 5
J_M[4, 2] = 5

# Table 9
μ = Dict((i, j, k) => 0.0 for i in I for j in J for k in K[i])
μ[1, 1, 1] = 1.05
μ[1, 3, 1] = 1.00
μ[1, 6, 1] = 1.03

μ[2, 1, 1] = 1.02
μ[2, 3, 1] = 1.00

μ[2, 1, 2] = 1.10
μ[2, 4, 2] = 1.00
μ[2, 6, 2] = 0.09

μ[3, 1, 1] = 1.10
μ[3, 3, 1] = 1.00

μ[3, 1, 2] = 1.20
μ[3, 4, 2] = 1.00

μ[3, 2, 3] = 1.08
μ[3, 3, 3] = 1.00

μ[3, 2, 4] = 1.05
μ[3, 4, 4] = 1.00

μ[4, 3, 1] = 1.20
μ[4, 5, 1] = 1.00
μ[4, 6, 1] = 0.05

μ[4, 4, 2] = 1.10
μ[4, 5, 2] = 1.00
μ[4, 6, 2] = 1.00

# operating costs: Tables 13 and 14
c_PRD = Dict((i, k) => 0.1 for i in I for k in K[i])
c_PRD[2, 1] = 0.2
c_PRD[3, 1] = 0.3
c_PRD[3, 3] = 0.3
c_PRD[4, 1] = 0.2
c_PRD[4, 2] = 0.1

c_FIX = Dict((i, k) => 10 for i in I for k in K[i])
c_FIX[2, 1] = 6
c_FIX[2, 2] = 8
c_FIX[3, 1] = 5
c_FIX[3, 3] = 5
c_FIX[4, 1] = 4
c_FIX[4, 2] = 5

# variables 
nd = size(I)[1]
ny = 6 # D^{min}_3, D^{max}_3, D^{min}_5, D^{max}_5, O^{min}_6, O^{max}_6 
nθ = 1 + 3 # θ[1] = 1 for ease of exposition!
nz_cont = sum(size(K[i])[1] for i in I)
nz_bin = sum(size(K[i])[1] for i in I)

# recourse function objective
r_cont = spzeros(nz_cont)
r_bin = spzeros(nz_bin)
r_θ = spzeros(nθ)

for i in I, k in K[i]
    idx = sum(size(K[i])[1] for i = 1:(i-1); init = 0) + k
    r_cont[idx] = c_PRD[i, k]
end

for j in J, i in I, k in K_P[j, i]
    idx = sum(size(K[i])[1] for i = 1:(i-1); init = 0) + k
    r_cont[idx] = r_cont[idx] - c_PRC[j] * μ[i, j, k]
end

for j in J, i in I, k in K_C[j, i]
    idx = sum(size(K[i])[1] for i = 1:(i-1); init = 0) + k
    r_cont[idx] = r_cont[idx] + c_PRC[j] * μ[i, j, k]
end

for i in I, k in K[i]
    r_bin[sum(size(K[i])[1] for i = 1:(i-1); init = 0)+k] = c_FIX[i, k]
end

# r_θ[3] = - P_sale[3]
# r_θ[4] = - P_sale[5]
r_θ[2] = c_PRC[3] - P_sale[3]
r_θ[3] = c_PRC[5] - P_sale[5]


# constraints with uncertain parameters
# mass balance + supply limits, flowrate limits
N =
    2 * size(J)[1] +
    3 * sum(size(K[i])[1] for i in I) +
    size(I)[1] +
    2 * sum(size(K[i])[1] for i in I)

A = Dict(n => spzeros(nθ, nd) for n = 1:N)
b_cont = Dict(n => spzeros(nz_cont) for n = 1:N)
b_bin = Dict(n => spzeros(nz_bin) for n = 1:N)
# c = Dict(n => 0.0 for n in 1:N)
c = Dict(n => spzeros(nθ) for n = 1:N)
# cbar = Dict( n => 0.0 for n in 1:N)

# mass balance + supply limits <=
for j in J
    for i in I, k in K_C[j, i]
        idx = sum(size(K[i])[1] for i = 1:(i-1); init = 0) + k
        b_cont[j][idx] = μ[i, j, k]
    end
    for i in I, k in K_P[j, i]
        idx = sum(size(K[i])[1] for i = 1:(i-1); init = 0) + k
        b_cont[j][idx] = -μ[i, j, k]
    end
end
for j = 1:5
    c[j][1] = O_sup[j]
end
c[3][2] = -1
c[5][3] = -1
c[6][4] = 1

# mass balance + supply limits >= 0
for j in J
    for i in I, k in K_C[j, i]
        idx = sum(size(K[i])[1] for i = 1:(i-1); init = 0) + k
        b_cont[size(J)[1]+j][idx] = -μ[i, j, k]
    end
    for i in I, k in K_P[j, i]
        idx = sum(size(K[i])[1] for i = 1:(i-1); init = 0) + k
        b_cont[size(J)[1]+j][idx] = μ[i, j, k]
    end
end
c[size(J)[1]+3][2] = 1
c[size(J)[1]+5][3] = 1

# 0 <= W() <= x()*C_max, W() <= C_P
for i in I, k in K[i]
    idx = sum(size(K[i])[1] for i = 1:(i-1); init = 0) + k
    b_cont[2*size(J)[1]+idx][idx] = -1
    c[2*size(J)[1]+idx][1] = 0

    b_cont[2*size(J)[1]+sum(size(K[i])[1] for i in I)+idx][idx] = 1
    b_bin[2*size(J)[1]+sum(size(K[i])[1] for i in I)+idx][idx] = -C_max[i]

    b_cont[2*size(J)[1]+2*sum(size(K[i])[1] for i in I)+idx][idx] = 1
    A[2*size(J)[1]+2*sum(size(K[i])[1] for i in I)+idx][1, i] = -1
end

# sum(x(k)) <= 1
for i in I, k in K[i]
    idx = sum(size(K[i])[1] for i = 1:(i-1); init = 0) + k
    b_bin[2*size(J)[1]+3*sum(size(K[i])[1] for i in I)+i][idx] = 1
    c[2*size(J)[1]+3*sum(size(K[i])[1] for i in I)+i][1] = 1
end

# 0 <= x() <= 1
for i in I, k in K[i]
    idx = sum(size(K[i])[1] for i = 1:(i-1); init = 0) + k
    b_bin[2*size(J)[1]+3*sum(size(K[i])[1] for i in I)+size(I)[1]+idx][idx] = -1

    b_bin[2*size(J)[1]+4*sum(size(K[i])[1] for i in I)+size(I)[1]+idx][idx] = 1
    c[2*size(J)[1]+4*sum(size(K[i])[1] for i in I)+size(I)[1]+idx][1] = 1
end


# constraints on design variable
# D_cons*d .<= db_cons
D_cons = spzeros(2 * nd, nd)
db_cons = spzeros(2 * nd)

for i = 1:size(I)[1]
    D_cons[(i-1)*2+1, i] = -1

    D_cons[(i-1)*2+2, i] = 1
    db_cons[(i-1)*2+2] = C_max[i]
end

# constraints on flexibility parameters
# Y_cons*y .<= yb_cons
Y_cons = spzeros(5 * (nθ - 1), ny)
yb_cons = spzeros(5 * (nθ - 1))

for j = 1:nθ-1
    Y_cons[(j-1)*5+1, 2*j-1] = -1

    Y_cons[(j-1)*5+2, 2*j-1] = 1
    # yb_cons[(j-1)*5 + 2] = 50

    Y_cons[(j-1)*5+3, 2*j] = -1

    Y_cons[(j-1)*5+4, 2*j] = 1
    # yb_cons[(j-1)*5 + 4] = 50

    Y_cons[(j-1)*5+5, 2*j-1] = 1
    Y_cons[(j-1)*5+5, 2*j] = -1
    # yb_cons[(j-1)*5 + 5] = -1
end

yb_cons[1] = -10
yb_cons[2] = 60
yb_cons[3] = -10
yb_cons[4] = 60
# yb_cons[5] = -1

yb_cons[5+1] = -1
yb_cons[5+2] = 50
yb_cons[5+3] = -1
yb_cons[5+4] = 50
yb_cons[5+5] = -1

yb_cons[10+1] = -1
yb_cons[10+2] = 20
yb_cons[10+3] = -1
yb_cons[10+4] = 20
yb_cons[10+5] = -1


# Uncertainty set
# T(y) = {θ: W θ <= v + U y}
M = 2 + 2 * (nθ - 1)
W = spzeros(M, nθ)
U = spzeros(M, ny)
v = spzeros(M)

W[1, 1] = 1
v[1] = 1
W[2, 1] = -1
v[2] = -1

for j = 1:nθ-1
    W[2+(j-1)*2+1, j+1] = -1
    U[2+(j-1)*2+1, 2*j-1] = -1

    W[2+(j-1)*2+2, j+1] = 1
    U[2+(j-1)*2+2, 2*j] = 1
end

# # Vertices generation info
# θ_min = spzeros(nθ)
# θ_max = spzeros(nθ)

# θ_min[1] = 1
# θ_max[1] = 1

# θ_min[2] = 30
# θ_min[3] = 20
# θ_min[4] = 10

# # θ_min[2] = 70
# # θ_min[3] = 50
# # θ_min[4] = 10

# θ_max[2] = 70
# θ_max[3] = 50
# θ_max[4] = 20


# R = [1; 1; 1; 1]
# breakpoints = breakpoints_values(θ_min, θ_max, R)
# vertices = vertices_generation(breakpoints, nθ, R)
# G_hat = G_generation(nθ, R)
