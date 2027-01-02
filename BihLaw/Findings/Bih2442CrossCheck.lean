import BihLaw.Defeasible

/-!
# BIH-2442, cross-check (MH-2279)

Second formalization, written without reading `BihLaw.Findings.Bih2442` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2279 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 36: "Plaća policijskog službenika uvećava se za 0,6% (minuli rad) za svaku započetu godinu staža osiguranja, s tim da
  ukupno povećanje ne može biti veće od 20%."
* Federal law čl. 7 st. 3: "Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno
  povećanje ne može biti veće od 20 %." By čl. 2 tač. 1 the law's "policijski službenik" is the Federation's own officer, so čl. 7 reaches
  a cantonal one only through čl. 31.
* Federal law čl. 31 st. 1: "Visina i način ostvarivanja plaća, naknada, dodataka na plaću, koeficijenti i platni razredi policijskih
  službenika u kantonalnim ministarstvima unutrašnjih poslova … utvrdit će se kantonalnim propisom koji će sadržavati načela iz člana 4.
  ovog zakona i biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona."

**The reading.** `conflict` reads "usklađen sa … čl. 7" as: the increase a canton lays down is that of čl. 7 st. 3; and it reads the
agreement, which the cantonal Government signs and publishes in the canton's gazette, as one of the cantonal rules on that pay. Both are
inferences. The words leave room for two others, each of which removes the collision:
* *a frame*: "usklađen" asks for the same structure (an increase by years of service, with a ceiling), not the same figure. The corpus
  notes that the Constitutional Court of the Federation (U-36/11) upheld čl. 31 to 35 as giving the cantons a frame of principles only
  (`no_collision_if_frame`);
* *addressee*: "kantonalnim propisom" speaks of what the canton enacts; a collective agreement is a contract that must itself keep to the
  regulations (Zakon o radu čl. 141 st. 1) and is no "propis" (`no_collision_if_only_propis`).

**Priority.** Two legal orders: neither speciality nor date orders them, and neither text gives way to the other. Agreement čl. 3 st. 2 ("…
primjenjuje se najpovoljnije pravo") gives way only where the other regulation gives more (the exception below).
-/

namespace BihLaw.Findings.Bih2442CrossCheck

open BihLaw

/-- An officer whose salary for a month is determined. -/
structure Situation where
  /-- a police officer employed in the Uprava policije of the canton (law čl. 2; agreement čl. 1) -/
  officer : Bool
  /-- the pay is for a time in which the agreement is applied: 1. 2. 2026 to 31. 12. 2026 (čl. 73, 71 st. 1), at most 90 days more -/
  agreementApplied : Bool
  /-- "započeta godina staža osiguranja": years of insurance, a started one counted whole -/
  startedInsuranceYears : Nat
  /-- "navršena" / "puna godina radnog staža": completed years of service -/
  fullServiceYears : Nat
  deriving DecidableEq, Repr

/-- 0,6% for each started year of insurance, at most 20%, in tenths of one percent. -/
def agreementIncrease (s : Situation) : Nat := min (6 * s.startedInsuranceYears) 200

/-- 0,5% for each completed year of service, at most 20%, in tenths of one percent. -/
def lawIncrease (s : Situation) : Nat := min (5 * s.fullServiceYears) 200

/-- The collective agreement of the interior ministry and police of Bosansko-podrinjski kanton Goražde. Rank `bylaw`: the schema has no
rank for an agreement, and Zakon o radu FBiH čl. 141 st. 1 has it regulate rights "u skladu sa zakonom i drugim propisima", so it stands
below a law. -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26"
    article := article }

/-- The Federation's law on the pay of police officers. -/
def fedSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10"
    article := article }

/-- Agreement čl. 36. Exception, čl. 3 st. 2: the other regulation gives the officer more. -/
def agreement : Norm Situation Nat where
  source := kuSource "čl. 36"
  enacted := 20260204
  scope s := s.officer = true ∧ s.agreementApplied = true
  exceptions := [⟨kuSource "čl. 3 st. 2", fun s => s.officer = true ∧ agreementIncrease s < lawIncrease s⟩]
  deontic := .duty fun s c => c = agreementIncrease s

/-- Federal law čl. 31 st. 1 with čl. 7 st. 3, for an officer of a cantonal interior ministry. -/
def federal : Norm Situation Nat where
  source := fedSource "čl. 31 st. 1, čl. 7 st. 3"
  enacted := 20100730
  scope s := s.officer = true
  deontic := .duty fun s c => c = lawIncrease s

theorem conflict_at (s : Situation) (ho : s.officer = true) (ha : s.agreementApplied = true)
    (hlt : lawIncrease s < agreementIncrease s) : GenuineConflictAt agreement federal s := by
  refine ⟨⟨⟨⟨ho, ha⟩, ?_⟩, ⟨ho, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  · intro e he
    simp only [agreement, List.mem_singleton] at he
    subst he
    intro h
    exact Nat.lt_asymm hlt h.2
  · intro e he; cases he
  · intro c h
    have h₁ : c = agreementIncrease s := h.1
    have h₂ : c = lawIncrease s := h.2
    omega

/-- An officer with ten full years of service, all of it police work, so 13 years and four months of insurance, the 14th begun: 8,4% under
the agreement, 5% under the rule the cantonal regulation must be aligned with. -/
theorem conflict : GenuineConflict agreement federal :=
  ⟨⟨true, true, 14, 10⟩, conflict_at _ rfl rfl (by decide)⟩

/-- The rates collide even if both articles counted the same ten years. -/
theorem conflict_same_years : GenuineConflictAt agreement federal ⟨true, true, 10, 10⟩ :=
  conflict_at _ rfl rfl (by decide)

/-- Control: "usklađen" as a frame, an increase by years of service within the ceiling of 20%. Nothing collides. -/
theorem no_collision_if_frame (s : Situation) :
    ¬ Collide agreement { federal with deontic := .duty fun _ c => c ≤ 200 } s := by
  intro h
  exact h.2.2 (agreementIncrease s) ⟨rfl, Nat.min_le_right _ _⟩

/-- Control: čl. 31 speaks only of pay the canton lays down by a regulation, and the agreement is none. Nothing collides. -/
theorem no_collision_if_only_propis (byPropis : Situation → Prop) (s : Situation) (h : ¬ byPropis s) :
    ¬ Collide agreement { federal with scope := fun s => s.officer = true ∧ byPropis s } s :=
  fun hc => h hc.2.1.1.2

end BihLaw.Findings.Bih2442CrossCheck
