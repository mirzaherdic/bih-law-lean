import BihLaw.Findings.Bih1765

/-!
# BIH-1773: ban on running adult education programmes for one to three years (ZDK Zakon o obrazovanju odraslih čl. 50 st. 3) vs a ban on a legal person's activity of at most six months (FBiH Zakon o prekršajima čl. 32 st. 4)

Formalized in MH-1283, with its twin BIH-1765, whose module holds the federal limit (čl. 32 st. 4, 12 st. 2, 28 and 113 st. 2, quoted there), the
situation type, the general theorems, the modelling choices, the priority question and the readings not taken (the ban as an additional kind of
measure; the six months for the other restrictions only).

**The cantonal law.** Zakon o obrazovanju odraslih, Službene novine Zeničko-dobojskog kantona 5/14, 13/18,
in force 8. 11. 2014 and applied from 1. 4. 2015 (13/18 applied in `corpus/`; it does not touch čl. 50).
* čl. 50 st. 3: 'Za prekršaje iz stava (1) ovoga člana ustanovi za obrazovanje odraslih može se izreći zaštitna mjera zabrane izvođenja programa u
  trajanju od jedne do tri godine.'
* čl. 13 st. 6: the institution is entered in the court register 'i danom upisa stiče status pravnog lica'.
* Čl. 14 st. 4 lets the Ministry forbid the institution's work by an administrative decision. That is no sanction for a misdemeanour, and the ZP
  does not bound it.
* Čl. 53 st. 1 (added in the cross-check, MH-1581): 'Početkom primjene ovog Zakona, odredbe istog imaju prednost u primjeni u odnosu na sve druge
  propise koji se odnose na oblast obrazovanja odraslih.' The ZP is no regulation on adult education, and a clause of a cantonal law
  cannot displace a federal one; `Norm.overrides` works within one legal order only. The cross-check module writes the clause into the norm
  and the conflict stands.
-/

namespace BihLaw.Findings.Bih1773

open BihLaw Bih1765

def cantonalSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službene novine Zeničko-dobojskog kantona 5/14, 13/18", article := "čl. 50 st. 3" }

/-- čl. 50 st. 3 (quoted above). Conditions: an adult education institution, an offence of st. 1. Allowed: no ban, or one of one to three years. -/
def cantonal : Norm Case Decision := programmeBan cantonalSource 20141108 [1] 12 36

/-- The witness in words: an adult education institution, a legal person, spends public money on other purposes (čl. 50 st. 1 tač. b)
and the court bans it from running programmes for one year. The canton's law allows that; ZP čl. 32 st. 4 allows at most six months. -/
theorem conflict : GenuineConflict cantonal limit :=
  genuine_of_canton "Zeničko-dobojski" rfl 1 (by decide) (by decide) (by decide)

/-- Every ban the article allows is over the federal limit. -/
theorem every_cantonal_ban_too_long (m : Nat) (h : 12 ≤ m ∧ m ≤ 36) : ¬ m ≤ 6 :=
  every_ban_too_long (by decide) h

end BihLaw.Findings.Bih1773
