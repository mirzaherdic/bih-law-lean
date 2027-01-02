import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3241: money aid for a second injury at work or severe illness of a police officer of Srednjobosanski kanton: due in each case (SBK police pay law čl. 16 st. 3) vs once in the whole service, once for each family member (SBK decree on police allowances čl. 20 st. 6, 7)

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26; čl. 16
as replaced by 8/26 čl. 2, in force 4. 8. 2026) and Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika
Srednjobosanskog kantona (13/26). Formalized in MH-2238; the twin for civil servants and employees is BIH-3090.

The texts.
* Law čl. 16 st. 1: 'U slučaju teške invalidnosti policijskog službenika ili člana njegove uže porodice, isplaćuje se jednokratna novčana pomoć.' St. 3: 'U
  slučaju ozljede na radu ili teške bolesti policijskog službenika ili člana njegove uže porodice isplaćuje se jednokratna novčana pomoć.' St. 2 and 4:
  'Iznos i način ostvarivanja naknade … utvrđuje uredbom Vlada Kantona, u skladu s Kolektivnim ugovorom.'
* Decree čl. 20 st. 6: 'Pravo na jednokratnu naknadu u slučaju invalidnosti, povrede na radu ili teške bolesti policijski službenik može ostvariti
  jedanput (za svaki od ovih slučajeva pojednom) za vrijeme provedeno na radu u kantonalnim organima.' St. 7: 'Pravo na jednokratnu naknadu u slučaju
  invalidnosti ili teške bolesti člana uže porodice policijski službenik može ostvariti jedanput po jednom članu uže porodice.'

Readings the proof rests on. All are inferences; the other reading of each is a control.
* 'Jednokratna' means one payment for one event, not one in a lifetime: the law pays 'u slučaju', and its čl. 15 st. 2, written by the same amending law
  8/26, gives a 'jednokratna novčana naknada' for the 'trećeg i svakog sljedećeg djeteta', so to one parent more than once
  (`no_collision_if_once_for_person`).
* 'Način ostvarivanja' (law čl. 16 st. 2, 4) does not cover conditions of the right: where the law leaves conditions to the Government it says so ('Uvjeti za
  ostvarivanje naknade … i iznos naknade', čl. 27 st. 2). Against: the heading of čl. 31 is 'Propis o uvjetima i postupku ostvarivanja naknada', though
  its text has only 'o načinu ostvarivanja prava' and the amount. Both paragraphs of čl. 16 also bind the decree to the collective agreement, whose čl. 48
  has no such limit (`no_collision_if_conditions_left_to_decree`).
* 'Za svaki od ovih slučajeva pojednom' (decree čl. 20 st. 6) means the three kinds listed, not every event: otherwise 'jedanput … za vrijeme provedeno na
  radu' would add nothing to čl. 19 tač. e (`no_collision_if_each_event`). St. 7 has no such words (`conflict_member`).

What does not decide it. The law is above the decree, and no clause has the law give way.
-/

namespace BihLaw.Findings.Bih3241

open BihLaw

/-- The kinds of case the decree lists (čl. 20 st. 6). -/
inductive Kind where
  | disability
  | injuryAtWork
  | seriousIllness
  deriving DecidableEq, Repr

/-- A request for the aid by a police officer of the canton. -/
structure Case where
  kind : Kind
  /-- the case is of a member of the immediate family; `false`: of the police officer -/
  ofMember : Bool
  /-- requested in time and proved as decree čl. 7, 19 tač. a to d and 20 st. 1 to 5 ask -/
  requestedAndProved : Bool
  /-- the aid was already paid for this very event -/
  paidForThisEvent : Bool
  /-- the aid was already paid for another event of the same kind that befell the police officer -/
  paidForSameKind : Bool
  /-- the aid was already paid for an earlier disability or illness of the same family member -/
  paidForSameMember : Bool
  /-- the budget of the canton has funds planned for it (law čl. 4 tač. c) -/
  funds : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26", article }

def decreeSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Uredba o načinu ostvarivanja prava na naknade i dodatke na platu policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 13/26", article }

/-- Law čl. 16 st. 3 (quoted above). Conditions encoded: an injury at work or a serious illness, of the police officer or of a
member of the immediate family (every `Case`); not yet paid for this event ('jednokratna'); requested and proved as the decree asks, which is
its 'način ostvarivanja' (st. 4); funds in the budget (čl. 4 tač. c). Compliant: the aid is paid. -/
def aidDue : Norm Case Bool :=
  { source := lawSrc "čl. 16 st. 3", enacted := 20260804,
    scope := fun c => (c.kind = .injuryAtWork ∨ c.kind = .seriousIllness) ∧ c.paidForThisEvent = false ∧
      c.requestedAndProved = true ∧ c.funds = true,
    deontic := .duty fun _ paid => paid = true }

/-- Decree čl. 20 st. 6 (quoted above). Conditions encoded: a case of the police officer, of any of the three kinds; the aid was
already paid for a case of the same kind. Compliant: the aid is not paid. -/
def refusedSecond : Norm Case Bool :=
  { source := decreeSrc "čl. 20 st. 6", enacted := 20261030,
    scope := fun c => c.ofMember = false ∧ c.paidForSameKind = true,
    deontic := .duty fun _ paid => paid = false }

/-- Decree čl. 20 st. 7 (quoted above). Conditions encoded: a disability or serious illness of a member of the immediate family; the aid was
already paid for that member. Compliant: the aid is not paid. -/
def refusedSameMember : Norm Case Bool :=
  { source := decreeSrc "čl. 20 st. 7", enacted := 20261030,
    scope := fun c => c.ofMember = true ∧ (c.kind = .disability ∨ c.kind = .seriousIllness) ∧ c.paidForSameMember = true,
    deontic := .duty fun _ paid => paid = false }

/-- A police officer who had the aid for an injury at work is injured at work again in December 2026. -/
def secondInjury : Case :=
  { kind := .injuryAtWork, ofMember := false, requestedAndProved := true, paidForThisEvent := false, paidForSameKind := true,
    paidForSameMember := false, funds := true }

/-- A police officer had the aid when a child had a malignant disease; later the same child needs surgery on the heart. -/
def secondIllnessOfChild : Case :=
  { kind := .seriousIllness, ofMember := true, requestedAndProved := true, paidForThisEvent := false, paidForSameKind := false,
    paidForSameMember := true, funds := true }

/-- The witness in words: a police officer was paid the aid for an injury at work and is injured at work again in December 2026, in
another accident. The law pays the aid in the case of an injury at work; the decree gives it once for that kind of case in the whole time of work in
the cantonal bodies, so the second request is refused. A bylaw against its law, and no clause by which either gives way. -/
theorem conflict : GenuineConflict aidDue refusedSecond :=
  ⟨secondInjury,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a second, different serious illness of one child, under st. 2. -/
theorem conflict_member : GenuineConflict aidDue refusedSameMember :=
  ⟨secondIllnessOfChild,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls: the readings not taken -/

/-- 'Jednokratna' read as once for a person and kind of case, and once for a family member. -/
def onceForPerson : Exception Case :=
  { source := lawSrc "čl. 16 st. 3",
    holds := fun c => (c.ofMember = false ∧ c.paidForSameKind = true) ∨ (c.ofMember = true ∧ c.paidForSameMember = true) }

theorem no_collision_if_once_for_person (c : Case) :
    ¬ Collide { aidDue with exceptions := [onceForPerson] } refusedSecond c ∧
      ¬ Collide { aidDue with exceptions := [onceForPerson] } refusedSameMember c :=
  ⟨fun h => h.1.2 _ (List.mem_singleton.2 rfl) (Or.inl h.2.1.1),
    fun h => h.1.2 _ (List.mem_singleton.2 rfl) (Or.inr ⟨h.2.1.1.1, h.2.1.1.2.2⟩)⟩

/-- Čl. 16 st. 4 read as leaving conditions of the right to the decree: the law then makes room for both limits of čl. 20. -/
def leftToDecree : Exception Case :=
  { source := lawSrc "čl. 16 st. 4", holds := fun c => refusedSecond.scope c ∨ refusedSameMember.scope c }

theorem no_collision_if_conditions_left_to_decree (c : Case) :
    ¬ Collide { aidDue with exceptions := [leftToDecree] } refusedSecond c ∧
      ¬ Collide { aidDue with exceptions := [leftToDecree] } refusedSameMember c :=
  ⟨fun h => h.1.2 _ (List.mem_singleton.2 rfl) (Or.inl h.2.1.1),
    fun h => h.1.2 _ (List.mem_singleton.2 rfl) (Or.inr h.2.1.1)⟩

/-- Decree čl. 20 st. 6 with its words in brackets read as once for every event. -/
def refusedSameEvent : Norm Case Bool :=
  { refusedSecond with scope := fun c => c.ofMember = false ∧ c.paidForThisEvent = true }

theorem no_collision_if_each_event (c : Case) : ¬ Collide aidDue refusedSameEvent c :=
  fun h => Bool.noConfusion (h.1.1.2.1.symm.trans h.2.1.1.2)

end BihLaw.Findings.Bih3241
