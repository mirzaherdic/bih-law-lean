import BihLaw.Findings.Bih1652

/-!
# BIH-1655: washbasin of a public accessible toilet in Kanton Sarajevo: 30 × 50 cm (KS Uredba 5/00 Prilog tač. 1.7) vs at least 60 cm wide (FBiH Uredba 48/09 čl. 18 st. 1 tač. 9)

Formalized in MH-1218. Sources, the description of the building and the federal exceptions are those of BIH-1652.

* KS Prilog tač. 1.7: 'Javnim invalidskim WC-om, u smislu ove uredbe, smatra se WC koji je izveden jednim od tri standardizirana tipa: …
  Sva tri tipa WC-a obavezno imaju: … umivaonik 30 x 50 cm na visini od 80 cm, dobro učvršćen'.
* KS Prilog tač. 5.5.1: 'Najmanje jednu jedinicu javnog invalidskog WC-a moraju imati: svi gradski javni WC-i; hoteli; …; domovi zdravlja;
  škole; …'
* FBiH čl. 18 st. 1: 'WC mora omogućavati ispunjavanje sljedećih uvjeta, odnosno imati: … 9) inkluzivno oblikovan konzolni umivaonik
  najmanje širine 60 cm na visini od 80 cm'; čl. 44 names the buildings (a school: st. 1 tač. 7 podtač. 2).

**A fixed size.** The three types are 'standardizirani' and the size is one of their marks. The decree writes 'najmanja', 'minimalna',
'minimum' where it sets a minimum (tač. 1.3.1, 1.4.2, 1.8, 2.3). Read as a minimum, the cantonal size would be met by a basin of 60 cm and
there would be no conflict (`not_genuine_if_minimum`).

**One basin.** Both items describe the washbasin of the cabin, one fixture. A cabin with two basins, one of each size, would have what each
item names (`two_basins`); it is not one of the three standard types, whose lists have one washbasin, and is not taken as an answer.

**Neither side is 60 cm.** Whichever of the two cantonal measures is the width, it is under 60 cm; the proof does not choose.

**Čl. 1 st. 2** (a condition 'većeg stepena pristupačnosti'): a smaller basin leaves more room to turn, so the comparison is left to the
authority, as in BIH-1652. The theorem has the hypothesis that it has not found the smaller basin to be such a condition.
-/

namespace BihLaw.Findings.Bih1655

open BihLaw BihLaw.Findings.Bih1652

structure Toilet where
  building : Building
  /-- the public accessible toilet that tač. 5.5.1 requires in the building. -/
  requiredKS : Bool
  /-- čl. 44 (or 48, 49) requires a WC under čl. 18 in the building, and this is it. -/
  requiredFed : Bool
  deriving DecidableEq, Repr

/-- The washbasin put in: its width and its depth in centimetres. -/
structure Basin where
  width : Nat
  depth : Nat
  deriving DecidableEq, Repr

/-- KS tač. 1.7 with 5.5.1. Condition encoded: a toilet that tač. 5.5.1 requires. Compliant: a basin of 30 × 50 cm, whichever side is
the width. -/
def cantonal : Norm Toilet Basin :=
  { source := cantonSrc "Prilog tač. 1.7"
    enacted := 20000411
    scope := fun t => t.building.publicKS = true ∧ t.requiredKS = true
    deontic := .duty fun _ b => (b.width = 50 ∧ b.depth = 30) ∨ (b.width = 30 ∧ b.depth = 50) }

/-- Čl. 18 st. 1 tač. 9. Conditions encoded: a building of čl. 5, its accessible WC; exceptions of čl. 1 st. 2, 52 and 53. -/
def federal : Norm Toilet Basin :=
  { source := decreeSrc "čl. 18 st. 1 tač. 9"
    enacted := 20090804
    scope := fun t => t.building.inFed ∧ t.requiredFed = true
    exceptions := [greater Toilet, heritage Toilet.building, nature Toilet.building]
    deontic := .duty fun _ b => 60 ≤ b.width }

def witness : Toilet := { building := school, requiredKS := true, requiredFed := true }

/-- The witness in words: the accessible toilet of a new school in Kanton Sarajevo. Tač. 1.7 gives it a washbasin of 30 × 50 cm, čl. 18
st. 1 tač. 9 one at least 60 cm wide. -/
theorem conflict (h : ¬ (greaterDegree Toilet).Holds witness) : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨Or.inl rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact h
    · exact Bool.noConfusion
    · exact Bool.noConfusion
  · intro b ⟨h1, h2⟩
    have h2' : 60 ≤ b.width := h2
    rcases h1 with ⟨hw, _⟩ | ⟨hw, _⟩ <;> omega

/-- Control: where the authority finds the smaller basin to be a condition of a greater degree of accessibility, nothing collides. -/
theorem no_collision_if_greater (t : Toilet) (h : (greaterDegree Toilet).Holds t) : ¬ Collide cantonal federal t :=
  not_collide_of_defeated_right ⟨greater Toilet, List.mem_cons_self _ _, h⟩

/-- The cantonal size read as a minimum. -/
def cantonalMinimum : Norm Toilet Basin :=
  { cantonal with deontic := .duty fun _ b => 50 ≤ b.width ∧ 30 ≤ b.depth }

/-- The reading not taken: as a minimum, a basin of 60 × 30 cm honours both. -/
theorem not_genuine_if_minimum : ¬ GenuineConflict cantonalMinimum federal := by
  intro ⟨_, ⟨_, _, hc⟩, _⟩
  exact hc ⟨60, 30⟩ ⟨(by decide : 50 ≤ 60 ∧ 30 ≤ 30), Nat.le_refl 60⟩

/-- The answer not taken: two basins, one for each item. -/
theorem two_basins : ∃ bs : List Basin, (∃ b ∈ bs, b.width = 50 ∧ b.depth = 30) ∧ ∃ b ∈ bs, 60 ≤ b.width :=
  ⟨[⟨50, 30⟩, ⟨60, 45⟩], by decide⟩

end BihLaw.Findings.Bih1655
