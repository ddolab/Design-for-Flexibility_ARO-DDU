using XLSX, SparseArrays
xf = XLSX.readxlsx("./CS_5_data_process.xlsx")
xf2 = XLSX.readxlsx("./CS_5_data_ercot_2023.xlsx")

prices = "Scheduling horizon 1"
α_E_24 = xf2[prices]["D$(2+24*0):D$(1+24*4)"] # $/MWh
α_IL_24 = xf2[prices]["E$(2+24*0):E$(1+24*4)"]

############################
no_of_days = 4
length_of_day = 12
############################
T = no_of_days * length_of_day

config = 1
β = 1e4 # weight on flexibility value

Γ0 = zeros(no_of_days, length_of_day)
for s = 1:no_of_days, t = 1:length_of_day
    Γ0[s, t] = 1
end

α_E = zeros(T, 1)
α_IL = zeros(T, 1)
# for t = 1:T
#     α_E[t] = α_E_24[t]
#     α_IL[t] = α_IL_24[t]
# end
for t = 1:T
    α_E[t] = (α_E_24[2*t-1] + α_E_24[2*t])/2
    α_IL[t] = (α_IL_24[2*t-1] + α_IL_24[2*t])/2
end
# for t = 1:T
#     α_E[t] = (α_E_24[4*t-3] + α_E_24[4*t-2] + α_E_24[4*t-1] + α_E_24[4*t])/4
#     α_IL[t] = (α_IL_24[4*t-3] + α_IL_24[4*t-2] + α_IL_24[4*t-1] + α_IL_24[4*t])/4
# end

# compressor train system
combs = 1:1 # all possible combinations of compressor and tank positions

materials = Dict(k => [] for k in combs) # storage tanks
processes = Dict(k => [] for k in combs) # compressors for each combination of positions
for k = 1:4
    materials[k] = 1:3
    processes[k] = 1:2
end
for k = 5:10
    materials[k] = 1:4
    processes[k] = 1:3
end
if config <= 4
    k = 1
    materials[k] = 1:3
    processes[k] = 1:2
else
    k = 1
    materials[k] = 1:4
    processes[k] = 1:3
end

Ihat = Dict((k, j) => [] for k in combs for j in materials[k])
Ibar = Dict((k, j) => [] for k in combs for j in materials[k])
# for k = 1:4
#     Ihat[k, 1] = []
#     Ibar[k, 1] = [1]
#     Ihat[k, 2] = [1]
#     Ibar[k, 2] = [2]
#     Ihat[k, 3] = [2]
#     Ibar[k, 3] = []
# end
# for k = 5:10
#     Ihat[k, 1] = []
#     Ibar[k, 1] = [1]
#     Ihat[k, 2] = [1]
#     Ibar[k, 2] = [2]
#     Ihat[k, 3] = [2]
#     Ibar[k, 3] = [3]
#     Ihat[k, 4] = [3]
#     Ibar[k, 4] = []
# end
if config <= 4
    k = 1
    Ihat[k, 1] = []
    Ibar[k, 1] = [1]
    Ihat[k, 2] = [1]
    Ibar[k, 2] = [2]
    Ihat[k, 3] = [2]
    Ibar[k, 3] = []
else
    k = 1
    Ihat[k, 1] = []
    Ibar[k, 1] = [1]
    Ihat[k, 2] = [1]
    Ibar[k, 2] = [2]
    Ihat[k, 3] = [2]
    Ibar[k, 3] = [3]
    Ihat[k, 4] = [3]
    Ibar[k, 4] = []
end

J_ki = Dict((k, i) => [] for k in combs for i in processes[k])
# for k in combs
#     J_ki[k, 1] = 1:2
#     J_ki[k, 2] = 2:3
# end
# for k = 5:10
#     J_ki[k, 3] = 3:4
# end
if config <= 4
    k = 1
    J_ki[k, 1] = 1:2
    J_ki[k, 2] = 2:3
else
    k = 1
    J_ki[k, 1] = 1:2
    J_ki[k, 2] = 2:3
    J_ki[k, 3] = 3:4
end

F_ki = Dict((k, i) => [1, 2] for k in combs for i in processes[k])

coeff_a = Dict(
    (k, i, j, f) => 0.0 for k in combs for i in processes[k] for j in materials[k] for
    f in F_ki[k, i]
)
coeff_b = Dict((k, i, f) => 0.0 for k in combs for i in processes[k] for f in F_ki[k, i])
for k in combs, i in processes[k]
    coeff_a[k, i, i, 1] = 1
    coeff_a[k, i, i+1, 1] = -1

    coeff_a[k, i, i, 2] = -1
    coeff_a[k, i, i+1, 2] = 1
end

Qini = Dict((k, j) => 0.0 for k in combs for j in materials[k])
Qmin = Dict((k, j) => 0.0 for k in combs for j in materials[k]) # tonnes
Qmax = Dict((k, j) => 0.0 for k in combs for j in materials[k]) # tonnes
tank_fixed_cost = Dict((k, j) => 0.0 for k in combs for j in materials[k]) # $
tank_var_cost = Dict((k, j) => 0.0 for k in combs for j in materials[k]) # $/tonne
# Storage tank 1
# for k = 1:4
#     Qini[k, 1] = xf["Scheduling parameters"]["B$(k+12)"]
#     Qmin[k, 1] = xf["Design parameters"]["D$(k+1)"]
#     Qmax[k, 1] = xf["Design parameters"]["E$(k+1)"]
#     tank_fixed_cost[k, 1] = xf["Design parameters"]["D$(k+12)"]
#     tank_var_cost[k, 1] = xf["Design parameters"]["E$(k+12)"]
# end
# for k = 5:10
#     Qini[k, 2] = xf["Scheduling parameters"]["C$(k+12)"]
#     Qmin[k, 2] = xf["Design parameters"]["F$(k+1)"]
#     Qmax[k, 2] = xf["Design parameters"]["G$(k+1)"]
#     tank_fixed_cost[k, 2] = xf["Design parameters"]["F$(k+12)"]
#     tank_var_cost[k, 2] = xf["Design parameters"]["G$(k+12)"]
# end
if config <= 4
    k = 1
    Qini[k, 1] = xf["Scheduling parameters"]["B$(config+12)"]
    Qmin[k, 1] = xf["Design parameters"]["D$(config+1)"]
    Qmax[k, 1] = xf["Design parameters"]["E$(config+1)"]
    tank_fixed_cost[k, 1] = xf["Design parameters"]["D$(config+12)"]
    tank_var_cost[k, 1] = xf["Design parameters"]["E$(config+12)"]
else
    k = 1
    Qini[k, 2] = xf["Scheduling parameters"]["C$(config+12)"]
    Qmin[k, 2] = xf["Design parameters"]["F$(config+1)"]
    Qmax[k, 2] = xf["Design parameters"]["G$(config+1)"]
    tank_fixed_cost[k, 2] = xf["Design parameters"]["F$(config+12)"]
    tank_var_cost[k, 2] = xf["Design parameters"]["G$(config+12)"]
end
# Storage tank 2
# for k = 1:4
#     Qini[k, 2] = xf["Scheduling parameters"]["C$(k+12)"]
#     Qmin[k, 2] = xf["Design parameters"]["F$(k+1)"]
#     Qmax[k, 2] = xf["Design parameters"]["G$(k+1)"]
#     tank_fixed_cost[k, 2] = xf["Design parameters"]["F$(k+12)"]
#     tank_var_cost[k, 2] = xf["Design parameters"]["G$(k+12)"]
# end
# for k = 5:10
#     Qini[k, 3] = xf["Scheduling parameters"]["D$(k+12)"]
#     Qmin[k, 3] = xf["Design parameters"]["H$(k+1)"]
#     Qmax[k, 3] = xf["Design parameters"]["I$(k+1)"]
#     tank_fixed_cost[k, 3] = xf["Design parameters"]["H$(k+12)"]
#     tank_var_cost[k, 3] = xf["Design parameters"]["I$(k+12)"]
# end
if config <= 4
    k = 1
    Qini[k, 2] = xf["Scheduling parameters"]["C$(config+12)"]
    Qmin[k, 2] = xf["Design parameters"]["F$(config+1)"]
    Qmax[k, 2] = xf["Design parameters"]["G$(config+1)"]
    tank_fixed_cost[k, 2] = xf["Design parameters"]["F$(config+12)"]
    tank_var_cost[k, 2] = xf["Design parameters"]["G$(config+12)"]
else
    k = 1
    Qini[k, 3] = xf["Scheduling parameters"]["D$(config+12)"]
    Qmin[k, 3] = xf["Design parameters"]["H$(config+1)"]
    Qmax[k, 3] = xf["Design parameters"]["I$(config+1)"]
    tank_fixed_cost[k, 3] = xf["Design parameters"]["H$(config+12)"]
    tank_var_cost[k, 3] = xf["Design parameters"]["I$(config+12)"]
end

Pmin = Dict((k, i) => 0.0 for k in combs for i in processes[k]) # $/h
Pmax = Dict((k, i) => 0.0 for k in combs for i in processes[k]) # $/h
compressor_fixed_cost = Dict((k, i) => 0.0 for k in combs for i in processes[k]) # $
compressor_var_cost = Dict((k, i) => 0.0 for k in combs for i in processes[k]) # $/tonne
# # Compressor 1
# for k in combs
#     Pmin[k, 1] = xf["Design parameters"]["L$(k+1)"]
#     Pmax[k, 1] = xf["Design parameters"]["M$(k+1)"]
#     compressor_fixed_cost[k, 1] = xf["Design parameters"]["L$(k+12)"]
#     compressor_var_cost[k, 1] = xf["Design parameters"]["M$(k+12)"]
# end
# # Compressor 2
# for k in combs
#     Pmin[k, 2] = xf["Design parameters"]["N$(k+1)"]
#     Pmax[k, 2] = xf["Design parameters"]["O$(k+1)"]
#     compressor_fixed_cost[k, 2] = xf["Design parameters"]["N$(k+12)"]
#     compressor_var_cost[k, 2] = xf["Design parameters"]["O$(k+12)"]
# end
# # Compressor 3 - only exists in combinations 5-10
# for k = 5:10
#     Pmin[k, 3] = xf["Design parameters"]["P$(k+1)"]
#     Pmax[k, 3] = xf["Design parameters"]["Q$(k+1)"]
#     compressor_fixed_cost[k, 3] = xf["Design parameters"]["P$(k+12)"]
#     compressor_var_cost[k, 3] = xf["Design parameters"]["Q$(k+12)"]
# end
if config <= 4
    k = 1
    Pmin[k, 1] = xf["Design parameters"]["L$(config+1)"]
    Pmax[k, 1] = xf["Design parameters"]["M$(config+1)"]
    compressor_fixed_cost[k, 1] = xf["Design parameters"]["L$(config+12)"]
    compressor_var_cost[k, 1] = xf["Design parameters"]["M$(config+12)"]
    Pmin[k, 2] = xf["Design parameters"]["N$(config+1)"]
    Pmax[k, 2] = xf["Design parameters"]["O$(config+1)"]
    compressor_fixed_cost[k, 2] = xf["Design parameters"]["N$(config+12)"]
    compressor_var_cost[k, 2] = xf["Design parameters"]["O$(config+12)"]
else
    k = 1
    Pmin[k, 1] = xf["Design parameters"]["L$(config+1)"]
    Pmax[k, 1] = xf["Design parameters"]["M$(config+1)"]
    compressor_fixed_cost[k, 1] = xf["Design parameters"]["L$(config+12)"]
    compressor_var_cost[k, 1] = xf["Design parameters"]["M$(config+12)"]
    Pmin[k, 2] = xf["Design parameters"]["N$(config+1)"]
    Pmax[k, 2] = xf["Design parameters"]["O$(config+1)"]
    compressor_fixed_cost[k, 2] = xf["Design parameters"]["N$(config+12)"]
    compressor_var_cost[k, 2] = xf["Design parameters"]["O$(config+12)"]
    Pmin[k, 3] = xf["Design parameters"]["P$(config+1)"]
    Pmax[k, 3] = xf["Design parameters"]["Q$(config+1)"]
    compressor_fixed_cost[k, 3] = xf["Design parameters"]["P$(config+12)"]
    compressor_var_cost[k, 3] = xf["Design parameters"]["Q$(config+12)"]
end


# MWh
ILmin = zeros(T)
ILmax = 500 * ones(T)

# MWh
δ = Dict((k, i) => 0.0 for k in combs for i in processes[k])
γ = Dict((k, i, j) => 0.0 for k in combs for i in processes[k] for j in materials[k])
# # compressors 1 and 2
# for k in combs
#     δ[k, 1] = xf["Scheduling parameters"]["B$(k+1)"]
#     γ[k, 1, 1] = xf["Scheduling parameters"]["C$(k+1)"]
#     δ[k, 2] = xf["Scheduling parameters"]["D$(k+1)"]
#     γ[k, 2, 2] = xf["Scheduling parameters"]["E$(k+1)"]
# end
# # compressor 3
# for k = 5:10
#     δ[k, 3] = xf["Scheduling parameters"]["F$(k+1)"]
#     γ[k, 3, 3] = xf["Scheduling parameters"]["G$(k+1)"]
# end
if config <= 4
    k = 1
    δ[k, 1] = xf["Scheduling parameters"]["B$(config+1)"]
    γ[k, 1, 1] = xf["Scheduling parameters"]["C$(config+1)"]
    δ[k, 2] = xf["Scheduling parameters"]["D$(config+1)"]
    γ[k, 2, 2] = xf["Scheduling parameters"]["E$(config+1)"]
else
    k = 1
    δ[k, 1] = xf["Scheduling parameters"]["B$(config+1)"]
    γ[k, 1, 1] = xf["Scheduling parameters"]["C$(config+1)"]
    δ[k, 2] = xf["Scheduling parameters"]["D$(config+1)"]
    γ[k, 2, 2] = xf["Scheduling parameters"]["E$(config+1)"]
    δ[k, 3] = xf["Scheduling parameters"]["F$(config+1)"]
    γ[k, 3, 3] = xf["Scheduling parameters"]["G$(config+1)"]
end

Demand = Dict((k, j, t) => 0.0 for k in combs for j in materials[k] for t = 1:T)
for k in combs, t = 1:T
    Demand[k, 1, t] = -xf["Stream data"]["B15"]
end
for k in combs, t = xf["Stream data"]["B16"]:xf["Stream data"]["B16"]:T
    Demand[k, materials[k][end], t] = xf["Stream data"]["B16"] * xf["Stream data"]["B15"]
end


big_M = sum(sum(Demand[k, materials[k][end], t] for t = 1:length_of_day) for k in combs)

# variables
# design variables
vars_des =
    sum(size(materials[k])[1] for k in combs) + sum(size(processes[k])[1] for k in combs) # Q^{size}_kj, P^{size}_ki
vars_des_bin = size(combs)[1] # y_k
vars_flex = T # \Gamma_st
# operating variables
vars_op_IL = T # IL_st
vars_op_IL_bin = T # z_st
vars_op_flo_nominal = sum(size(processes[k])[1] * size(materials[k])[1] for k in combs) * T # ̄P_{ijstk}
vars_op_flo_recourse =
    sum(size(processes[k])[1] * size(materials[k])[1] for k in combs) *
    sum(t - length_of_day * Int(floor((t - 1) / length_of_day)) for t = 1:T) # p_{ijstt'k}

# constraints
# design constraints
cons_des = 2 * vars_des + 2 # lower and upper limts on all design variables; enforcing one combination
cons_flex = 2 * vars_flex + no_of_days * (length_of_day-1) #  upper and lower limits on risk measures
# operating constraints
cons_op_flo = 2 * vars_op_flo_nominal # limits on flow rates
cons_op_inv = 2 * sum(size(materials[k])[1] for k in combs) * T # limits on inventory/mass balance
cons_op_LR = T # load reduction constraints
cons_op_IL = 2 * T # limits on IL that can be provided
cons_op_pro = T * sum(sum(size(F_ki[k, i])[1] for i in processes[k]) for k in combs) # feasible operating regions
cons_op_limits = 2 * vars_op_flo_nominal + 2 * vars_op_flo_recourse # P_{ijstk}, p_{ijstt'k} >= 0

####### converting to the general model ##########
# minimize     c'x
# subject to   a_n'x + ξ'̄A_n x + d_n'y + ξ'̄D_ny ≤ b_n + ξ'̄b_n ∀ n \in N, ξ \in Ξ(y)
#              ̃Ax + ̃Dy ≤ ̃b
# with Ξ(y) = {ξ: Wξ ≤ v + Uy}

nx =
    vars_des +
    vars_des_bin +
    vars_op_IL +
    vars_op_IL_bin +
    vars_op_flo_nominal +
    vars_op_flo_recourse + 1
ny = vars_flex
nξ = vars_flex

nxcons = cons_des + cons_flex + cons_op_IL + cons_op_limits
ncons = cons_op_flo + cons_op_inv + cons_op_LR + cons_op_pro + 1

# objective function = cx'x + cy'y
cx = spzeros(nx)
cy = spzeros(ny)

# constraints that do not have uncertain parameters
# Atilde x + Dtilde y ≤ btilde
Atilde = spzeros(nxcons, nx)
Dtilde = spzeros(nxcons, ny)
btilde = spzeros(nxcons)

# constraints that have uncertain parameters
# a_n'x + ξ'̄A_n x + d_n'y + ξ'̄D_ny ≤ b_n + ξ'̄b_n
a = Dict(n => spzeros(nx) for n = 1:ncons)
Abar = Dict(n => spzeros(nξ, nx) for n = 1:ncons)
d = Dict(n => spzeros(ny) for n = 1:ncons)
Dbar = Dict(n => spzeros(nξ, ny) for n = 1:ncons)
b = Dict(n => 0.0 for n = 1:ncons)
bbar = Dict(n => spzeros(nξ) for n = 1:ncons)


# Objective function
for k in combs
    # variable design costs
    for j in materials[k]
        cx[sum(size(materials[kk])[1] for kk = 1:(k-1); init = 0)+j] = tank_var_cost[k, j]
    end
    for i in processes[k]
        cx[sum(size(materials[kk])[1] for kk in combs)+sum(
            size(processes[kk])[1] for kk = 1:(k-1);
            init = 0,
        )+i] = compressor_var_cost[k, i]
    end
    # fixed design costs
    cx[vars_des+k] =
        sum(tank_fixed_cost[k, j] for j in materials[k]) +
        sum(compressor_fixed_cost[k, i] for i in processes[k])
end
# epigraph
cx[nx] = 365 / no_of_days
# value of flexibility
cy = -β * α_IL[1:T, 1]


# Constraints
# Limits on design variables
for k in combs, j in materials[k]
    idx = sum(size(materials[kk])[1] for kk = 1:(k-1); init = 0)+j
    Atilde[idx, idx] = -1
    Atilde[idx, vars_des+k] = Qmin[k, j]

    Atilde[vars_des+idx, idx] = 1
    Atilde[vars_des+idx, vars_des+k] = -Qmax[k, j]
end
for k in combs, i in processes[k]
    idx = sum(size(materials[kk])[1] for kk in combs)+sum(size(processes[kk])[1] for kk = 1:(k-1); init = 0)+i
    Atilde[idx, idx] = -1
    Atilde[idx, vars_des+k] = Pmin[k, i]

    Atilde[vars_des+idx, idx] = 1
    Atilde[vars_des+idx, vars_des+k] = -Pmax[k, i]
end
# Enforcing one combination only
for k in combs
    Atilde[2*vars_des+1, vars_des+k] = 1
    Atilde[2*vars_des+2, vars_des+k] = -1
end
btilde[2*vars_des+1] = 1
btilde[2*vars_des+2] = -1

# Flexibility parameter constraints
# limits on \Gamma_st
for s in 1:no_of_days, t in 1:length_of_day
    idx = (s-1)*length_of_day+t
    Dtilde[cons_des + idx, idx] = -1
    btilde[cons_des + idx] = -Γ0[s, t]

    Dtilde[cons_des + T + idx, idx] = 1
    btilde[cons_des + T + idx] = t
end
# \Gamma_{s, t-1} <= \Gamma_st
for s in 1:no_of_days, t in 2:length_of_day
    idx = (s-1)*(length_of_day-1)+t
    idx2 = (s-1)*(length_of_day)+t
    Dtilde[cons_des + 2*T + idx - 1, idx2] = -1
    Dtilde[cons_des + 2*T + idx - 1, idx2 - 1] = 1
    println(idx)
end

# Constraints WITHOUT uncertain parameters
# limits on interruptible load that can be provided
for t in 1:T
    Atilde[cons_des + cons_flex + t, vars_des + vars_des_bin + t] = -1
    Atilde[cons_des + cons_flex + t, vars_des + vars_des_bin + vars_op_IL + t] = ILmin[t]

    Atilde[cons_des + cons_flex + T + t, vars_des + vars_des_bin + t] = 1
    Atilde[cons_des + cons_flex + T + t, vars_des + vars_des_bin + vars_op_IL + t] = -ILmax[t]
end

# # 0 <= P_{ijstk}, p_{ijstt'k} <= big_M
for k in combs, i in processes[k], j in materials[k], t in 1:T
    idx = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*T + t
    Atilde[cons_des + cons_flex + cons_op_IL + idx, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + idx] = -1

    Atilde[cons_des + cons_flex + cons_op_IL + vars_op_flo_nominal + idx, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + idx] = 1
    Atilde[cons_des + cons_flex + cons_op_IL + vars_op_flo_nominal + idx, vars_des + k] = -2*Pmax[k, i]
end
for k in combs, i in processes[k], j in materials[k], t in 1:T, tt in 1:t-length_of_day*Int(floor((t-1)/length_of_day))
    idx = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:T; init = 0) + sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:(t-1); init = 0) + tt
    Atilde[cons_des + cons_flex + cons_op_IL + 2*vars_op_flo_nominal + idx, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx] = -1
    Atilde[cons_des + cons_flex + cons_op_IL + 2*vars_op_flo_nominal + idx, vars_des + k] = -big_M
    Atilde[cons_des + cons_flex + cons_op_IL + 2*vars_op_flo_nominal + vars_op_flo_recourse + idx, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx] = 1
    Atilde[cons_des + cons_flex + cons_op_IL + 2*vars_op_flo_nominal + vars_op_flo_recourse + idx, vars_des + k] = -big_M
end


# Constraints WITH uncertain parameters
# limits on flow rates
for k in combs, i in processes[k], j in materials[k], t in 1:T
    idx = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*T + t
    a[idx][vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + idx] = -1 # lower limit
    a[vars_op_flo_nominal + idx][vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + idx] = 1 # upper limit
    for tt in 1:t-length_of_day*Int(floor((t-1)/length_of_day))
        idx2 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:T; init = 0) + sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:(t-1); init = 0) + tt
        Abar[idx][length_of_day*Int(floor((t-1)/length_of_day))+tt, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx2] = -1
        Abar[vars_op_flo_nominal + idx][length_of_day*Int(floor((t-1)/length_of_day))+tt, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx2] = 1
    end
end
for k in combs, i in processes[k], j in J_ki[k, i], t in 1:T
    idx = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*T + t
    a[idx][sum(size(materials[kk])[1] for kk in combs)+sum(size(processes[kk])[1] for kk = 1:(k-1); init = 0)+i] = (24/length_of_day)*0.40
    a[vars_op_flo_nominal + idx][sum(size(materials[kk])[1] for kk in combs)+sum(size(processes[kk])[1] for kk = 1:(k-1); init = 0)+i] = -(24/length_of_day)*1
end

# limits on inventory
# >= 0
for k in combs, j in materials[k], t in 1:T
    idx = sum(size(materials[kk])[1] for kk in 1:(k-1); init = 0)*T + (j-1)*T + t
    a[cons_op_flo + idx][sum(size(materials[kk])[1] for kk = 1:(k-1); init = 0)+j] = 0.0
    b[cons_op_flo + idx] = Qini[k, j] 
    a[cons_op_flo + idx][vars_des + k] = sum(Demand[k, j, tt] for tt in 1:t)
    for i in Ihat[k, j], tt in 1:t
        idx2 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*T + tt
        a[cons_op_flo + idx][vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + idx2] = -1
        for ttt in 1:tt-length_of_day*Int(floor((tt-1)/length_of_day))
            idx3 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:T; init = 0) + sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:(tt-1); init = 0) + ttt
            Abar[cons_op_flo + idx][length_of_day*Int(floor((tt-1)/length_of_day))+ttt, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx3] = -1
        end
    end
    for i in Ibar[k, j], tt in 1:t
        idx2 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*T + tt
        a[cons_op_flo + idx][vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + idx2] = 1
        for ttt in 1:tt-length_of_day*Int(floor((tt-1)/length_of_day))
            idx3 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:T; init = 0) + sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:(tt-1); init = 0) + ttt
            Abar[cons_op_flo + idx][length_of_day*Int(floor((tt-1)/length_of_day))+ttt, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx3] = 1
        end
    end
end

# <= Qsize
for k in combs, j in materials[k], t in 1:T
    idx = sum(size(materials[kk])[1] for kk in combs) * T + sum(size(materials[kk])[1] for kk in 1:(k-1); init = 0)*T + (j-1)*T + t
    a[cons_op_flo + idx][sum(size(materials[kk])[1] for kk = 1:(k-1); init = 0)+j] = -1.0
    b[cons_op_flo + idx] = -Qini[k, j]
    a[cons_op_flo + idx][vars_des + k] = -sum(Demand[k, j, tt] for tt in 1:t)
    for i in Ihat[k, j], tt in 1:t
        idx2 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*T + tt
        a[cons_op_flo + idx][vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + idx2] = 1
        for ttt in 1:tt-length_of_day*Int(floor((tt-1)/length_of_day))
            idx3 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:T; init = 0) + sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:(tt-1); init = 0) + ttt
            Abar[cons_op_flo + idx][length_of_day*Int(floor((tt-1)/length_of_day))+ttt, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx3] = 1
        end
    end
    for i in Ibar[k, j], tt in 1:t
        idx2 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*T + tt
        a[cons_op_flo + idx][vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + idx2] = -1
        for ttt in 1:tt-length_of_day*Int(floor((tt-1)/length_of_day))
            idx3 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:T; init = 0) + sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:(tt-1); init = 0) + ttt
            Abar[cons_op_flo + idx][length_of_day*Int(floor((tt-1)/length_of_day))+ttt, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx3] = -1
        end
    end
end

for k in combs, t in 1:T # modification for the last stream of CO2
    j = materials[k][end]
    idx = sum(size(materials[kk])[1] for kk in combs) * T + sum(size(materials[kk])[1] for kk in 1:(k-1); init = 0)*T + (j-1)*T + t
    b[cons_op_flo + idx] = -Qini[k, j] + big_M
end

# load reduction constraints
for t in 1:T
    Abar[cons_op_flo + cons_op_inv + t][t, vars_des + vars_des_bin + t] = 1
    a[cons_op_flo + cons_op_inv + t][vars_des + vars_des_bin + vars_op_IL + t] = big_M
    b[cons_op_flo + cons_op_inv + t] = big_M
end
for k in combs, i in processes[k], j in materials[k], t in 1:T, tt = 1:t-length_of_day*Int(floor((t-1)/length_of_day))
    idx = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:T; init = 0) + sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:(t-1); init = 0) + tt
    Abar[cons_op_flo + cons_op_inv + t][length_of_day*Int(floor((t-1)/length_of_day))+tt, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx] = γ[k, i, j]
end

# feasible operating regions
for k in combs, i in processes[k], f in F_ki[k, i], j in J_ki[k, i], t in 1:T
    idx = sum(sum(size(F_ki[kk, ii])[1] for ii in processes[kk]) for kk in 1:(k-1); init = 0)*T + sum(size(F_ki[k, ii])[1] for ii in 1:(i-1); init=0)*T + (f-1)*T + t
    idx2 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*T + t
    a[cons_op_flo + cons_op_inv + cons_op_LR + idx][vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + idx2] = coeff_a[k, i, j, f]
    for tt in 1:t-length_of_day*Int(floor((t-1)/length_of_day))
        idx3 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:T; init = 0) + sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:(t-1); init = 0) + tt
        Abar[cons_op_flo + cons_op_inv + cons_op_LR + idx][length_of_day*Int(floor((t-1)/length_of_day))+tt, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx3] = coeff_a[k, i, j, f]
    end
    b[cons_op_flo + cons_op_inv + cons_op_LR + idx] = coeff_b[k, i, f]
end

# scheduling costs/ epigraph constraints
a[ncons][nx] = -1 # epigraph
for k in combs
    a[ncons][vars_des + k] = sum(α_E[t]*sum(δ[k, i] for i in processes[k]) for t in 1:T)
    for i in processes[k], j in materials[k], t in 1:T
        idx = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*T + t
        a[ncons][vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + idx] = α_E[t] * γ[k, i, j]
        for tt in 1:t-length_of_day*Int(floor((t-1)/length_of_day))
            idx2 = (sum(size(processes[kk])[1]*size(materials[kk])[1] for kk in 1:(k-1); init = 0) + (i-1)*size(materials[k])[1] + (j-1))*sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:T; init = 0) + sum(st-length_of_day*Int(floor((st-1)/length_of_day)) for st = 1:(t-1); init = 0) + tt
            Abar[ncons][length_of_day*Int(floor((t-1)/length_of_day))+tt, vars_des + vars_des_bin + vars_op_IL + vars_op_IL_bin + vars_op_flo_nominal + idx2] = α_E[t] * γ[k, i, j]
        end
    end
end
for t in 1:T
    a[ncons][vars_des + vars_des_bin + t] = -α_IL[t] # α^IL_t IL_t
end


# Uncertainty set
W = spzeros(3 * nξ, nξ)
v = spzeros(3 * nξ)
U = spzeros(3 * nξ, ny)

for t = 1:T
    W[t, t] = -1

    W[T+t, t] = 1
    v[T+t] = 1
end

for s in 1:no_of_days, t in 1:length_of_day, tt in 1:t
    W[2*T+(s-1)*length_of_day+t, (s-1)*length_of_day+tt] = 1
end
for s in 1:no_of_days, t in 1:length_of_day
    U[2*T+(s-1)*length_of_day+t, (s-1)*length_of_day+t] = 1
    # v[2*T+(s-1)*length_of_day+t] = 1+floor((t-1)/6)
end