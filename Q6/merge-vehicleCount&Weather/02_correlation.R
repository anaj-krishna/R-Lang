library(readr)

# =====================
# LOAD FILES
# =====================

berlin <- read_csv(
"/home/user/Desktop/Cylcle_R/Q6/berlin_final.csv"
)

munster <- read_csv(
"/home/user/Desktop/Cylcle_R/Q6/munster_final.csv"
)



# =====================
# BERLIN
# =====================

print("Berlin")

print("Temp correlation")
print(cor(berlin$Bikes, berlin$Temp))

print("Rain correlation")
print(cor(berlin$Bikes, berlin$Rain))



# =====================
# MUNSTER
# =====================

print("Munster")

print("Temp correlation")
print(cor(munster$Bikes, munster$Temp))

print("Rain correlation")
print(cor(munster$Bikes, munster$Rain))


# =====================
# OUTPUT FROM TERMINAL
# =====================
# [1] "Berlin"
# [1] "Temp correlation"
# [1] 0.5869747
# [1] "Rain correlation"
# [1] -0.131242
# [1] "Munster"
# [1] "Temp correlation"
# [1] 0.256544
# [1] "Rain correlation"
# [1] -0.1193678
