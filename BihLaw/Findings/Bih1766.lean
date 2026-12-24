import BihLaw.Findings.Bih1765

/-!
# BIH-1766: ban on running adult education programmes for one to three years (KS Zakon o obrazovanju odraslih čl. 64 st. 4) vs a ban on a legal person's activity of at most six months (FBiH Zakon o prekršajima čl. 32 st. 4)

Formalized in MH-1283, with its twin BIH-1765, whose module holds the federal limit (čl. 32 st. 4, 12 st. 2, 28 and 113 st. 2, quoted there), the
situation type, the general theorems, the modelling choices, the priority question and the readings not taken (the ban as an additional kind of
measure; the six months for the other restrictions only).

**The cantonal law.** Zakon o obrazovanju odraslih, Službene novine Kantona Sarajevo 40/15, 40/20,
in force 23. 10. 2015 (40/20 applied in `corpus/`; it does not touch čl. 64).
* čl. 64 st. 4: 'Za prekršaje iz st. (1) i (2) ovog člana instituciji može se izreći i zaštitna mjera zabrane izvođenja Programa u trajanju od
  jedne do tri godine.'
* čl. 13 st. 1: 'Organizatori obrazovanja odraslih mogu biti ustanove, organizacije i drugi pravni subjekti, koji ispunjavaju uvjete za obavljanje
  ove djelatnosti.' St. 2 tač. g also names entrepreneurs and craftsmen, who may be natural persons; the federal limit asks for a legal
  person, and the witness is one. Čl. 23 st. 5: the organiser is entered in the court register 'i danom upisa stiče status pravnog lica'.
-/

namespace BihLaw.Findings.Bih1766

open BihLaw Bih1765

def cantonalSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službene novine Kantona Sarajevo 40/15, 40/20", article := "čl. 64 st. 4" }

/-- čl. 64 st. 4 (quoted above). Conditions: an institution of adult education, an offence of st. 1 or 2. Allowed: no ban, or one of one to three years. -/
def cantonal : Norm Case Decision := programmeBan cantonalSource 20151023 [1, 2] 12 36

/-- The witness in words: an organiser of adult education, a legal person, keeps no database (čl. 64 st. 1 tač. b)
and the court bans it from running programmes for one year. The canton's law allows that; ZP čl. 32 st. 4 allows at most six months. -/
theorem conflict : GenuineConflict cantonal limit :=
  genuine_of_canton "Sarajevo" rfl 1 (by decide) (by decide) (by decide)

/-- Every ban the article allows is over the federal limit. -/
theorem every_cantonal_ban_too_long (m : Nat) (h : 12 ≤ m ∧ m ≤ 36) : ¬ m ≤ 6 :=
  every_ban_too_long (by decide) h

end BihLaw.Findings.Bih1766
