# ======================
# LIBRARIES
# ======================

install.packages(c("readr","ggplot2","dplyr"))

library(readr)
library(ggplot2)
library(dplyr)


# ======================
# FILE PATHS
# ======================

berlin_file <- "/home/user/Desktop/Cylcle_R/Q5/Berlin/berlin_final_yearly.csv"
munster_file <- "/home/user/Desktop/Cylcle_R/Q5/Munster/munster_yearly_2019_2025.csv"

save_folder <- "/home/user/Desktop/Cylcle_R/Q5/"


# ======================
# LOAD DATA
# ======================

berlin <- read_csv(berlin_file)

munster <- read_csv(munster_file)


# ======================
# BERLIN PLOT
# ======================

p1 <- ggplot(berlin, aes(x=Year)) +
  geom_line(aes(y=`BER-N`, linetype="BER-N")) +
  geom_line(aes(y=`BER-S`, linetype="BER-S")) +
  geom_point(aes(y=`BER-N`)) +
  geom_point(aes(y=`BER-S`)) +
  labs(
    title="Berlin Cycling Counts",
    y="Bicycles",
    linetype="Direction"
  )


ggsave(
paste0(save_folder,"berlin_plot.png"),
p1,
width=8,
height=5
)


# ======================
# MUNSTER PLOT
# ======================

p2 <- ggplot(munster, aes(x=Year,y=Total)) +
  geom_line() +
  geom_point() +
  labs(
    title="Munster Cycling Counts",
    y="Bicycles"
  )


ggsave(
paste0(save_folder,"munster_plot.png"),
p2,
width=8,
height=5
)


print("Plots saved")