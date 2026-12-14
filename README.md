# Does prior certainty protect against climate misinformation?

An exploratory reanalysis, in R, of open data from Williams and Bond's (2020) preregistered replication of van der Linden et al. (2017), *Inoculating the public against misinformation about climate change*.

**Author:** Giorgio Fernandez-Poulopoulos · December 2026

## Summary

I reanalysed open data from a preregistered replication of a climate-misinformation study (N = 802) in R. My main question was whether prior certainty protects against misinformation. It did not appear to: the petition affected certain and uncertain people about equally, and the apparent effects of certainty on the true consensus message were largely a ceiling artefact. Compared with the consensus message alone, the inoculation message raised people's estimates of the scientific consensus no more, but made them more certain, although this may reflect the extra information it contained rather than the warning itself. These analyses are exploratory, so the findings would need to be tested in a new study.

## The study

Participants (US adults recruited on MTurk) estimated what percentage of climate scientists agree that human-caused climate change is happening (0–100), and how certain they were of that estimate (1–7). They were then randomly assigned to one of five conditions and answered both questions again.

| Condition | What participants saw |
| --- | --- |
| Control | Nothing related to climate change |
| Consensus | A pie chart stating that 97% of climate scientists have concluded human-caused climate change is happening |
| Misinformation | Only a petition implying that scientists disagree |
| Consensus + Misinformation | The pie chart, then the petition on a separate page, with no warning |
| Inoculation | A written message stating the 97% figure, warning that some groups use misleading tactics and explaining why the petition misleads, then the petition |

Condition labels were checked against the authors' supporting information. Participants who failed the attention check or had missing answers were excluded (N = 802).

## Results

### 1. Replicating the main result

An ANCOVA (post-test belief by condition, adjusting for pre-test belief) reproduced the original pattern.

| Condition (vs Control) | Estimate (points) | 95% CI | p |
| --- | --- | --- | --- |
| Misinformation | −4.79 | −7.71 to −1.88 | .001 |
| Consensus | +12.28 | 9.38 to 15.18 | < .001 |
| Consensus + Misinformation | +10.58 | 7.66 to 13.50 | < .001 |
| Inoculation | +11.96 | 9.04 to 14.88 | < .001 |

![Change in perceived consensus by condition](figures/change_by_condition.png)

The consensus effect largely survived the misinformation. People who saw the petition after the consensus message kept about 86% of the consensus boost, and the difference from the consensus alone was not statistically significant. The inoculation kept about 97%, but its advantage over no warning (about 1.4 points) was also not significant. In this sample, the petition did little damage once people had seen the consensus message, leaving little for the inoculation to protect.

### 2. Does prior certainty protect against misinformation?

I added an interaction between each condition and centred prior certainty.

- **Misinformation × certainty:** +0.78, 95% CI −0.93 to 2.49, p = .37. Certain and uncertain people were affected by the petition about equally.
- **The true-message conditions × certainty:** all negative and significant (about −4.7 to −6.5), so more certain people appeared to respond less to the consensus message.

The second pattern is largely a ceiling effect. Prior certainty correlated with prior belief (r = .50), and half the sample started at 90 or above, so certain people had little room to move up. When the model was rerun on participants whose starting estimate was below 90 (n = 400), the Consensus and Inoculation interactions shrank and were no longer significant. One exception was the Consensus + Misinformation condition, where the interaction remained significant (−4.94, 95% CI −7.74 to −2.13, p < .001). This is not fully explained by the ceiling.

### 3. Belief vs certainty

Comparing each condition with the consensus message alone, on both outcomes:

| Sample | Outcome | Condition (vs Consensus) | Estimate | 95% CI | p |
| --- | --- | --- | --- | --- | --- |
| All (N = 802) | Belief (0–100) | Inoculation | −0.32 | −3.22 to 2.59 | .83 |
| All (N = 802) | Certainty (1–7) | Inoculation | +0.49 | 0.25 to 0.73 | < .001 |
| All (N = 802) | Certainty (1–7) | Consensus + Misinformation | 0.00 | −0.24 to 0.24 | .99 |
| Started below 90 (n = 400) | Belief (0–100) | Inoculation | +0.82 | −3.73 to 5.38 | .72 |
| Started below 90 (n = 400) | Certainty (1–7) | Inoculation | +0.70 | 0.32 to 1.08 | < .001 |

![Belief vs certainty](figures/belief_vs_certainty.png)

The inoculation message raised people's estimates no more than the consensus message alone, yet made them more certain, suggesting that belief and confidence can move separately. This held among participants whose estimates had room to rise, so it is not explained by the ceiling.

## Limitations

- **Exploratory.** These analyses were not part of the authors' preregistered plan. Several tests were run, which raises the chance of a false positive. The certainty result is strong (p < .001) but should be treated as a finding to test in a new study.
- **Confounded components.** The inoculation message did not only warn participants. It also repeated the 97% figure three times and added supporting facts in longer text. Repetition and extra evidence could raise certainty on their own, and no condition separated them from the warning. A dismantling design (warning only, extra facts only, both, neither) would be needed to identify the active ingredient.
- **One sample.** US MTurk participants, measured immediately after the messages.

## Reproducing the analysis

1. Download the raw data as described in [`data/README.md`](data/README.md).
2. Install the packages: `install.packages(c("tidyverse", "haven", "broom"))`
3. From the repository root, run `Rscript analysis/reanalysis.R`. Figures are saved to `figures/`.

## References

van der Linden, S., Leiserowitz, A., Rosenthal, S., & Maibach, E. (2017). Inoculating the public against misinformation about climate change. *Global Challenges, 1*(2), 1600008. https://doi.org/10.1002/gch2.201600008

Williams, M. N., & Bond, C. M. C. (2020). A preregistered replication of "Inoculating the public against misinformation about climate change". *Journal of Environmental Psychology, 70*.
