import BihLaw.Defeasible

/-!
# BIH-3804: lowest fine for a natural person at a peaceful assembly in the Brčko Distrikt: 20 KM (Zakon o mirnom okupljanju čl. 29 st. 3, 4, čl. 30) vs no fine for a natural person below 30 KM (Zakon o prekršajima Brčko distrikta BiH čl. 12 st. 4)

Formalized in MH-2660, on the shape of BIH-3737 (RS).

* Assembly law (29/20, adopted 29. 7. 2020) čl. 29 st. 3: 'Za prekršaj iz stava 1 ovog člana kaznit će se fizičko lice organizator mirnog okupljanja novčanom kaznom od 20,00 KM do 500,00 KM.'
* čl. 29 st. 4: 'Novčanom kaznom od 20,00 KM do 500,00 KM kaznit će se za prekršaj voditelj ako postupi suprotno članu 19 stavu 3 ovog zakona.' The leader is 'fizičko lice određeno od organizatora' (čl. 19 st. 2).
* čl. 30: 'Novčanom kaznom od 20,00 KM do 100,00 KM kaznit će se za prekršaj redar ako postupi suprotno članu 20 stavovima 2 i 3 ovog zakona.' The steward is a 'fizičko lice' too (čl. 20 st. 1).
* Misdemeanour law ("ZP"; 24/07 with 29/16 and 6/22) čl. 12 st. 4: 'Novčana kazna za fizičko lice ne može se propisati u iznosu nižem od 30,00 KM, za odgovorno lice u pravnom licu i preduzetnika u iznosu nižem od 50,00 KM, a za pravno lice u
  iznosu nižem od 500,00 KM.' In 24/07 (then st. 3) the figure for a natural person was 20 KM.
* ZP čl. 12 st. 3: 'Kada sud utvrdi da postoje naročito olakšavajuće okolnosti …, sud može učiniocu ublažiti novčanu kaznu do visine propisane stavom 4 ovog člana.'

**When does the limit of 30 KM date from? 6/22** (adopted 9. 2. 2022), which changed the figure from 20 to 30 KM (docs/method/conflicts--fines-and-penalties.md: a figure is dated by the act that set it; the reverse case is BIH-3738). In 2020
the assembly law's fines met the limit then in force (`no_conflict_before_2022`).

**Does čl. 12 st. 4, worded for whoever lays a fine down, reach the power to fine under an older law? Read here: yes.** St. 3 makes the same amount the bound of the fine the court imposes: with specially mitigating circumstances it may go down
to 30 KM and no lower. If the limit did not reach the unmitigated fine, that fine could be 20 KM and the mitigated one not. And since no law binds later laws, st. 4 would otherwise limit no law. This is an inference: the ZP has no clause on
contrary laws (čl. 93 st. 2 ends only those on procedure before other bodies) and no order to align them, and čl. 4 speaks to the Assembly. If st. 4 speaks to the legislator only, nothing collides (`no_conflict_if_legislator_only`).

Modelling choices. Conduct: the fine imposed, in KM, for a misdemeanour committed after 6/22 entered into force. A range is a permission to fix any amount in it. No mitigating circumstances. From 30 KM up both laws agree (`shared_amounts`).

Priority: one order and rank, no clause. The assembly law is narrower and earlier, the limit general and later: the principles point opposite ways.
-/

namespace BihLaw.Findings.Bih3804

/-- The classes of offender of ZP čl. 12 st. 4. -/
inductive Offender where
  /-- 'Fizičko lice' who is not an entrepreneur. -/
  | natural
  | entrepreneur
  /-- 'Odgovorno lice u pravnom licu'. -/
  | responsible
  | legal
  deriving Repr, DecidableEq

/-- The roles the assembly law fines from 20 KM. -/
inductive Role where
  | organiser
  /-- 'Voditelj'. -/
  | leader
  /-- 'Redar'. -/
  | steward
  deriving Repr, DecidableEq

/-- A misdemeanour laid down by a law of the District, before the court. -/
structure Case where
  offender : Offender
  /-- The offender's role at a peaceful assembly, if any. -/
  role : Option Role
  /-- A breach the assembly law fines in that role: čl. 29 st. 1 a) to c) (organiser), čl. 19 st. 3 (leader), čl. 20 st. 2 and 3 (steward). -/
  assemblyBreach : Bool
  deriving Repr, DecidableEq

def Role.article : Role → String
  | .organiser => "čl. 29 st. 3"
  | .leader => "čl. 29 st. 4"
  | .steward => "čl. 30"

/-- The highest fine for each role, in KM. -/
def Role.highest : Role → Nat
  | .organiser => 500
  | .leader => 500
  | .steward => 100

/-- Assembly law čl. 29 st. 3, st. 4 and čl. 30 (quoted above). Conditions: a natural person in that role; a breach listed for it. Allowed: from 20 KM to the highest fine. Dated by the last day on which an act published in 2020 can have entered
into force on the eighth day, since the day of publication was not found. -/
def fineRange (r : Role) : Norm Case Nat :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o mirnom okupljanju",
                gazette := "Službeni glasnik Brčko distrikta BiH 29/20", article := r.article }
    enacted := 20210108
    scope := fun c => c.offender = .natural ∧ c.role = some r ∧ c.assemblyBreach = true
    deontic := .permission fun _ f => 20 ≤ f ∧ f ≤ r.highest }

/-- The lowest fine of čl. 12 st. 4 for each class, in KM. -/
def lowest : Offender → Nat
  | .natural => 30
  | .entrepreneur => 50
  | .responsible => 50
  | .legal => 500

/-- ZP čl. 12 st. 4 (quoted above), read as reaching the court. Every misdemeanour. Compliant: no less than the class's lowest fine. Dated by the adoption of 6/22, the earliest day possible, since the day of publication was not found. -/
def floor : Norm Case Nat :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o prekršajima Brčko distrikta BiH",
                gazette := "Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22", article := "čl. 12 st. 4" }
    enacted := 20220209
    scope := fun _ => True
    deontic := .duty fun c f => lowest c.offender ≤ f }

/-- A natural person in the given role who commits a breach fined in it. -/
def witness (r : Role) : Case := { offender := .natural, role := some r, assemblyBreach := true }

theorem collide (r : Role) : Collide (fineRange r) floor (witness r) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
   20, ⟨by decide, by cases r <;> decide⟩, fun h => Nat.not_succ_le_self 29 (Nat.le_trans h (by decide))⟩

/-- The same for all three provisions: organiser, leader, steward. -/
theorem conflict_each (r : Role) : GenuineConflict (fineRange r) floor :=
  ⟨witness r, collide r,
   unsettled_specialis_posterior
     ⟨rfl, rfl, fun _ _ => trivial, { witness r with assemblyBreach := false }, trivial, fun h => Bool.noConfusion h.2.2⟩
     ⟨rfl, rfl, by cases r <;> decide, by cases r <;> decide, by cases r <;> decide⟩⟩

/-- The witness in words: a steward does not wear the marked vest (čl. 20 st. 3). The assembly law lets the court fine them 20 KM; under the misdemeanour law no fine for a natural person goes below 30 KM. The earlier special law and the later
general one point opposite ways. -/
theorem conflict : GenuineConflict (fineRange .steward) floor := conflict_each .steward

/-- A fine of 30 KM or more, within the range, keeps both laws. -/
theorem shared_amounts (r : Role) (f : Nat) (h : 30 ≤ f) (h' : f ≤ r.highest) :
    (20 ≤ f ∧ f ≤ r.highest) ∧ lowest (witness r).offender ≤ f :=
  ⟨⟨Nat.le_trans (by decide) h, h'⟩, h⟩

/-- The limit for a natural person before 6/22: 20 KM. The other classes, which the ranges do not reach, are left as they are now. -/
def floorBefore2022 : Norm Case Nat :=
  { floor with enacted := 20071231, deontic := .duty fun c f => (if c.offender = .natural then 20 else lowest c.offender) ≤ f }

theorem no_conflict_before_2022 (r : Role) : ¬ GenuineConflict (fineRange r) floorBefore2022 := by
  intro ⟨c, ⟨ha, _, f, hf, hn⟩, _⟩
  apply hn
  show (if c.offender = .natural then 20 else lowest c.offender) ≤ f
  rw [if_pos ha.1.1]
  exact hf.1

/-- The reading not taken: čl. 12 st. 4 asks nothing of the court. -/
def floorForLegislator : Norm Case Nat := { floor with deontic := .duty fun _ _ => True }

theorem no_conflict_if_legislator_only (r : Role) : ¬ GenuineConflict (fineRange r) floorForLegislator :=
  fun ⟨_, ⟨_, _, _, _, hn⟩, _⟩ => hn trivial

end BihLaw.Findings.Bih3804
