import BihLaw.Findings.Bih1765

/-!
# BIH-1771: ban on running adult education programmes for one to three years (USK Zakon o obrazovanju odraslih čl. 66 st. 3) vs a ban on a legal person's activity of at most six months (FBiH Zakon o prekršajima čl. 32 st. 4)

Formalized in MH-1283, with its twin BIH-1765, whose module holds the federal limit (čl. 32 st. 4, 12 st. 2, 28 and 113 st. 2, quoted there), the
situation type, the general theorems, the modelling choices, the priority question and the readings not taken (the ban as an additional kind of
measure; the six months for the other restrictions only).

**The cantonal law.** Zakon o obrazovanju odraslih, Službeni glasnik Unsko-sanskog kantona 15/21,
in force 15. 6. 2021.
* čl. 66 st. 3: 'Za prekršaje iz stava (1) ovog člana organizatoru obrazovanja odraslih mogu se izreći i zaštitne mjere zabrane izvođenja
  programa obrazovanja u trajanju od jedne do tri godine.' (The permanent ban of čl. 65 st. 3 is BIH-1770.)
* čl. 16 st. 1: 'Organizator obrazovanja odraslih mogu biti ustanove, organizacije i drugi pravni subjekti, koji ispunjavaju uslove za obavljanje
  ove djelatnosti.' St. 2 tač. f also names entrepreneurs and craftsmen, who may be natural persons; the federal limit asks for a legal
  person, and the witness is one.
-/

namespace BihLaw.Findings.Bih1771

open BihLaw Bih1765

def cantonalSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/21", article := "čl. 66 st. 3" }

/-- čl. 66 st. 3 (quoted above). Conditions: an organiser of adult education, an offence of čl. 66 st. 1. Allowed: no ban, or one of one to three years. -/
def cantonal : Norm Case Decision := programmeBan cantonalSource 20210615 [1] 12 36

/-- The witness in words: an institution, a legal person, keeps no database (čl. 66 st. 1 tač. b)
and the court bans it from running programmes for one year. The canton's law allows that; ZP čl. 32 st. 4 allows at most six months. -/
theorem conflict : GenuineConflict cantonal limit :=
  genuine_of_canton "Unsko-sanski" rfl 1 (by decide) (by decide) (by decide)

/-- Every ban the article allows is over the federal limit. -/
theorem every_cantonal_ban_too_long (m : Nat) (h : 12 ≤ m ∧ m ≤ 36) : ¬ m ≤ 6 :=
  every_ban_too_long (by decide) h

end BihLaw.Findings.Bih1771
