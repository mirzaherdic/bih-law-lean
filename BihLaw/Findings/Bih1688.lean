import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1688: company that lets a person without the right to drive use its vehicle, 1.000–8.000 KM (čl. 233 st. 1 tač. 15) vs 500–5.000 KM (čl. 234 st. 1 tač. 16)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1248.

Modelling choices.
* Both points punish the breach of one rule, today čl. 172 st. 5 ('Vlasnik, odnosno nosilac prava raspolaganja vozilom ne smije dozvoliti da vozilom …
  upravlja lice koje nema pravo upravljati tim vozilom …'), in the same words: one misdemeanour (on two: `no_collision_if_two`).
* Čl. 234 tač. 16 cites 'član 172. stav (3)', now the learner driver. In 6/06 the owner's duty was st. 3 and both points cited it. 48/10
  moved it to st. 5 and struck 'stav (3)' in čl. 233 tač. 15 only. So the citation is a leftover, and the words of the point, which name no learner,
  decide. If it did limit the point to learners, čl. 234 would be the narrower rule (`settled_if_learners_only`).
* Čl. 234 tač. 16 begins 'upravlja vozilom, ili dozvoli, ili naredi'. Both points address 'preduzeće ili drugo pravno lice', and a legal person does not
  drive: 'vozač je lice koje na putu upravlja vozilom' (čl. 9 tač. 79), and the right to drive takes age, health and an exam (čl. 184 st. 1). The words
  have a case only for the self-employed person of st. 2. For a legal person the conditions of the two points are therefore the same; so they are if the alternatives are compared one by one. If a company
  'drove' through its director and the points were compared whole, čl. 233 would be the narrower rule (`settled_if_company_drives`).
* A range is read as bounding the court or the officer who issues the order and as leaving them the amount within it (as in BIH-0096): the ranges
  overlap at 1.000 to 5.000 KM, and read only as duties they could both be met there. The amount used, 7.000 KM, lies above the lower
  range's ceiling, so a rule on mitigation (state Zakon o prekršajima čl. 8 st. 2, the law of the court) does not reach it.
* The responsible person is fined alike in both articles (100 to 300 KM), so only the company's fine is in issue.
-/

namespace BihLaw.Findings.Bih1688

open BihLaw

/-- What the company does with its vehicle. -/
inductive Act where
  | orders
  | allows
  /-- Drives it itself, through its director. -/
  | drives
  deriving DecidableEq, Repr

/-- A legal person and the driver of its motor vehicle. -/
structure Case where
  act : Act
  /-- The driver has no right to drive a motor vehicle, or none for its category. -/
  noRight : Bool
  /-- The driver is a learner (čl. 172 st. 3) without an instructor. -/
  learner : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 233 st. 1 tač. 15: 'Novčanom kaznom u iznosu od 1.000,00 KM do 8.000,00 KM kaznit će se za prekršaj preduzeće ili drugo pravno lice ako: …
naredi ili dozvoli da njegovim vozilom upravlja lice koje nema pravo upravljati motornim vozilom ili nema pravo upravljati vozilom one kategorije u
koju se ubraja vozilo (član 172.);'. Conditions encoded: orders or allows, a driver without the right. Allowed: 1.000 to 8.000 KM. -/
def fine233 : Norm Case Nat :=
  { source := src "čl. 233 st. 1 tač. 15"
    scope := fun s => (s.act = .orders ∨ s.act = .allows) ∧ s.noRight = true
    deontic := .permission fun _ c => 1000 ≤ c ∧ c ≤ 8000 }

/-- Čl. 234 st. 1 tač. 16: 'Novčanom kaznom u iznosu od 500,00 KM do 5.000,00 KM kaznit će se za prekršaj preduzeće ili drugo pravno lice ako: …
upravlja vozilom, ili dozvoli, ili naredi da njegovim vozilom upravlja lice koje nema pravo upravljati motornim vozilom, ili nema pravo upravljati
vozilom one kategorije u koju se ubraja vozilo (član 172. stav (3));'. Conditions encoded: allows or orders, a driver without the right; that a legal
person itself drives has no case (above). Compliant: 500 to 5.000 KM. -/
def fine234 : Norm Case Nat :=
  { source := src "čl. 234 st. 1 tač. 16"
    scope := fun s => (s.act = .allows ∨ s.act = .orders) ∧ s.noRight = true
    deontic := .duty fun _ c => 500 ≤ c ∧ c ≤ 5000 }

/-- A company orders a worker without a driving licence to drive its van. -/
def witness : Case := { act := .orders, noRight := true, learner := false }

/-- The witness in words: a company orders a worker who has no driving licence to drive its van. Both points describe the offence in the same words.
7.000 KM is allowed by čl. 233 and above the ceiling of čl. 234. One act, no clause on priority, the same conditions. -/
theorem conflict : GenuineConflict fine233 fine234 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩,
      7000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => ⟨h.1.symm, h.2⟩, fun h => ⟨h.1.symm, h.2⟩⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Read as duties only, both ranges are met by a fine in the overlap. -/
theorem overlap : (1000 ≤ 3000 ∧ 3000 ≤ 8000) ∧ (500 ≤ 3000 ∧ 3000 ≤ 5000) := by decide

/-! ## Readings not taken -/

/-- Čl. 234 st. 1 tač. 16, if a company could itself drive. -/
def fine234Drives : Norm Case Nat :=
  { fine234 with scope := fun s => (s.act = .drives ∨ s.act = .allows ∨ s.act = .orders) ∧ s.noRight = true }

/-- Then čl. 233 is the narrower rule and prevails. -/
theorem settled_if_company_drives : Settled fine233 fine234Drives :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inr h.1.symm, h.2⟩, { witness with act := .drives }, ⟨Or.inl rfl, rfl⟩,
      fun h => by rcases h.1 with h | h <;> exact absurd h (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 234 st. 1 tač. 16, if its citation limited it to learners. -/
def fine234Learners : Norm Case Nat :=
  { fine234 with scope := fun s => fine234.scope s ∧ s.learner = true }

/-- Then čl. 234 is the narrower rule and prevails for them; the witness is not under it. -/
theorem settled_if_learners_only : Settled fine234Learners fine233 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1.symm, h.1.2⟩, witness, ⟨Or.inl rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two misdemeanours

State Zakon o prekršajima (41/07 to 65/20) čl. 21 st. 1: 'Ukoliko okrivljeni, jednom ili sa više radnji, počini više prekršaja, novčana
kazna bit će utvrđena za svaki pojedini prekršaj …'. It presupposes several misdemeanours. Here both points punish
the breach of the same paragraph in the same words, so there is one; the finding rests on that. -/

/-- A fine fixed for one of two misdemeanours: `underHigher` tells which point it is fixed under. -/
structure Fixing where
  underHigher : Bool
  amount : Nat

/-- The higher fine, bounding only the fine for its own misdemeanour. -/
def higherIfTwo : Norm Case Fixing :=
  { source := fine233.source
    scope := fine233.scope
    deontic := .permission fun _ f => f.underHigher = true ∧ 1000 ≤ f.amount ∧ f.amount ≤ 8000 }

/-- The lower one, bounding only the fine for its own misdemeanour. -/
def lowerIfTwo : Norm Case Fixing :=
  { source := fine234.source
    scope := fine234.scope
    deontic := .duty fun _ f => f.underHigher = false → 500 ≤ f.amount ∧ f.amount ≤ 5000 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide higherIfTwo lowerIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih1688
