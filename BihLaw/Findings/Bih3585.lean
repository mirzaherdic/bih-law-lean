import BihLaw.Findings.Bih3584

/-!
# BIH-3585: a member of the Governing Board of the Central Bank of BiH given a suspended sentence: the Presidency must remove them (Zakon o Centralnoj banci čl. 11 st. 1 tač. c) vs no legal consequence follows a suspended sentence (state Krivični zakon čl. 113 st. 2)

Formalized in MH-2454, with the shared model of BIH-3584 (`BihLaw/Findings/Bih3584.lean`: Krivični zakon, KZ, čl. 113–117 and 121, quoted there).

**The Central Bank law.** Zakon o Centralnoj banci Bosne i Hercegovine, Službeni glasnik BiH 1/97, in force 20. 6. 1997 (the bank's note; čl. 76), with its amendments to 32/07, none of which touched čl. 8 or 11
(the text of 32/07 was not found, `corpus/`).
* čl. 11 st. 1: 'Predsjednišvo Bosne i Hercegovine odstranit će iz Vijeća svakog člana: … c. koji je proglašen krivim za prestup za koji je bio, ili bi mogao biti, osuđen na kaznu zatvora bez mogućnosti
  plaćanja novčane kazne'. St. 3: 'Ni zbog jednog drugog razloga, član Upravnog vijeća ne može biti udaljen iz Vijeća.'
* čl. 8 st. 3: candidates are persons 'za koje ne postoji osnova da budu odstranjene po članu 11. ovog zakona'.

**KZ on the loss of a function.** Čl. 113 st. 1 (the loss of rights as a consequence of a conviction), čl. 114 st. 1 tač. a: 'prestanak vršenja određenih poslova ili funkcija u organima vlasti, privrednim
društvima ili u drugim pravnim osobama'; the bank is a legal person (Zakon o Centralnoj banci čl. 1 st. 2). Čl. 113 st. 2: none after a suspended sentence. After a sentence of prison a law may lay the loss down,
so there nothing collides (`no_collision_after_prison`).

**Readings.**
* 'Prestup', a word of a translated text, is read as a criminal offence: only for one can a person be sentenced to prison under the laws of BiH.
* 'Bez mogućnosti plaćanja novčane kazne' is about the offence: 'ili bi mogao biti'. Careless work in service, KZ čl. 224 st. 1, has prison from three months to five years and no fine; the replacement by a
  fine (čl. 42a) reaches only sentences up to one year, so a longer one could have been imposed.
* The removal is a legal consequence of the conviction. Tač. c asks for nothing but the finding of guilt and leaves the Presidency no choice. That the Presidency acts, while KZ consequences come 'po sili
  zakona' (čl. 113 st. 3), is read as the way the law is carried out. On the other reading nothing collides (`no_collision_if_not_consequence`).
* The duty ends with the deletion of the conviction (čl. 121 st. 7), in favour of no conflict.

**Priority.** One legal order and rank, two acts, no clause. Čl. 11 is special (one board) and earlier, KZ (1. 3. 2003) general and later: neither is settled.
-/

namespace BihLaw.Findings.Bih3585

open BihLaw Bih3584

/-- A convicted person who holds a function. -/
structure Holder where
  /-- A member of the Governing Board of the Central Bank; otherwise the holder of another function. -/
  boardMember : Bool
  /-- The conviction. Its field `eligible` says here that no other ground of removal exists. -/
  person : Person
  /-- The offence is one for which prison without the option of a fine was or could have been imposed (čl. 11 st. 1 tač. c). -/
  prisonWithoutFine : Bool

/-- What is done with the function. -/
inductive Action where
  | keep
  | remove
  deriving DecidableEq

/-- After a sentence of prison a law may lay down the loss of the function (KZ čl. 113 st. 1, 2, čl. 114 st. 1 tač. a). -/
def lossAfterPrison : Exception Holder :=
  { source := kzSource "čl. 113 st. 1, 2, čl. 114 st. 1", holds := fun h => h.person.sanction.IsPrison }

/-- KZ čl. 113 st. 2 (quoted in `Bih3584.lean`). Conditions: a convicted holder of a function, no other ground of removal, the removal a legal consequence of the conviction. Exceptions: a sentence of
prison; a security measure (carried out beside a suspended sentence too, čl. 59 st. 6). Allowed: keeping the function. -/
def kzKeep (isConsequence : Bool) : Norm Holder Action :=
  { source := kzSource "čl. 113 st. 2"
    enacted := 20030301
    scope := fun h => h.person.eligible = true ∧ isConsequence = true
    exceptions := [lossAfterPrison, { source := kzSource "čl. 73, čl. 59 st. 6", holds := fun h => h.person.securityMeasure = true }]
    deontic := .permission fun _ a => a = .keep }

def bankSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Centralnoj banci Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07", article }

/-- Čl. 11 st. 1 tač. c (quoted above). Conditions: a member of the Board; found guilty of an offence for which prison without the option of a fine was or could have been imposed; not deleted; no other ground.
Compliant: removing the member. -/
def cl11 : Norm Holder Action :=
  { source := bankSource "čl. 11 st. 1"
    enacted := 19970620
    scope := fun h => h.person.eligible = true ∧ h.boardMember = true ∧ h.prisonWithoutFine = true ∧ ¬ h.person.Deleted
    deontic := .duty fun _ a => a = .remove }

/-- A suspended sentence, the probation still running. -/
def onProbation (r : Right) : Person := { served r 0 0 with sanction := .suspended, monthsSince := none }

theorem onProbation_not_deleted (r : Right) : ¬ (onProbation r).Deleted :=
  fun ⟨_, _, h, _⟩ => Option.noConfusion h

def witness : Holder := { boardMember := true, person := onProbation .centralBankBoard, prisonWithoutFine := true }

theorem bank_acts_ne : (kzSource "").act ≠ (bankSource "").act := by
  show "Krivični zakon Bosne i Hercegovine" ≠ "Zakon o Centralnoj banci Bosne i Hercegovine"
  decide

theorem special : PrevailsBy .specialis cl11 (kzKeep true) :=
  ⟨rfl, rfl, fun _ h => ⟨h.1, rfl⟩, { witness with boardMember := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩

theorem later : PrevailsBy .posterior (kzKeep true) cl11 :=
  ⟨rfl, rfl, bank_acts_ne, by decide, by decide⟩

/-- The witness in words: a member of the Board is given a suspended sentence for careless work in service (KZ čl. 224 st. 1) and the probation runs. The offence could have brought prison without the option of a
fine, so čl. 11 st. 1 tač. c has the Presidency remove them; KZ čl. 113 st. 2 lets no legal consequence, the loss of a function included, follow a suspended sentence. -/
theorem conflict : GenuineConflict (kzKeep true) cl11 := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, onProbation_not_deleted _⟩, .keep, rfl, fun h => Action.noConfusion h⟩,
    (unsettled_specialis_posterior special later).symm⟩
  intro e he
  simp only [kzKeep, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact id
  · exact Bool.false_ne_true

/-- After a sentence of prison KZ allows the removal. -/
theorem no_collision_after_prison (c : Bool) {h : Holder} (hp : h.person.sanction.IsPrison) : ¬ Collide (kzKeep c) cl11 h :=
  fun hc => hc.1.2 lossAfterPrison (by simp [kzKeep]) hp

/-- If the removal were a rule on trust in the office and no legal consequence, KZ would not reach it. -/
theorem no_collision_if_not_consequence (n : Norm Holder Action) (h : Holder) : ¬ Collide (kzKeep false) n h :=
  fun hc => Bool.noConfusion hc.1.1.2

/-! ## The appointment (čl. 8 st. 3) -/

/-- Čl. 8 st. 3 with čl. 11 st. 1 tač. c: whoever has that ground cannot be appointed. The condition on the offence is met by the sentence itself: only prison over one year is claimed, which cannot be
replaced by a fine (KZ čl. 42a). -/
def cl8 : Norm Person Decision :=
  bar (bankSource "čl. 8 st. 3, čl. 11 st. 1") 19970620 .centralBankBoard fun s => s = .longTermPrison ∨ ∃ m, s = .prison m ∧ 12 < m

theorem unsettled_appointment : ¬ Settled (kz true true) cl8 ∧ ¬ Settled cl8 (kz true true) :=
  have hs : PrevailsBy .specialis cl8 (kz true true) := bar_specialis true rfl rfl _ _ (by decide) _
  have hp : PrevailsBy .posterior (kz true true) cl8 := ⟨rfl, rfl, bank_acts_ne, by decide, by decide⟩
  (unsettled_specialis_posterior hs hp).symm

/-- A banker who served six years of prison eleven years ago cannot be appointed, though every ban from the conviction ended after ten years (KZ čl. 115 st. 2, čl. 117 st. 1). -/
theorem conflict_appointment : GenuineConflict (kz true true) cl8 :=
  ⟨served .centralBankBoard 72 132, collide_after_prison true true _ _ _ _ (Or.inr ⟨72, rfl, by decide⟩), unsettled_appointment⟩

end BihLaw.Findings.Bih3585
