# Reanalysis of Williams & Bond (2020): does prior certainty protect
# against climate misinformation?
#
# Data: Williams & Bond (2020), preregistered replication of van der Linden
# et al. (2017). Download the raw SPSS file from the authors' OSF project
# (https://osf.io/cq3hx/) and save it as data/raw_dataset_2019.sav.
#
# Run from the repository root:  Rscript analysis/reanalysis.R

library(tidyverse)
library(haven)
library(broom)

# ---- 1. Load ----------------------------------------------------------
raw <- read_sav("data/raw_dataset_2019.sav") |> zap_labels()
stopifnot(nrow(raw) == 822)

# ---- 2. Clean ---------------------------------------------------------
# Condition labels checked against the authors' supporting information:
# Four = consensus then petition (no warning); Five = inoculation.
levels_cond <- c("Control", "Misinformation", "Consensus",
                 "Consensus + Misinformation", "Inoculation")

d <- raw |>
  mutate(condition = case_when(
    ConditionOne   == 1 ~ "Control",
    ConditionTwo   == 1 ~ "Consensus",
    ConditionThree == 1 ~ "Misinformation",
    ConditionFour  == 1 ~ "Consensus + Misinformation",
    ConditionFive  == 1 ~ "Inoculation"
  )) |>
  filter(Check == 4) |>                                   # passed attention check
  drop_na(condition, Pre_Perc_1, Post_Perc_1, Pre_Cert) |>
  mutate(condition = factor(condition, levels = levels_cond),
         change    = Post_Perc_1 - Pre_Perc_1,            # belief change, 0-100 points
         cert_c    = Pre_Cert - mean(Pre_Cert))           # centred prior certainty

stopifnot(nrow(d) == 802)

# ---- 3. Describe ------------------------------------------------------
d |>
  group_by(condition) |>
  summarise(n = n(), pre = mean(Pre_Perc_1), post = mean(Post_Perc_1),
            change = mean(change)) |>
  print()

mean(d$Pre_Perc_1 >= 90)   # share starting at 90+ (ceiling)

# ---- 4. Replicate the main result (ANCOVA) ----------------------------
m1 <- lm(Post_Perc_1 ~ Pre_Perc_1 + condition, data = d)
anova(m1)
tidy(m1, conf.int = TRUE)

p1 <- d |>
  group_by(condition) |>
  summarise(se = sd(change) / sqrt(n()), change = mean(change)) |>
  ggplot(aes(change, fct_rev(condition))) +
  geom_vline(xintercept = 0, colour = "grey60") +
  geom_errorbarh(aes(xmin = change - 1.96 * se, xmax = change + 1.96 * se), height = 0.2) +
  geom_point(size = 3, colour = "#257de0") +
  labs(x = "Change in perceived scientific consensus (points, 95% CI)", y = NULL) +
  theme_minimal(base_size = 12)
ggsave("figures/change_by_condition.png", p1, width = 7, height = 3.5, dpi = 200)

# ---- 5. Extension 1: does prior certainty protect? --------------------
m2 <- lm(Post_Perc_1 ~ Pre_Perc_1 + condition * cert_c, data = d)
anova(m1, m2)
tidy(m2, conf.int = TRUE) |> filter(str_detect(term, ":"))
cor(d$Pre_Cert, d$Pre_Perc_1)

# Ceiling check: only participants who started below 90
m2_low <- lm(Post_Perc_1 ~ Pre_Perc_1 + condition * cert_c,
             data = filter(d, Pre_Perc_1 < 90))
tidy(m2_low, conf.int = TRUE) |> filter(str_detect(term, ":"))

# ---- 6. Extension 2: belief vs certainty ------------------------------
d_cons <- d |> mutate(condition = fct_relevel(condition, "Consensus"))

m_belief <- lm(Post_Perc_1 ~ Pre_Perc_1 + condition, data = d_cons)
m_cert   <- lm(Post_Cert   ~ Pre_Cert   + condition, data = d_cons)
tidy(m_belief, conf.int = TRUE)
tidy(m_cert,   conf.int = TRUE)

# Robustness: same comparison where belief had room to move
low <- filter(d_cons, Pre_Perc_1 < 90)
tidy(lm(Post_Perc_1 ~ Pre_Perc_1 + condition, data = low), conf.int = TRUE)
tidy(lm(Post_Cert   ~ Pre_Cert   + condition, data = low), conf.int = TRUE)

eff <- bind_rows(
  tidy(m_belief, conf.int = TRUE) |> mutate(outcome = "Belief (0-100)"),
  tidy(m_cert,   conf.int = TRUE) |> mutate(outcome = "Certainty (1-7)")
) |>
  filter(str_detect(term, "^condition")) |>
  mutate(term = str_remove(term, "condition"))

p2 <- ggplot(eff, aes(estimate, term)) +
  geom_vline(xintercept = 0, colour = "grey60") +
  geom_errorbarh(aes(xmin = conf.low, xmax = conf.high), height = 0.2) +
  geom_point(size = 3, colour = "#257de0") +
  facet_wrap(~ outcome, scales = "free_x") +
  labs(x = "Difference from the consensus message alone (95% CI)", y = NULL) +
  theme_minimal(base_size = 12)
ggsave("figures/belief_vs_certainty.png", p2, width = 8, height = 3.5, dpi = 200)
