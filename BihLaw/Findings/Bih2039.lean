import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2039: an adult may be charged for acquiring secondary education (Brčko Zakon o obrazovanju odraslih čl. 57 st. 3), secondary education is free (Statut čl. 15 st. 1)

Formalized in MH-1468.

Zakon o obrazovanju odraslih u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 50/18):
* čl. 57 st. 3: 'Za sticanje ostalih vidova obrazovanja i osposobljavanja odraslih troškove obrazovanja snose polaznici programa obrazovanja,
  poslodavci, zavod, odnosno službe za zapošljavanje ili druga zainteresovana pravna i fizička lica.'
* 'ostalih': st. 1 is about 'sticanje osnovnog obrazovanja'; st. 2 makes the employment service bear the costs of the unemployed persons it
  sends to a programme; st. 4: 'Lica mlađa od 18 godina ne mogu biti nosioci troškova programa obrazovanja izuzev u slučajevima propisanim ovim
  zakonom.'
* čl. 9 st. 2 tač. b: formal adult education covers the programme 'za sticanje srednjeg obrazovanja'; st. 1: in public or private institutions.
* čl. 2 tač. p: adults are 'lica starija od 15 godina života koja nisu završila osnovno obrazovanje, odnosno lica starija od 17 godina života
  koja se obrazuju'.
* čl. 51 st. 2 tač. c: the contract with the learner states 'visini školarine'. čl. 58 st. 2: the budget 'mogu' provide funds for adults'
  secondary education programmes.

Statut Brčko distrikta Bosne i Hercegovine (17/08, 39/09, 40/26) čl. 15 st. 1: 'Svako lice u Distriktu ima jednako pravo na obrazovanje bez
diskriminacije. Osnovno obrazovanje je obavezno i besplatno. Srednjoškolsko obrazovanje je besplatno, i može biti obavezno …'; st. 2 allows
private schools.

Modelling choices.
* Čl. 57 st. 3 lists alternative bearers, so it is no duty of the learner to pay (as BIH-0378 found). It does let the learner be the one who
  bears the costs: a permission to charge. An employer or the budget may pay instead, which would honour both; what
  collides is the permission.
* The Statute is taken for schools founded by the District only. Adults acquire secondary education there too (school law čl. 12 st. 3, 5).
* `Reading`: the Statute's words name no age and no way of attending. If 'srednjoškolsko obrazovanje' meant the regular schooling of the young
  only, nothing would collide (`no_collision_regularOnly`). The text has no such limit.
-/

namespace BihLaw.Findings.Bih2039

/-- What the programme is for (čl. 9 st. 2; the rest under `other`). -/
inductive Programme where
  | primary
  | secondary
  | other
  deriving Repr, DecidableEq

structure Learner where
  programme : Programme
  /-- Completed years of age. -/
  age : Nat
  /-- Has completed primary education. -/
  primaryDone : Bool
  /-- Attends as a regular pupil, not as an adult learner. -/
  regularPupil : Bool
  /-- The school was founded by the District. -/
  districtSchool : Bool
  /-- An unemployed person sent by the employment service under čl. 57 st. 2. -/
  sentByService : Bool
  deriving Repr

inductive Reading where
  /-- As written: secondary education, whoever acquires it. -/
  | asWritten
  /-- Regular schooling only. -/
  | regularOnly
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o obrazovanju odraslih u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 50/18", article := article }

def statuteSource : Source :=
  { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)",
    article := "čl. 15 st. 1" }

/-- Čl. 57 st. 2: the employment service bears the costs of those it sends. -/
def serviceBears : Exception Learner :=
  { source := lawSource "čl. 57 st. 2", holds := fun l => l.sentByService = true }

/-- Čl. 57 st. 4: persons under 18 cannot bear the costs. -/
def under18 : Exception Learner :=
  { source := lawSource "čl. 57 st. 4", holds := fun l => l.age < 18 }

/-- Čl. 57 st. 3 with čl. 2 tač. p and čl. 9 st. 2: 'troškove obrazovanja snose polaznici programa obrazovanja, poslodavci, … ili druga
zainteresovana pravna i fizička lica'. Conditions encoded: an adult learner, in a programme other than for primary education. Exceptions:
čl. 57 st. 2 and st. 4. Allowed: charging the learner the costs of education. -/
def mayCharge : Norm Learner Bool :=
  { source := lawSource "čl. 57 st. 3"
    scope := fun l => l.regularPupil = false ∧ l.programme ≠ .primary ∧ ((15 ≤ l.age ∧ l.primaryDone = false) ∨ 17 ≤ l.age)
    exceptions := [serviceBears, under18]
    deontic := .permission fun _ charged => charged = true }

/-- Statut čl. 15 st. 1: 'Osnovno obrazovanje je obavezno i besplatno. Srednjoškolsko obrazovanje je besplatno'. Conditions encoded: primary or
secondary education in a school founded by the District; on `.regularOnly` also a regular pupil. Compliant: the learner is not charged. -/
def free (r : Reading) : Norm Learner Bool :=
  { source := statuteSource
    scope := fun l => l.districtSchool = true ∧ (l.programme = .primary ∨ l.programme = .secondary) ∧ (r = .regularOnly → l.regularPupil = true)
    deontic := .duty fun _ charged => charged = false }

/-- An employed adult of 30 who has only primary education enrols in a District secondary school's programme for acquiring secondary education. -/
def witness : Learner := ⟨.secondary, 30, true, false, true, false⟩

theorem mayCharge_applies : mayCharge.applies witness := by
  refine ⟨⟨rfl, fun h => Programme.noConfusion h, .inr (by decide)⟩, ?_⟩
  intro e he
  simp only [mayCharge, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with h | h <;> subst h <;> simp [serviceBears, under18, witness]

/-- The witness is 30, employed, not sent by the employment service, and acquires secondary education in a District school. Čl. 57 st. 3 lets the
school charge the learner; the Statute makes secondary education free. The acts have different ranks and neither yields. -/
theorem conflict : GenuineConflict mayCharge (free .asWritten) :=
  ⟨witness, ⟨mayCharge_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, .inr rfl, fun h => Reading.noConfusion h⟩,
      ⟨true, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If the Statute spoke of regular schooling only, the norms would never meet. -/
theorem no_collision_regularOnly (l : Learner) : ¬ Collide mayCharge (free .regularOnly) l := by
  intro ⟨⟨⟨hr, _⟩, _⟩, ⟨⟨_, _, hs⟩, _⟩, _⟩
  have h := hs rfl
  rw [hr] at h
  exact Bool.noConfusion h

/-- Control: a learner under 18 cannot be charged (čl. 57 st. 4). -/
theorem no_collision_under18 : ¬ Collide mayCharge (free .asWritten) { witness with age := 17 } :=
  not_collide_of_defeated_left ⟨under18, by simp [mayCharge], show 17 < 18 by decide⟩

end BihLaw.Findings.Bih2039
