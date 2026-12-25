import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1364, cross-check (MH-1338)

Second formalization, written without reading `BihLaw.Findings.Bih1364` or the finding's explanation
(`docs/method/cross-check.md`).

* ŽZH čl. 16 st. 1: against a decision under čl. 15 st. 2 the employee may within 15 days "izjavi priziv Odboru državne
  službe za prizive reguliranom u Zakonu o državnim službenicima …, ako ovim Zakonom nije drugačije određeno"; st. 3: that
  board's decision "je konačno". The canton's Zakon o državnim službenicima, čl. 73 st. 1: "Vlada Županije uspostavlja
  Odbor državne službe za prizive"; čl. 84 st. 5: until it starts work its tasks are done by the "Povjerenstvo za prizive
  državne službe Županije", a temporary body of the canton's Government (st. 6).
* FBiH čl. 16 st. 1: against a decision under čl. 15 st. 2 the employee may within 15 days "izjavi žalbu Odboru državne
  službe za žalbe iz člana 65. Zakona o državnoj službi …, ako ovim Zakonom nije drugačije određeno"; st. 3: its decision
  is final. Čl. 65 st. 1 of the Zakon o državnoj službi: "Vlada Federacije osniva Odbor državne službe za žalbe".

**Reading.** Each law names one second-instance body whose decision is final, so the conduct is the body that decides the
appeal; two boards cannot both be it. "ako ovim Zakonom nije drugačije određeno" in both articles speaks of the same act's
other articles (below, exceptions) and gives way to no other act. The Zakon o državnoj službi itself no longer covers
the cantons (Constitutional Court of FBiH U-27/09, 4/12) and its čl. 65 st. 7 speaks of civil servants' requests; but the
employees' appeal rests on čl. 16 of the law on employees, which still covers the cantons (čl. 1) and only identifies
the board by čl. 65.


**Priority.** Two legal orders (canton and Federation) of one rank: *specialis* and *posterior* do not reach across them.
ŽZH čl. 62: with the 2008 law's entry into force "na teritoriju Županije se prestaje primjenjivati Zakon o namještenicima
u organima državne službe u Federaciji". A canton cannot end a federal law's validity; the clause is encoded as
`overrides`, which has no effect across legal orders. FBiH čl. 79 had told the cantons to repeal their own laws on
employees within three months ("staviti van snage svoje zakone"). Neither law yields to the other. `enacted` is the
entry into force of each law as first published (18. 11. 2008, 16. 8. 2005); nothing here rests on it.
-/

namespace BihLaw.Findings.Bih1364CrossCheck

open BihLaw

def cantonSrc (art : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)",
    article := art }

def fbihSrc (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article := art }

/-- Whose administrative body it is. ŽZH čl. 1: "u tijelima državne uprave Županije Zapadnohercegovačke …, grada i
općina". FBiH čl. 1: "u organima državne uprave Federacije Bosne i Hercegovine …, kantona, grada i općina". Bodies to
which each law applies only correspondingly and unless a special law provides otherwise (ŽZH čl. 56, FBiH čl. 73:
services of the legislature, courts, prosecutors, prisons) are outside the type, so outside both norms alike. -/
inductive Body where
  | zzhCanton | zzhLocal | elsewhereInFederation
  deriving Repr, DecidableEq

/-- An administrative body of the canton or of a city or municipality in it (ŽZH čl. 1). -/
def Body.inZzh (b : Body) : Prop := b = .zzhCanton ∨ b = .zzhLocal

/-- What the decision is about. `rights`: rights, duties and responsibilities from employment (čl. 15 st. 1 and 2 of both
laws) other than the next two; `suspension`: preventive suspension because of criminal proceedings; `disciplinary`: a
decision in disciplinary proceedings. -/
inductive Matter where
  | rights | suspension | disciplinary
  deriving Repr, DecidableEq

/-- A first-instance decision on an employee. `employee`: the person is a namještenik (čl. 3 of both laws), not a civil
servant. `byHead`: the head of the body made it (čl. 15 st. 1; in a city or municipality the mayor).
`boardWorking`: the canton's Appeals Board has been set up and has started work. -/
structure Decision where
  body : Body
  employee : Bool
  byHead : Bool
  matter : Matter
  boardWorking : Bool
  deriving Repr, DecidableEq

/-- Who decides the appeal. `cantonBoard`: the canton's Odbor za prizive (čl. 73); `cantonCommission`: its temporary
Povjerenstvo za prizive (čl. 84 st. 5); `federalBoard`: the Odbor za žalbe of čl. 65 of the FBiH Zakon o državnoj službi;
`disciplinaryCommission`: the second-instance disciplinary commission (FBiH čl. 62). -/
inductive Decider where
  | cantonBoard | cantonCommission | federalBoard | disciplinaryCommission
  deriving Repr, DecidableEq

/-- ŽZH čl. 16 st. 1 and 3 with čl. 1, 3 and 15, and čl. 73 st. 1 and 84 st. 5 of the canton's Zakon o državnim
službenicima: a decision of the head on an employee's rights, duties or responsibilities in a body of the canton, a city
or a municipality. The canton's board decides, or until it works the temporary commission. Exception: disciplinary
decisions (čl. 51 st. 1 applies the civil servants' disciplinary provisions, with their own appeal). -/
def canton : Norm Decision Decider :=
  { source := cantonSrc "čl. 16 st. 1", enacted := 20081118,
    scope := fun s => s.body.inZzh ∧ s.employee = true ∧ s.byHead = true,
    exceptions := [{ source := cantonSrc "čl. 51 st. 1", holds := fun s => s.matter = .disciplinary }],
    overrides := fun src => src.act = (fbihSrc "").act,
    deontic := .duty fun s c => c = if s.boardWorking then .cantonBoard else .cantonCommission }

/-- FBiH čl. 16 st. 1 with čl. 1, 3 and 15: a decision of the head on an employee's rights, duties or responsibilities in a
body of any level of the Federation. The federal board decides. Exceptions: disciplinary decisions (čl. 59 st. 1) and
suspension (čl. 68 st. 2), both appealed to the second-instance disciplinary commission. -/
def federal : Norm Decision Decider :=
  { source := fbihSrc "čl. 16 st. 1", enacted := 20050816,
    scope := fun s => s.employee = true ∧ s.byHead = true,
    exceptions :=
      [{ source := fbihSrc "čl. 59 st. 1", holds := fun s => s.matter = .disciplinary },
       { source := fbihSrc "čl. 68 st. 2", holds := fun s => s.matter = .suspension }],
    deontic := .duty fun _ c => c = .federalBoard }

/-- A minister of the canton decides on an employee's assignment to a post; `working` says whether the canton's board
already works. -/
def witness (working : Bool) : Decision :=
  { body := .zzhCanton, employee := true, byHead := true, matter := .rights, boardWorking := working }

/-- The collision does not depend on whether the canton's board has been set up. -/
theorem conflict_at (working : Bool) : GenuineConflictAt canton federal (witness working) := by
  refine ⟨⟨⟨⟨Or.inl rfl, rfl, rfl⟩, by simp [canton, witness]⟩, ⟨⟨rfl, rfl⟩, by simp [federal, witness]⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  have h' := h.1.symm.trans h.2
  cases working <;> exact absurd h' (by decide)

/-- The witness is the head's decision on an employee's rights in a cantonal body, governed by čl. 15 and 16 of both laws
(čl. 1 of each): the ŽZH law sends the appeal to the canton's own board (or commission), the FBiH law to the federal
board, and each calls its board's decision final. -/
theorem conflict : GenuineConflict canton federal := ⟨witness true, conflict_at true⟩

end BihLaw.Findings.Bih1364CrossCheck
