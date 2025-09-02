using XLSX, DataFrames
XLSX.openxlsx("./results_T12_low-beta.xlsx", mode="rw") do results
    # summary
    sheet = results[1]
    # # design costs
    sheet["B$(config+2)"] = cx[1:vars_des+vars_des_bin]'value.(x)[1:vars_des+vars_des_bin]
    # # operating costs
    sheet["C$(config+2)"] = cx[nx]*value.(x)[nx]
    # # revenue from IL
    sheet["D$(config+2)"] = (365/no_of_days)*α_IL'value.(x)[vars_des+vars_des_bin+1:vars_des+vars_des_bin+vars_op_IL]
    # # solve time
    sheet["H$(config+2)"] = solve_time(reform_simple)
    # # optimality gap (%)
    sheet["J$(config+2)"] = relative_gap(reform_simple)*100
    # # objective
    sheet["L$(config+2)"] = objective_value.(reform_simple)

    # Decision variables
    # # tank capacities
    sheet = results[config+2]
    sheet["A3:A$(2+size(materials[config])[1])"] = reshape(tank_capacities[1], (size(materials[config])[1], 1))
    # # compressor capacities
    sheet["B3:B$(2+size(processes[config])[1])"] = reshape(compressor_capacities[1], (size(processes[config])[1], 1))
    # # flexibility parameters
    sheet["C3:C$(2+T)"] = reshape(value.(y), (T, 1))
    # # Interruptible load
    sheet["D3:D$(2+T)"] = reshape(IL, (T, 1))
    # # Electricity
    sheet["E3:E$(2+T)"] = reshape(Electricity[1]+Electricity[2], (T, 1))

    # # operating decisions
    sheet["G3:G$(2+T)"] = reshape(prod_nominal[1, 1, 1], (T, 1))
    sheet["H3:H$(2+T)"] = reshape(prod_nominal[1, 2, 2], (T, 1))
    # # # if k <= 4
    if config <= 4
        # sheet["I3:I$(2+T)"] = reshape([Flowrate_recourse[1, 1, t] for t in 1:T], (T, 1))
        # sheet["J3:J$(2+T)"] = reshape([Flowrate_recourse[2, 2, t] for t in 1:T], (T, 1))
        sheet["L3:L$(2+T)"] = reshape(Inventory[1], (T, 1))
        sheet["M3:M$(2+T)"] = reshape(Inventory[2], (T, 1))
        sheet["N3:N$(2+T)"] = reshape(Inventory[3], (T, 1))
        # sheet["O3:O$(2+T)"] = reshape(Inventory_recourse[1], (T, 1))
        # sheet["P3:P$(2+T)"] = reshape(Inventory_recourse[2], (T, 1))
        # sheet["Q3:Q$(2+T)"] = reshape(Inventory_recourse[3], (T, 1))
    else
        sheet["I3:I$(2+T)"] = reshape(prod_nominal[1, 3, 3], (T, 1))
        # sheet["J3:K$(2+T)"] = reshape([Flowrate_recourse[1, 1, t] for t in 1:T], (T, 1))
        # sheet["K3:K$(2+T)"] = reshape([Flowrate_recourse[2, 2, t] for t in 1:T], (T, 1))
        # sheet["L3:L$(2+T)"] = reshape([Flowrate_recourse[3, 3, t] for t in 1:T], (T, 1))
        sheet["N3:N$(2+T)"] = reshape(Inventory[1], (T, 1))
        sheet["O3:O$(2+T)"] = reshape(Inventory[2], (T, 1))
        sheet["P3:P$(2+T)"] = reshape(Inventory[3], (T, 1))
        sheet["Q3:Q$(2+T)"] = reshape(Inventory[4], (T, 1))
        # sheet["R3:R$(2+T)"] = reshape(Inventory_recourse[1], (T, 1))
        # sheet["S3:S$(2+T)"] = reshape(Inventory_recourse[2], (T, 1))
        # sheet["T3:T$(2+T)"] = reshape(Inventory_recourse[3], (T, 1))
        # sheet["U3:U$(2+T)"] = reshape(Inventory_recourse[4], (T, 1))
    end
end

XLSX.openxlsx("./results_T12_high-beta.xlsx", mode="rw") do results
    sheet = results[1]
    # # design costs
    sheet["B$(config+2)"] = cx[1:vars_des+vars_des_bin]'value.(x)[1:vars_des+vars_des_bin]
    # # operating costs
    sheet["C$(config+2)"] = cx[nx]*value.(x)[nx]
    # # revenue from IL
    sheet["D$(config+2)"] = (365/no_of_days)*α_IL'value.(x)[vars_des+vars_des_bin+1:vars_des+vars_des_bin+vars_op_IL]
    # # solve time
    sheet["H$(config+2)"] = solve_time(reform_simple)
    # # optimality gap (%)
    sheet["J$(config+2)"] = relative_gap(reform_simple)*100
    # # objective value
    sheet["L$(config+2)"] = objective_value.(reform_simple)
end