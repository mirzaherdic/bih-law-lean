import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3090: money aid for a second injury at work or serious illness: due in each case (SBK law on pay and fees čl. 34 st. 3) vs once in the whole service, once for each family member (SBK decree on allowances čl. 9)

Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 12/25) and Uredba o
naknadama koje nemaju karakter plate i dodatku na platu (2/26). Formalized in MH-2131.

The texts.
* Law čl. 34 st. 3: 'U slučaju ozljede na radu ili teške bolesti državnog službenika ili namještenika ili člana njegove uže porodice
  isplaćuje se jednokratna novčana pomoć.' St. 4: 'Iznos i način ostvarivanja naknade iz stava (3) ovog člana, utvrđuje, uredbom, Vlada
  Kantona, u skladu sa Kolektivnim ugovorom.'
* Decree čl. 9 st. 1: 'Pravo na jednokratnu naknadu u slučaju invalidnosti, ozljede na radu ili teške bolesti, državni službenik ili
  namještenik može ostvariti jedanput (za svaki od ovih slučajeva po jednom) za vrijeme provedeno na radu u kantonalni organima.' St. 2:
  'Pravo na jednokratnu naknadu u slučaju invalidnosti ili teške bolesti člana uže porodice državni službenik ili namještenik može
  ostvariti jedanput po jednom članu uže porodice.'

Readings the proof rests on. All are inferences; the other reading of each is a control.
* 'Jednokratna' means one payment for one event, not one in a lifetime: the law pays 'u slučaju', and its čl. 30 st. 2 gives a
  'jednokratna novčana naknada' for the 'trećeg i svakog sljedećeg djeteta', so to one parent more than once (`no_collision_if_once_for_person`).
* 'Način ostvarivanja' does not cover conditions of the right: the law names the two apart ('na način i pod uslovima utvrđenim u članovima
  34. i 35. ovog Zakona', čl. 15; also čl. 38 st. 2 and 41) (`no_collision_if_conditions_left_to_decree`).
* 'Za svaki od ovih slučajeva po jednom' (decree čl. 9 st. 1) means the three kinds listed, not every event: otherwise 'jedanput … za vrijeme
  provedeno na radu' would add nothing to čl. 7 tač. e (`no_collision_if_each_event`). St. 2 has no such words (`conflict_member`).

What does not decide it. The law is above the decree, and no clause has the law give way.
-/

namespace BihLaw.Findings.Bih3090

open BihLaw

/-- The kinds of case the decree lists (čl. 9 st. 1). -/
inductive Kind where
  | disability
  | injuryAtWork
  | seriousIllness
  deriving DecidableEq, Repr

/-- A request for the aid by a civil servant or employee of a cantonal body. -/
structure Case where
  kind : Kind
  /-- the case is of a member of the immediate family; `false`: of the civil servant or employee -/
  ofMember : Bool
  /-- requested in time and proved as decree čl. 6, 7 tač. a to d and 8 ask -/
  requestedAndProved : Bool
  /-- the aid was already paid for this very event -/
  paidForThisEvent : Bool
  /-- the aid was already paid for another event of the same kind that befell the civil servant or employee -/
  paidForSameKind : Bool
  /-- the aid was already paid for an earlier disability or illness of the same family member -/
  paidForSameMember : Bool
  /-- the budget of the canton has funds planned for it (law čl. 3 tač. c) -/
  funds : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 12/25", article }

def decreeSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Uredba o naknadama koje nemaju karakter plate i dodatku na platu",
    gazette := "Službene novine Srednjobosanskog kantona 2/26", article }

/-- Law čl. 34 st. 3 (quoted above). Conditions encoded: an injury at work or a serious illness, of the civil servant or employee or of a
member of the immediate family (every `Case`); not yet paid for this event ('jednokratna'); requested and proved as the decree asks, which is
its 'način ostvarivanja' (st. 4); funds in the budget (čl. 3 tač. c). Compliant: the aid is paid. -/
def aidDue : Norm Case Bool :=
  { source := lawSrc "čl. 34 st. 3", enacted := 20251204,
    scope := fun c => (c.kind = .injuryAtWork ∨ c.kind = .seriousIllness) ∧ c.paidForThisEvent = false ∧
      c.requestedAndProved = true ∧ c.funds = true,
    deontic := .duty fun _ paid => paid = true }

/-- Decree čl. 9 st. 1 (quoted above). Conditions encoded: a case of the civil servant or employee, of any of the three kinds; the aid was
already paid for a case of the same kind. Compliant: the aid is not paid. -/
def refusedSecond : Norm Case Bool :=
  { source := decreeSrc "čl. 9 st. 1", enacted := 20260119,
    scope := fun c => c.ofMember = false ∧ c.paidForSameKind = true,
    deontic := .duty fun _ paid => paid = false }

/-- Decree čl. 9 st. 2 (quoted above). Conditions encoded: a disability or serious illness of a member of the immediate family; the aid was
already paid for that member. Compliant: the aid is not paid. -/
def refusedSameMember : Norm Case Bool :=
  { source := decreeSrc "čl. 9 st. 2", enacted := 20260119,
    scope := fun c => c.ofMember = true ∧ (c.kind = .disability ∨ c.kind = .seriousIllness) ∧ c.paidForSameMember = true,
    deontic := .duty fun _ paid => paid = false }

/-- An employee who had the aid for an injury at work in February 2026 is injured at work again in October 2026. -/
def secondInjury : Case :=
  { kind := .injuryAtWork, ofMember := false, requestedAndProved := true, paidForThisEvent := false, paidForSameKind := true,
    paidForSameMember := false, funds := true }

/-- An employee had the aid when a child had a malignant disease; later the same child needs surgery on the heart. -/
def secondIllnessOfChild : Case :=
  { kind := .seriousIllness, ofMember := true, requestedAndProved := true, paidForThisEvent := false, paidForSameKind := false,
    paidForSameMember := true, funds := true }

/-- The witness in words: an employee of a cantonal ministry was paid the aid for an injury at work and is injured at work again, in another
accident. The law pays the aid in the case of an injury at work; the decree gives it once for that kind of case in the whole time of work in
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
  { source := lawSrc "čl. 34 st. 3",
    holds := fun c => (c.ofMember = false ∧ c.paidForSameKind = true) ∨ (c.ofMember = true ∧ c.paidForSameMember = true) }

theorem no_collision_if_once_for_person (c : Case) :
    ¬ Collide { aidDue with exceptions := [onceForPerson] } refusedSecond c ∧
      ¬ Collide { aidDue with exceptions := [onceForPerson] } refusedSameMember c :=
  ⟨fun h => h.1.2 _ (List.mem_singleton.2 rfl) (Or.inl h.2.1.1),
    fun h => h.1.2 _ (List.mem_singleton.2 rfl) (Or.inr ⟨h.2.1.1.1, h.2.1.1.2.2⟩)⟩

/-- Čl. 34 st. 4 read as leaving conditions of the right to the decree: the law then makes room for both limits of čl. 9. -/
def leftToDecree : Exception Case :=
  { source := lawSrc "čl. 34 st. 4", holds := fun c => refusedSecond.scope c ∨ refusedSameMember.scope c }

theorem no_collision_if_conditions_left_to_decree (c : Case) :
    ¬ Collide { aidDue with exceptions := [leftToDecree] } refusedSecond c ∧
      ¬ Collide { aidDue with exceptions := [leftToDecree] } refusedSameMember c :=
  ⟨fun h => h.1.2 _ (List.mem_singleton.2 rfl) (Or.inl h.2.1.1),
    fun h => h.1.2 _ (List.mem_singleton.2 rfl) (Or.inr h.2.1.1)⟩

/-- Decree čl. 9 st. 1 with its words in brackets read as once for every event. -/
def refusedSameEvent : Norm Case Bool :=
  { refusedSecond with scope := fun c => c.ofMember = false ∧ c.paidForThisEvent = true }

theorem no_collision_if_each_event (c : Case) : ¬ Collide aidDue refusedSameEvent c :=
  fun h => Bool.noConfusion (h.1.1.2.1.symm.trans h.2.1.1.2)

end BihLaw.Findings.Bih3090
