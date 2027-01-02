import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2578: allowance of a police officer for temporary assignment: 300,00 KM and up to 60 % of the pay base (accommodation decision čl. 15 st. 1, 16 st. 1) vs at most one pay base (pay law čl. 37 st. 2)

Formalized in MH-1903.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"), čl. 37 st. 2: 'Visina pojedinačne naknade za odvojeni život, naknade za smještaj i
naknade za privremeno raspoređivanje može iznositi maksimalno do visine osnovice za obračun plaće utvrđene u skladu s članom 7. ovog zakona.' St. 3 excepts the lease of buildings for the security
of elected and appointed persons; the officer's own allowance is no such case.

Odluka … na troškove smještaja, naknadu za odvojeni život i naknadu za privremeno raspoređivanje (42/12, 78/12, 51/13, 68/18, 79/22, 24/23):
* čl. 15 st. 1: a police officer temporarily transferred under čl. 64 of the police law 'ima pravo na mjesečnu naknadu za privremeno raspoređivanje, pod uslovom da mu je mjesto prebivališta
  udaljeno od njegovog trenutnog mjesta rada više od 80 km, i ista se sastoji od: a) naknade za odvojeni život u visini od 300,00 KM; b) naknade za smještaj u visini do 60% osnovice za obračun
  plate … koja se primjenjuje u mjesecu za koji se vrši obračun naknade'. St. 2: one year at most; st. 3: not on one's own request; st. 4: not on a first posting.
* čl. 16 st. 1: the same for an officer transferred to guard a protected person.
* čl. 17 st. 1, 2: no allowance with an official car for daily travel, or with the transport allowance for daily travel. Čl. 18 st. 5: a rent under the limit is paid as it is.

**One allowance, one limit.** The decision makes the two parts one allowance ('ista se sastoji od'), and the law names the allowance for temporary assignment beside the other two, so its limit holds for
the sum. An inference from the words; with the limit on each part alone nothing collides while the base is over 300 KM (`no_collision_if_limit_per_part`).

**'Do 60%'** lets the institution set the accommodation part up to that share: a permission, and a smaller sum honours both norms. The law forbids what the decision allows at the top.

**The base of the year decides.** 300 KM and 60 % of the base exceed the base while it is below 750,00 KM: 600,00 KM for 2024 (52/24), 631,50 for 2025 (89/24) and 690,86 for 2026 (48/25), but not with
785,50 for 2027 (86/26).
-/

namespace BihLaw.Findings.Bih2578

open BihLaw

/-- A month, since 1 April 2023 (24/23), of a police officer's temporary assignment under čl. 64 of the police law, with no days for which čl. 17 st. 3 or 4 takes the part for separate life away.
Amounts in fening. -/
structure Assignment where
  /-- to guard a protected person (čl. 16), otherwise to another post (čl. 15) -/
  guard : Bool
  /-- home to the present place of work -/
  distanceKm : Nat
  /-- which month of the assignment it is -/
  month : Nat
  ownRequest : Bool
  firstPosting : Bool
  /-- an official car for daily travel, or the transport allowance for it (čl. 17 st. 1, 2) -/
  travelsDaily : Bool
  /-- the pay base that applies in the month -/
  base : Nat
  /-- the rent of the flat -/
  rent : Nat
  deriving Repr

def decisionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o načinu i postupku ostvarivanja prava zaposlenih u institucijama Bosne i Hercegovine na troškove smještaja, naknadu za odvojeni život i naknadu za privremeno raspoređivanje",
    gazette := "Službeni glasnik BiH 42/12, 78/12, 51/13, 68/18, 79/22, 24/23", article := article }

/-- Accommodation decision čl. 15 st. 1 and 16 st. 1 (quoted above). The conduct is the allowance for the month: 300,00 KM and an accommodation part of up to 60 % of the base and up to the rent.

Conditions: more than 80 km; for čl. 15 also its st. 2, 3 and 4. Exception: čl. 17 st. 1, 2. -/
def decision : Norm Assignment Nat :=
  { source := decisionSource "čl. 15 st. 1, čl. 16 st. 1"
    scope := fun a => 80 < a.distanceKm ∧ (a.guard = true ∨ (a.month ≤ 12 ∧ a.ownRequest = false ∧ a.firstPosting = false))
    exceptions := [{ source := decisionSource "čl. 17 st. 1, 2", holds := fun a => a.travelsDaily = true }]
    deontic := .permission fun a paid => ∃ flat, 100 * flat ≤ 60 * a.base ∧ flat ≤ a.rent ∧ paid = 30000 + flat }

/-- PL čl. 37 st. 2 (quoted above): the allowance for temporary assignment is at most the base. It holds for every such allowance. -/
def law : Norm Assignment Nat :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
                article := "čl. 37 st. 2" }
    enacted := 20080701
    scope := fun _ => True
    deontic := .duty fun a paid => paid ≤ a.base }

/-- Every month under the decision with a base up to 749,97 KM and a rent of 60 % of the base or more is a case of the collision (the last fening are lost in rounding). -/
theorem collide_of_rule (a : Assignment) (hs : decision.scope a) (ht : a.travelsDaily = false) (hb : a.base ≤ 74997) (hr : 60 * a.base ≤ 100 * a.rent) :
    Collide decision law a := by
  refine ⟨⟨hs, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, 30000 + 60 * a.base / 100, ⟨60 * a.base / 100, ?_, ?_, rfl⟩, ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    show ¬ a.travelsDaily = true
    rw [ht]
    decide
  · omega
  · omega
  · show ¬ 30000 + 60 * a.base / 100 ≤ a.base
    omega

/-- In 2026 an officer is transferred by order for some months to a post 200 km from home and rents a flat for 450 KM. The base is 690,86 KM. -/
def witness : Assignment :=
  { guard := false, distanceKm := 200, month := 2, ownRequest := false, firstPosting := false, travelsDaily := false, base := 69086, rent := 45000 }

theorem witness_scope : decision.scope witness := ⟨by decide, Or.inr ⟨by decide, rfl, rfl⟩⟩

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The decision lets the institution pay 300,00 KM and 414,51 KM, together 714,51 KM; the law stops at 690,86 KM. The decision stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_of_rule witness witness_scope rfl (by decide) (by decide), unsettled⟩

/-- The same officer guarding a protected person (čl. 16 st. 1). -/
theorem conflict_guard : GenuineConflict decision law :=
  ⟨{ witness with guard := true }, collide_of_rule _ ⟨by decide, Or.inl rfl⟩ rfl (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness := by
  have hc := collide_of_rule witness witness_scope rfl (by decide) (by decide)
  exact (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-- The bases of 2024 and 2025 collide too. -/
theorem collide_2024_2025 : Collide decision law { witness with base := 60000 } ∧ Collide decision law { witness with base := 63150 } :=
  ⟨collide_of_rule _ witness_scope rfl (by decide) (by decide), collide_of_rule _ witness_scope rfl (by decide) (by decide)⟩

/-! ## Controls -/

/-- From a base of 750,00 KM nothing collides. -/
theorem no_collision_from_750 (a : Assignment) (hb : 75000 ≤ a.base) : ¬ Collide decision law a := by
  intro ⟨_, _, paid, ⟨flat, h1, _, h3⟩, hn⟩
  apply hn
  show paid ≤ a.base
  omega

/-- The base of 2027. -/
theorem no_collision_2027 : ¬ Collide decision law { witness with base := 78550 } := no_collision_from_750 _ (by decide)

/-- With a rent that keeps the sum under the base nothing collides. -/
theorem no_collision_low_rent (a : Assignment) (h : 30000 + a.rent ≤ a.base) : ¬ Collide decision law a := by
  intro ⟨_, _, paid, ⟨flat, _, h2, h3⟩, hn⟩
  apply hn
  show paid ≤ a.base
  omega

/-- The reading not taken: the law's limit holds for each of the two parts alone, so for the sum only twice the base and the parts' own limits. -/
def lawPerPart : Norm Assignment Nat :=
  { law with deontic := .duty fun a paid => ∃ life flat, life ≤ a.base ∧ flat ≤ a.base ∧ paid = life + flat }

theorem no_collision_if_limit_per_part (a : Assignment) (hb : 30000 ≤ a.base) : ¬ Collide decision lawPerPart a := by
  intro ⟨_, _, paid, ⟨flat, h1, _, h3⟩, hn⟩
  exact hn ⟨30000, flat, hb, by omega, h3⟩

end BihLaw.Findings.Bih2578
