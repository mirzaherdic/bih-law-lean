import BihLaw.Findings.Bih1768

/-!
# BIH-1769: mandatory ban on running adult education programmes for one to three years (TK Zakon o obrazovanju odraslih čl. 58a st. 3) vs a ban on a legal person's activity of at most six months (FBiH Zakon o prekršajima čl. 32 st. 4)

Formalized in MH-1284, with its twin BIH-1768, whose module holds the measures, the federal limit, the shape of a mandatory ban, the priority
question and the readings not taken; the federal provisions are quoted in the module of BIH-1765.

**The cantonal law.** Закон о образовању одраслих, Službene novine Tuzlanskog kantona 9/15, 5/22. Čl. 58a was inserted by 5/22 (its čl. 25).
* čl. 58a st. 3: 'Za prekršaje iz stavka (1) ovog članka organizatoru naobrazbe odraslih izriče se zaštitna mjera zabrane izvođenja programa
  naobrazbe odraslih u trajanju od jedne do tri godine.'
* čl. 58a st. 1 tač. f: 'ne vodi dokumentaciju i evidenciju sukladno člancima 40. i 41.'
* čl. 10 st. 1 and 2: organisers are schools, centres, institutions, 'удружења грађана, привредни субјекти и друга правна лица'.

'Izriče se' is mandatory: the court chooses only the length, from one to three years. If the article only allowed the ban, the conflict
would remain (`conflict_if_only_allowed`).
-/

namespace BihLaw.Findings.Bih1769

open BihLaw Bih1765 Bih1768

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о образовању одраслих",
    gazette := "Službene novine Tuzlanskog kantona 9/15, 5/22", article := "čl. 58a st. 3" }

/-- A ban of one to three years. -/
def OneToThreeYears (d : Measure) : Prop := ∃ m, d = .ban m ∧ 12 ≤ m ∧ m ≤ 36

theorem over_limit (d : Measure) (hd : OneToThreeYears d) : ¬ WithinSixMonths d := by
  obtain ⟨m, rfl, h, _⟩ := hd
  exact fun (h' : m ≤ 6) => by omega

/-- TK čl. 58a st. 3 (quoted above). Conditions: an organiser of adult education, an offence of st. 1. Compliant: a ban of one to three years.
`enacted` is left 0 as in BIH-1768. -/
def cantonal : Norm Case Measure := mandatoryBan cantonalSource 0 1 OneToThreeYears

/-- The witness in words: an association, a legal person, runs a publicly valid non-formal programme and keeps no records
(čl. 58a st. 1 tač. f; čl. 15 st. 8 frees only programmes that are not publicly valid from the records). TK čl. 58a st. 3 orders the court to ban it from
running programmes for at least one year; ZP čl. 32 st. 4 allows at most six months. No measure honours both. -/
theorem conflict : GenuineConflict cantonal limitWithPermanent :=
  genuine_of_mandatory "Tuzlanski" rfl over_limit

/-- If čl. 58a st. 3 only allowed the ban, the canton would still allow what the federal law forbids (as in BIH-1771). -/
theorem conflict_if_only_allowed : GenuineConflict (programmeBan cantonalSource 0 [1] 12 36) limit :=
  genuine_of_canton "Tuzlanski" rfl 1 (by decide) (by decide) (by decide)

end BihLaw.Findings.Bih1769
