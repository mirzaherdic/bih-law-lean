import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3237 (rejected): one act that is several indirect tax misdemeanours: a fine for each (state Zakon o postupku indirektnog oporezivanja čl. 109 st. 2) vs one sanction, under the gravest rule (čl. 103 st. 3)

Decided in MH-2230: no genuine conflict. Službeni glasnik BiH 89/05, 100/13 (which changed other articles). The two paragraphs are quoted at
`fineForEach` and `gravestLiteral`.

**The reading taken** (the same as for BIH-3206, MH-2200). Čl. 109 st. 2 names one act with several misdemeanours ('jednom radnjom ili propustom … više
prekršaja'). Čl. 103 st. 3 is left with one misdemeanour that several rules on sanctions describe ('prekršaj više od jednog propisa sankcija', in the singular).
* Both paragraphs then keep a use. The act has such double descriptions: a return with false data is met by čl. 116 st. 1 ('ispravnih i potpunih
  prijava') and by čl. 119 st. 1 ('nepotpune, netačne ili lažne podatke'), and čl. 118 st. 2 expects them ('izuzev ako nepropisan zahtjev čini
  prekršaj iz čl. 115., 116. ili 119.').
* On the literal reading čl. 109 st. 2 could never be followed for one act (`literal_leaves_no_use`), though it names one act expressly.
* This is an inference from the act's words, not a clause.

**The reading not taken.** 'Isto činjenje ili nečinjenje' also fits one act with several misdemeanours. The conditions then cross, nothing in the act
ranks the two, and the conflict is genuine (`conflict_literal`).

**How many misdemeanours** one act is follows `docs/method/conflicts.md`, "Two fine ranges for one act": breaches of different rules are several, the
breach of one rule described twice is one. It is a field of the situation (`several`), not decided here.
-/

namespace BihLaw.Findings.Bih3237

open BihLaw

/-- A responsible person whose conduct two rules on sanctions reach, with none of the grounds of čl. 104 st. 2 and 3 that exclude liability.
`fineA` and `fineB`: the fine laid down by each rule for the case, in KM. -/
structure Case where
  /-- One act or omission ('isto činjenje ili nečinjenje', 'jednom radnjom ili propustom'); false: several. -/
  oneAct : Bool
  /-- 'više prekršaja'; false: one misdemeanour that both rules describe. -/
  several : Bool
  /-- The misdemeanours are of the kind classed as minor, serious or grave ('razvrstani na lakše, teže i teške', čl. 108 st. 2); false: customs
  misdemeanours, left to a special law (čl. 108 st. 3), which čl. 103 also covers ('uključujući i carinska pitanja', st. 1). -/
  classed : Bool
  /-- Punished with fines ('u slučajevim novčanog kažnjavanja'). -/
  fined : Bool
  fineA : Nat
  fineB : Nat
  deriving Repr

/-- What is imposed under each of the two rules, in KM; 0: nothing. -/
structure Imposed where
  underA : Nat
  underB : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article := article }

/-- Čl. 109 st. 2: 'Ako je počinilac prekršaja jednom radnjom ili propustom ili s više radnji ili propusta počinio više prekršaja koji su razvrstani na
lakše, teže i teške, u slučajevim novčanog kažnjavanja, za svaki prekršaj će se izreći kazna u granicama koje su za taj prekršaj određene.'

Conditions: several misdemeanours, by one act or more; of the classed kind; punished with fines. Compliant: the fine of each rule is imposed. -/
def fineForEach : Norm Case Imposed :=
  { source := src "čl. 109 st. 2"
    scope := fun c => c.several = true ∧ c.classed = true ∧ c.fined = true
    deontic := .duty fun c i => i.underA = c.fineA ∧ i.underB = c.fineB }

/-- Čl. 103 st. 3 on its own words: 'Odgovorno lice ne može za isto činjenje ili nečinjenje biti sankcionirano za prekršaj više od jednog propisa
sankcija. U slučaju da činjenje ili nečinjenje može biti prekršaj više od jednog propisa sankcija, primjenjuje se propis za najveću sankciju.'

Condition: one act that two rules reach (every `Case`). Compliant: nothing under one of the rules, and the greater fine under the other. -/
def gravestLiteral : Norm Case Imposed :=
  { source := src "čl. 103 st. 3"
    scope := fun c => c.oneAct = true
    deontic := .duty fun c i =>
      (i.underA = 0 ∨ i.underB = 0) ∧ i.underA + i.underB = max c.fineA c.fineB }

/-- Čl. 109 st. 2 takes the cases it names out of čl. 103 st. 3. -/
def severalException : Exception Case := { source := src "čl. 109 st. 2", holds := fineForEach.scope }

/-- Čl. 103 st. 3 read with čl. 109 st. 2. -/
def gravest : Norm Case Imposed := { gravestLiteral with exceptions := [severalException] }

/-- No situation falls under both. -/
theorem not_genuine : ¬ GenuineConflict fineForEach gravest :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 severalException (List.mem_cons_self ..) hc.1.1

/-- One invoice without the prescribed content and with a wrong identification number: a breach of the duty to issue invoices (čl. 122 st. 2 tač. b,
1.000 KM) and of the duty on identification numbers (čl. 122 st. 1 tač. b, 500 KM), so two misdemeanours. -/
def witness : Case := { oneAct := true, several := true, classed := true, fined := true, fineA := 1000, fineB := 500 }

/-- One breach that two rules describe, as a return with false data (čl. 116 st. 1, čl. 119 st. 1). The amounts are only illustrative. -/
def describedTwice : Case := { witness with several := false }

/-- Čl. 103 st. 3 keeps a use on the reading taken: one misdemeanour described twice. -/
theorem gravest_applies_describedTwice : gravest.applies describedTwice := by
  refine ⟨rfl, ?_⟩
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h.1
  | tail _ h => cases h

/-- Čl. 109 st. 2 keeps its use for one act. -/
theorem fineForEach_applies_witness : fineForEach.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- On the literal reading čl. 109 st. 2 collides in every case of one act it names (where both fines are above zero). -/
theorem literal_leaves_no_use (c : Case) (h1 : c.oneAct = true) (h : fineForEach.scope c)
    (hA : 0 < c.fineA) (hB : 0 < c.fineB) : Collide fineForEach gravestLiteral c := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h1, ?_⟩
  intro i ⟨⟨ha, hb⟩, h0, _⟩
  omega

/-- Control, the reading not taken: the conditions cross (one misdemeanour described twice; several acts), one act, no clause on priority. The conflict
would be genuine: 1.000 and 500 KM against 1.000 KM alone. -/
theorem conflict_literal : GenuineConflict fineForEach gravestLiteral :=
  ⟨witness, literal_leaves_no_use witness rfl ⟨rfl, rfl, rfl⟩ (by decide) (by decide),
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with oneAct := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := describedTwice) rfl (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3237
