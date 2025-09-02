
config = 0

for k in 1:1
    global config = k
    println(config)
    println("Config")
    include("data.jl")
    include("reformulation.jl")
    include("solution.jl")
    include("results_high-beta.jl")
end