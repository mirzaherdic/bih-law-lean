import BihLaw.Findings.Bih1792

/-!
# BIH-1802: a convicted person may not be the founder of a secondary school, without a limit of time (USK Zakon o srednjem obrazovanju čl. 23 st. 4) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1309, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117,
118, 119, 120, 121 and 125, quoted there), the situation type, the general theorems, the three common questions (legal consequence, deletion, reach of
the general part), the priority question and the readings not taken.

**The cantonal law.** Zakon o srednjem obrazovanju, Službeni glasnik Unsko-sanskog kantona 29/25 (22. 12. 2025), in force on 1. 1. 2026 (čl. 198).
* čl. 23 st. 2: a private school 'može osnovati domaće i strano pravno i fizičko lice … uz odobrenje ministra i uz prethodnu saglasnost Vlade i Skupštine
  Unsko-sanskog kantona'.
* čl. 23 st. 4: 'Osnivač srednje škole ne može biti fizičko ili pravno lice pravosnažno osuđivano za učinjeno krivično djelo.'

The founder needs the minister's approval, so the bar closes an 'odobrenje' issued by a body of authority (KZ čl. 118 st. 2 tač. c). The Government and
the Assembly may still withhold their consent for other reasons: `eligible` covers it.
Only natural persons are modelled. For legal persons KZ čl. 145 st. 2 lets a legal consequence follow a fine too; nothing is claimed of them.
-/

namespace BihLaw.Findings.Bih1802

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article := article }

/-- USK čl. 23 st. 4 (quoted above). Conditions: founder of a secondary school, a natural person; convicted of a criminal offence. -/
def cantonal : Norm Case Decision := bar (cantonalSource "čl. 23 st. 4") 20260101 [.founder] Convicted

/-- The witness in words: a person sentenced to six years of prison served the sentence eleven years ago, has no later conviction, meets every other
condition and asks for approval to found a private secondary school. The conviction is not yet deleted, so čl. 23 st. 4 bars them; under KZ čl. 119
st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict rehabilitation cantonal :=
  genuine_after_prison "Unsko-sanski" rfl .founder (by decide) (by simp [Convicted])

/-- The commoner case: a person fined for a criminal offence paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict noConsequence cantonal :=
  genuine_after_fine "Unsko-sanski" rfl .founder (by decide) (by simp [Convicted])

end BihLaw.Findings.Bih1802
