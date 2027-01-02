import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2579: accommodation costs of a police officer who guards a protected person: any higher amount (accommodation decision čl. 16 st. 2) vs at most one pay base (pay law čl. 37 st. 2)

Formalized in MH-1904.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"), čl. 37:
* st. 2: 'Visina pojedinačne naknade za odvojeni život, naknade za smještaj i naknade za privremeno raspoređivanje može iznositi maksimalno do visine osnovice za obračun plaće utvrđene u skladu s članom 7.
  ovog zakona.'
* st. 3: 'Izuzetno od odredbi iz stava (2) ovog člana, kada to zahtijevaju specifični uslovi vezani za osiguranje pojedinih izabranih i imenovanih lica, visina naknade za zakup objekata utvrđuje se posebnim
  ugovorom sa zakupodavcem.'

Odluka … na troškove smještaja, naknadu za odvojeni život i naknadu za privremeno raspoređivanje (42/12, 78/12, 51/13, 68/18, 79/22, 24/23):
* čl. 16 st. 1: an officer temporarily transferred under čl. 64 of the police law to guard a protected person, whose home is more than 80 km from the present place of work, has an allowance of 300,00 KM for
  separate life and of up to 60 % of the base for accommodation.
* čl. 16 st. 2: 'Izuzetno od odredaba stava (1) ovog člana, ukoliko je štićena ličnost smještena u objektu u kojem je cijena smještaja veća od iznosa naknade troškova smještaja na koju ima pravo policijski
  službenik …, direktor Direkcije za koordinaciju policijskih tijela može utvrditi pravo na naknadu troškova smještaja u iznosu većem od iznosa utvrđenog u stavu (1) ovog člana.' St. 3: the director is to
  keep the costs down, for example with two officers in one room. No upper limit.
* čl. 17 st. 1, 2: no accommodation costs with an official car for daily travel or with the transport allowance for it; čl. 18 st. 5: a rent under the limit is paid as it is.

**Whom PL čl. 37 st. 3 covers.** It can be read (a) only for the accommodation of the protected persons, or (b) also for a guard who has to live in the same building, since it names the reason and not the
person. Here (a): the Council of Ministers carried st. 3 out by the decision 10/10, which covers only the elected and appointed persons, and čl. 11 of the accommodation decision sends to that one for them,
while the decision on the guards cites čl. 37 st. 1 in its preamble and not st. 3. An inference. The result does not rest on it alone: under (b) the exception asks that the security conditions require the lease,
and the decision asks only that the protected person's building is dearer, so the cases in which they do not require it collide still (`conflict_also_if_guards_covered`); the others do not
(`no_collision_where_required`).

**The accommodation part alone** is compared with the base. The sum with the 300,00 KM is the question of BIH-2578.
-/

namespace BihLaw.Findings.Bih2579

open BihLaw

/-- A month of accommodation that an institution of BiH pays. Amounts in fening. -/
structure Stay where
  /-- a police officer temporarily transferred under čl. 64 of the police law to guard a protected person; otherwise another person with a right under PL čl. 37 -/
  guard : Bool
  /-- an elected or appointed person under protection, for whom PL čl. 37 st. 3 was carried out by 10/10 -/
  protectedPerson : Bool
  /-- home to the present place of work -/
  distanceKm : Nat
  /-- an official car for daily travel, or the transport allowance for it (čl. 17 st. 1, 2) -/
  travelsDaily : Bool
  /-- the pay base that applies in the month -/
  base : Nat
  /-- what accommodation costs in the building where the guarded person is housed -/
  buildingPrice : Nat
  /-- what the accommodation in question costs -/
  cost : Nat
  deriving Repr

def decisionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o načinu i postupku ostvarivanja prava zaposlenih u institucijama Bosne i Hercegovine na troškove smještaja, naknadu za odvojeni život i naknadu za privremeno raspoređivanje",
    gazette := "Službeni glasnik BiH 42/12, 78/12, 51/13, 68/18, 79/22, 24/23", article := article }

/-- Accommodation decision čl. 16 st. 2 (quoted above): the director may set an amount above 60 % of the base, up to what the accommodation costs.
Conditions: those of st. 1, and a building dearer than the officer's amount under st. 1. Exception: čl. 17 st. 1, 2. -/
def decision : Norm Stay Nat :=
  { source := decisionSource "čl. 16 st. 2"
    scope := fun s => s.guard = true ∧ 80 < s.distanceKm ∧ 60 * s.base < 100 * s.buildingPrice
    exceptions := [{ source := decisionSource "čl. 17 st. 1, 2", holds := fun s => s.travelsDaily = true }]
    deontic := .permission fun s paid => 60 * s.base < 100 * paid ∧ paid ≤ s.cost }

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
    article := article }

/-- PL čl. 37 st. 2 (quoted above): an accommodation allowance is at most the base. Exception: st. 3, for the protected persons themselves. -/
def law : Norm Stay Nat :=
  { source := lawSource "čl. 37 st. 2"
    enacted := 20080701
    scope := fun _ => True
    exceptions := [{ source := lawSource "čl. 37 st. 3", holds := fun s => s.protectedPerson = true }]
    deontic := .duty fun s paid => paid ≤ s.base }

theorem decision_applies (s : Stay) (hs : decision.scope s) (ht : s.travelsDaily = false) : decision.applies s := by
  refine ⟨hs, ?_⟩
  intro e he
  rw [List.mem_singleton.1 he]
  show ¬ s.travelsDaily = true
  rw [ht]
  decide

/-- Every month under čl. 16 st. 2 in which the officer's accommodation costs more than the base is a case of the collision. -/
theorem collide_of_rule (s : Stay) (hs : decision.scope s) (ht : s.travelsDaily = false) (hp : s.protectedPerson = false) (hc : s.base < s.cost) :
    Collide decision law s := by
  refine ⟨decision_applies s hs ht, ⟨trivial, ?_⟩, s.cost, ⟨by omega, Nat.le_refl _⟩, ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    show ¬ s.protectedPerson = true
    rw [hp]
    decide
  · show ¬ s.cost ≤ s.base
    omega

/-- In 2026 an officer whose home is 200 km away guards a person housed in a building where accommodation costs 1.200,00 KM a month, and lives there too. The base is 690,86 KM. -/
def witness : Stay :=
  { guard := true, protectedPerson := false, distanceKm := 200, travelsDaily := false, base := 69086, buildingPrice := 120000, cost := 120000 }

theorem witness_scope : decision.scope witness := ⟨rfl, by decide, by decide⟩

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The building is dearer than 60 % of the base, so the decision lets the director set the full 1.200,00 KM; the law stops at 690,86 KM. The decision stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_of_rule witness witness_scope rfl rfl (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness := by
  have hc := collide_of_rule witness witness_scope rfl rfl (by decide)
  exact (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-- The base of 2027, 785,50 KM, changes nothing. -/
theorem collide_2027 : Collide decision law { witness with base := 78550 } :=
  collide_of_rule _ ⟨rfl, by decide, by decide⟩ rfl rfl (by decide)

/-! ## The wide reading of čl. 37 st. 3, and other controls -/

/-- Reading (b): st. 3 covers whoever's accommodation the security conditions require. `required` is left open: the law does not say when they do. -/
def lawWide (required : Stay → Prop) : Norm Stay Nat :=
  { law with exceptions := [{ source := lawSource "čl. 37 st. 3", holds := required }] }

/-- Whatever 'zahtijevaju specifični uslovi' means: if they do not require the officer's stay in the witness, for example because the officer does not work there at night, the two collide. -/
theorem conflict_also_if_guards_covered (required : Stay → Prop) (h : ¬ required witness) : GenuineConflict decision (lawWide required) := by
  have hc := collide_of_rule witness witness_scope rfl rfl (by decide)
  refine ⟨witness, ⟨hc.1, ⟨trivial, ?_⟩, hc.2.2⟩, unsettled_of_rank_ne (fun h => nomatch h) (fun h => h) (fun h => h)⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact h

/-- Where they do require it, st. 3 lifts the limit and nothing collides. -/
theorem no_collision_where_required (required : Stay → Prop) (s : Stay) (h : required s) : ¬ Collide decision (lawWide required) s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Accommodation that costs no more than the base. -/
theorem no_collision_up_to_base (s : Stay) (h : s.cost ≤ s.base) : ¬ Collide decision law s := by
  intro ⟨_, _, paid, ⟨_, h2⟩, hn⟩
  apply hn
  show paid ≤ s.base
  omega

/-- The reading not taken: the decision's power ends at the law's limit, though its words name none. -/
def decisionWithinLaw : Norm Stay Nat :=
  { decision with deontic := .permission fun s paid => 60 * s.base < 100 * paid ∧ paid ≤ s.cost ∧ paid ≤ s.base }

theorem no_collision_if_within_law (s : Stay) : ¬ Collide decisionWithinLaw law s :=
  fun ⟨_, _, _, h, hn⟩ => hn h.2.2

end BihLaw.Findings.Bih2579
