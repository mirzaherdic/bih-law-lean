import BihLaw.Findings.Bih1765

/-!
# BIH-1767: ban on running adult education programmes for up to one year (SBK Zakon o obrazovanju odraslih osoba čl. 43 st. 3) vs a ban on a legal person's activity of at most six months (FBiH Zakon o prekršajima čl. 32 st. 4)

Formalized in MH-1284, with its twin BIH-1765, whose module holds the federal limit (čl. 32 st. 4, 12 st. 2, 28 and 113 st. 2, quoted there), the
situation type, the modelling choices, the priority question and the readings not taken (the ban as an additional kind of measure; the six
months for the other restrictions only).

**The cantonal law.** Zakon o obrazovanju odraslih osoba, Službene novine Srednjobosanskog kantona 5/17, 10/21, in force 22. 4. 2017 (10/21
applied in `corpus/`; it does not touch čl. 43).
* čl. 43 st. 3: 'Za prekršaje iz stava (1) ovoga člana ustanovi za obrazovanje odraslih osoba može se izreći zaštitna mjera zabrana izvođenja
  programa u trajanju do jedne godine.'
* čl. 43 st. 1 lays down the offences of the 'ustanova za obrazovanje odraslih osoba'; tač. g: 'ako javna sredstva troši nenamjenski'.
* čl. 8 st. 1: organisers are 'ustanove, organizacije i drugi pravni subjekti'; čl. 43 punishes the institution. The federal limit asks for a
  legal person, and the witness is one.

**The difference from the twins.** There every ban the canton allows is over the limit. Here the article sets no shortest duration, so the two
laws agree up to six months (`agree_up_to_six_months`) and collide on the bans over six months and up to a year (`collision_range`).
-/

namespace BihLaw.Findings.Bih1767

open BihLaw Bih1765

def cantonalSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o obrazovanju odraslih osoba",
    gazette := "Službene novine Srednjobosanskog kantona 5/17, 10/21", article := "čl. 43 st. 3" }

/-- čl. 43 st. 3 (quoted above). Conditions: an institution of adult education, an offence of st. 1. Allowed: no ban, or one of at most twelve
months, without a shortest duration. -/
def cantonal : Norm Case Decision := programmeBan cantonalSource 20170422 [1] 0 12

/-- An adult education institution, a legal person, that committed an offence of čl. 43 st. 1. -/
def witness : Case := { legalPerson := true, organiser := true, paragraph := 1 }

/-- The witness in words: an adult education institution, a legal person, spends public money on other purposes (čl. 43 st. 1 tač. g) and the court
bans it from running programmes for nine months. The canton's law allows that; ZP čl. 32 st. 4 allows at most six months. -/
theorem conflict : GenuineConflict cantonal limit :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
      .ban 9, Or.inr ⟨9, rfl, by decide, by decide⟩, fun h => absurd (h 9 rfl) (by decide)⟩,
    unsettled_of_order_ne (by decide) id id⟩

/-- A ban of `m` months is allowed by the canton and over the federal limit exactly when it is over six months and at most twelve. -/
theorem collision_range (m : Nat) : ((0 ≤ m ∧ m ≤ 12) ∧ ¬ m ≤ 6) ↔ 6 < m ∧ m ≤ 12 := by
  omega

/-- Up to six months both laws allow the ban. -/
theorem agree_up_to_six_months (m : Nat) (h : m ≤ 6) : (0 ≤ m ∧ m ≤ 12) ∧ m ≤ 6 := by
  omega

end BihLaw.Findings.Bih1767
