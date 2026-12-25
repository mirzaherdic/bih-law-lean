import BihLaw.Findings.Bih1765

/-!
# BIH-1772: ban on running adult education programmes for one to two years (ŽZH Zakon o obrazovanju odraslih čl. 37 st. 3) vs a ban on a legal person's activity of at most six months (FBiH Zakon o prekršajima čl. 32 st. 4)

Formalized in MH-1283, with its twin BIH-1765, whose module holds the federal limit (čl. 32 st. 4, 12 st. 2, 28 and 113 st. 2, quoted there), the
situation type, the general theorems, the modelling choices, the priority question and the readings not taken (the ban as an additional kind of
measure; the six months for the other restrictions only).

**The cantonal law.** Zakon o obrazovanju odraslih, Narodne novine Županije Zapadnohercegovačke 17/15,
in force 24. 7. 2015.
* čl. 37 st. 3: 'Za prekršaje iz stavka (1) ovoga članka ustanovi za obrazovanje odraslih može se izreći i zaštitna mjera zabrane izvođenja
  programa u trajanju od jedne do dvije godine.'
* 'Ustanova za obrazovanje odraslih' is the short name of every provider in čl. 6 st. 1, not a legal form. Čl. 24 st. 2: those running programmes
  for school degrees, retraining and the like 'osnivaju se kao ustanove'; the others 'mogu se osnovati i kao gospodarska društva … i kao obrt'. A
  craftsman is a natural person; the federal limit asks for a legal person, and the witness is one. (Corrected in the cross-check, MH-1581: this
  note took every institution for a legal person, from 'drugim pravnim osobama' in čl. 25 st. 1.)
* Čl. 25 st. 2 lets the minister forbid the institution's work by an administrative decision, with a new application after a year. That is no
  sanction for a misdemeanour, and the ZP does not bound it.
-/

namespace BihLaw.Findings.Bih1772

open BihLaw Bih1765

def cantonalSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/15", article := "čl. 37 st. 3" }

/-- čl. 37 st. 3 (quoted above). Conditions: an adult education institution, an offence of st. 1. Allowed: no ban, or one of one to two years. -/
def cantonal : Norm Case Decision := programmeBan cantonalSource 20150724 [1] 12 24

/-- The witness in words: an adult education institution, a legal person, spends public money on other purposes (čl. 37 st. 1 tač. b)
and the court bans it from running programmes for one year. The canton's law allows that; ZP čl. 32 st. 4 allows at most six months. -/
theorem conflict : GenuineConflict cantonal limit :=
  genuine_of_canton "Zapadnohercegovački" rfl 1 (by decide) (by decide) (by decide)

/-- Every ban the article allows is over the federal limit. -/
theorem every_cantonal_ban_too_long (m : Nat) (h : 12 ≤ m ∧ m ≤ 24) : ¬ m ≤ 6 :=
  every_ban_too_long (by decide) h

end BihLaw.Findings.Bih1772
