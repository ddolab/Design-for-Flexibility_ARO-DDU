using XLSX
XLSX.openxlsx("./Results/pareto_front_epsilon-2.xlsx", mode="rw") do results
    # grid info
    # sheet = results[2]
    # sheet["B2"] = Beta_d[1]
    # sheet["C2"] = Beta_d[2] - Beta_d[1]
    # sheet["D2"] = Beta_d[end]
    # sheet["B4"] = Beta_s[1]
    # sheet["C4"] = Beta_s[2] - Beta_s[1]
    # sheet["D4"] = Beta_s[end]

    # profit
    sheet = results[3]
    sheet["A1"] = Matrix(step2_profits)
    # sheet["A1"] = profit_pareto

    # flexibility parameters
    sheet = results[4]
    for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1]
        sheet["A$((i-1)*size(ϵs)[1] + j + 1)"] = [ϵd[i], ϵs[j]]
        sheet["C$((i-1)*size(ϵs)[1] + j + 1)"] = Vector(step2_params[i, j])
    end
    # for i in 1:size(Beta_d)[1], j in 1:size(Beta_s)[1]
    #     sheet["A$((i-1)*size(Beta_s)[1] + j + 1)"] = [Beta_d[i], Beta_s[j]]
    #     sheet["C$((i-1)*size(Beta_s)[1] + j + 1)"] = flex_params[i, j]
    # end

    # design choices
    sheet = results[5]
    for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1]
        sheet["A$((i-1)*size(ϵs)[1] + j + 1)"] = [ϵd[i], ϵs[j]]
        sheet["C$((i-1)*size(ϵs)[1] + j + 1)"] = Vector(step2_design[i, j])
    end
    # for i in 1:size(Beta_d)[1], j in 1:size(Beta_s)[1]
    #     sheet["A$((i-1)*size(Beta_s)[1] + j + 1)"] = [Beta_d[i], Beta_s[j]]
    #     sheet["C$((i-1)*size(Beta_s)[1] + j + 1)"] = design_params[i, j]
    # end

    # capacities
    sheet = results[6]
    for i in 1:size(ϵd)[1], j in 1:size(ϵs)[1]
        sheet["A$((i-1)*size(ϵs)[1] + j + 1)"] = [ϵd[i], ϵs[j]]
        sheet["C$((i-1)*size(ϵs)[1] + j + 1)"] = Vector(step2_capacities[i, j])
    end
    # for i in 1:size(Beta_d)[1], j in 1:size(Beta_s)[1]
    #     sheet["A$((i-1)*size(Beta_s)[1] + j + 1)"] = [Beta_d[i], Beta_s[j]]
    #     sheet["C$((i-1)*size(Beta_s)[1] + j + 1)"] = capacities[i, j]
    # end
end