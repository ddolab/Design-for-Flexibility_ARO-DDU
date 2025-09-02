using XLSX, DataFrames
XLSX.openxlsx("./results_T12_high-beta.xlsx", mode="rw") do results
    # summary
    sheet = results[1]
    # # design costs
    sheet["E$(config+2)"] = cx[1:vars_des+vars_des_bin]'value.(x)[1:vars_des+vars_des_bin]
    # # operating costs
    sheet["F$(config+2)"] = cx[nx]*value.(x)[nx]
    # # revenue from IL
    sheet["G$(config+2)"] = (365/no_of_days)*α_IL'value.(x)[vars_des+vars_des_bin+1:vars_des+vars_des_bin+vars_op_IL]
    # # solve time
    sheet["I$(config+2)"] = solve_time(reform_simple)
    # # optimality gap (%)
    sheet["K$(config+2)"] = relative_gap(reform_simple)*100
    # # objective value
    sheet["M$(config+2)"] = objective_value.(reform_simple)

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

    # sheet["A3"] = (size(materials)[1]-1)
    # for i in 1:(size(materials)[1]-1)
    #     sheet["B$(i+2)"] = Qmin[i, 1]
    #     sheet["C$(i+2)"] = Qmax[i, 1]
    #     sheet["D$(i+2)"] = xf["Data-Design"]["D2:D3"][i,1]
    #     sheet["E$(i+2)"] = tank_cost[i, 1]
    #     sheet["F$(i+2)"] = xf["Data-Scheduling"]["A2:A3"][i,1]
    #     sheet["G$(i+2)"] = xf["Data-Scheduling"]["B2:B3"][i,1]
    # end

    # # compressor data
    # sheet["A11"] = size(processes)[1]
    # for i in 1:size(processes)[1]
    #     sheet["B$(10+i)"] = Pmin[i, 1]
    #     sheet["C$(10+i)"] = Pmax[i, 1]
    #     sheet["D$(10+i)"] = xf["Data-Design"]["K2:K3"][i, 1]
    #     sheet["E$(10+i)"] = compressor_cost[i, 1]
    #     sheet["F$(10+i)"] = δ[i]
    #     sheet["G$(10+i)"] = γ[i, i]
    # end

    # # flowrates
    # sheet["A19"] = -Demand[1, 1]
    # sheet["B19"] = xf["Data-Scheduling"]["B12"]
    # for i in 1:(size(materials)[1]-1)
    #     sheet["D$(18+i)"] = Qini[i]
    # end
    # sheet["A22"] = β
    # # sheet["B22"] = xf["Data-Scheduling"]["B17"]
    # # sheet["C22"] = xf["Data-Scheduling"]["C17"]

    # # Price data
    # for i in 1:no_of_days
    #     sheet["I$((i-1)*length_of_day+3)"] = i
    #     for t in 1:length_of_day
    #         sheet["J$((i-1)*length_of_day+t+2)"] = xf2[prices]["B$((i-1)*24+2)"]
    #         sheet["K$((i-1)*length_of_day+t+2)"] = 2*t-1
    #         sheet["L$((i-1)*length_of_day+t+2)"] = α_E[(i-1)*length_of_day+t, 1]
    #         sheet["M$((i-1)*length_of_day+t+2)"] = α_IL[(i-1)*length_of_day+t, 1]
    #     end
    # end

    # # results summary for reformulation
    # sheet = results[2]
    # sheet["B2"] = xf["Data-Design"]["D2"] + tank_capacity[1]*tank_cost[1]
    # sheet["B3"] = xf["Data-Design"]["D3"] + tank_capacity[2]*tank_cost[2]
    # sheet["B4"] = xf["Data-Design"]["K2"] + compressor_capacity[1]*compressor_cost[1]
    # sheet["B5"] = xf["Data-Design"]["K3"] + compressor_capacity[2]*compressor_cost[2]
    # sheet["B6"] = xf["Data-Design"]["D2"] + tank_capacity[1]*tank_cost[1] + xf["Data-Design"]["D3"] + tank_capacity[2]*tank_cost[2] + xf["Data-Design"]["K2"] + compressor_capacity[1]*compressor_cost[1] + xf["Data-Design"]["K3"] + compressor_capacity[2]*compressor_cost[2]
    # sheet["B7"] = value.(x)[nx]*365/4
    # sheet["B8"] = -value.(x)'Cy*value.(y)
    # # sheet["B8"] = -cy'value.(y)
    # sheet["B9"] = objective_value(reform_simple)
    # # sheet["B9"] = xf["Data-Design"]["D2"] + tank_capacity[1]*tank_cost[1] + xf["Data-Design"]["D3"] + tank_capacity[2]*tank_cost[2] + xf["Data-Design"]["K2"] + compressor_capacity[1]*compressor_cost[1] + xf["Data-Design"]["K3"] + compressor_capacity[2]*compressor_cost[2] + value.(x)[nx] - β_t*sum(α_IL[t]*value.(y)[t] for t in 1:T)
    # sheet["B10"] = solve_time(reform_simple)

end

XLSX.openxlsx("./results_T12_low-beta.xlsx", mode="rw") do results
    sheet = results[1]
    # # design costs
    sheet["E$(config+2)"] = cx[1:vars_des+vars_des_bin]'value.(x)[1:vars_des+vars_des_bin]
    # # operating costs
    sheet["F$(config+2)"] = cx[nx]*value.(x)[nx]
    # # revenue from IL
    sheet["G$(config+2)"] = (365/no_of_days)*α_IL'value.(x)[vars_des+vars_des_bin+1:vars_des+vars_des_bin+vars_op_IL]
    # # solve time
    sheet["I$(config+2)"] = solve_time(reform_simple)
    # # optimality gap (%)
    sheet["K$(config+2)"] = relative_gap(reform_simple)*100
    # # objective value
    sheet["M$(config+2)"] = objective_value.(reform_simple)
end