import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3206 (rejected): one act under several rules on sanctions: the gravest only (state Zakon o postupku indirektnog oporezivanja čl. 103 st. 3) vs a single fine above each (state Zakon o prekršajima čl. 21)

Decided in MH-2200: no genuine conflict.

**The procedure law** ("ZPIO"), Službeni glasnik BiH 89/05 (in force 31. 12. 2005), 100/13 (other articles):
* čl. 103 st. 3: 'Odgovorno lice ne može za isto činjenje ili nečinjenje biti sankcionirano za prekršaj više od jednog propisa sankcija. U slučaju da činjenje
  ili nečinjenje može biti prekršaj više od jednog propisa sankcija, primjenjuje se propis za najveću sankciju.'
* čl. 109 st. 2: 'Ako je počinilac prekršaja jednom radnjom ili propustom ili s više radnji ili propusta počinio više prekršaja …, u slučajevim novčanog
  kažnjavanja, za svaki prekršaj će se izreći kazna u granicama koje su za taj prekršaj određene.'

**The misdemeanour law** ("ZP"), Službeni glasnik BiH 41/07 to 65/20, čl. 21: st. 1 'Ukoliko okrivljeni, jednom ili sa više radnji, počini više prekršaja,
novčana kazna bit će utvrđena za svaki pojedini prekršaj, a onda će se izreći jedinstvena novčana kazna …'; st. 2: above each of them, at most their sum.

**Two readings of čl. 103 st. 3; neither leaves a genuine conflict.**
* *Read with čl. 109 st. 2 (taken here)*: čl. 109 st. 2 speaks of several misdemeanours committed by one act and lets a fine follow each. For čl. 103 st. 3 is left one
  misdemeanour that several rules on sanctions describe ('prekršaj više od jednog propisa sankcija'), as čl. 118 st. 2 expects ('izuzev ako nepropisan
  zahtjev čini prekršaj iz čl. 115., 116. ili 119.'). Only so do the words 'jednom radnjom' of čl. 109 st. 2 keep a use. ZP čl. 21 needs several
  misdemeanours: the two never meet (`not_genuine`). An inference from the act's words, no clause.
* *Čl. 103 st. 3 for every act under several rules, one misdemeanour or several*: then it is not narrower than ZP čl. 21 (one misdemeanour described
  twice is outside čl. 21), and the later ZP prevails (`settled_literal`). The earlier clause of ZPIO čl. 2 st. 2 does not withstand the later law
  (`docs/method/conflicts.md`, "Two laws that each claim priority"); only at full strength would it leave the pair open (`conflict_literal_with_clause`).
-/

namespace BihLaw.Findings.Bih3206

open BihLaw

/-- A person fined for misdemeanours of laws of BiH that two rules on sanctions reach. `fineA` and `fineB`: the fine under each rule, in KM. -/
structure Case where
  indirectTax : Bool
  oneAct : Bool
  /-- 'više prekršaja'; false: one misdemeanour that two rules describe. -/
  several : Bool
  fineA : Nat
  fineB : Nat
  deriving Repr

def zpioSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article := article }

/-- Čl. 109 st. 2 (quoted above) takes several misdemeanours out of čl. 103 st. 3. -/
def severalException : Exception Case := { source := zpioSource "čl. 109 st. 2", holds := fun c => c.several = true }

/-- Čl. 103 st. 3 (quoted above) on its own words: one act on indirect taxes that two rules reach; the graver fine. The conduct is the whole fine imposed. -/
def gravestLiteral : Norm Case Nat :=
  { source := zpioSource "čl. 103 st. 3"
    enacted := 20051231
    scope := fun c => c.indirectTax = true ∧ c.oneAct = true
    deontic := .duty fun c f => f = max c.fineA c.fineB }

/-- Čl. 103 st. 3 read with čl. 109 st. 2. -/
def gravest : Norm Case Nat := { gravestLiteral with exceptions := [severalException] }

/-- ZP čl. 21 st. 1 and 2 (quoted above). Condition: several misdemeanours, by one act or more. -/
def singleFine : Norm Case Nat :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := "čl. 21" }
    enacted := 20070612
    scope := fun c => c.several = true
    deontic := .duty fun c f => c.fineA < f ∧ c.fineB < f ∧ f ≤ c.fineA + c.fineB }

/-- No situation falls under both. -/
theorem not_genuine : ¬ GenuineConflict gravest singleFine :=
  fun ⟨_, hc, _⟩ => hc.1.2 severalException (List.mem_cons_self ..) hc.2.1.1

/-- One act that is a serious misdemeanour (1.000 KM) and a minor one (500 KM), ZPIO čl. 122. -/
def witness : Case := { indirectTax := true, oneAct := true, several := true, fineA := 1000, fineB := 500 }

/-- On the literal reading the two do collide: 1.000 KM against more than 1.000 KM. -/
theorem collide_literal : Collide gravestLiteral singleFine witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro f ⟨h1, h2, _⟩
  have h1' : f = max 1000 500 := h1
  have h2' : 1000 < f := h2
  omega

/-- One misdemeanour described twice is outside ZP čl. 21, so čl. 103 st. 3 is not the narrower rule. -/
theorem not_narrower : ¬ MoreSpecific gravestLiteral singleFine :=
  not_moreSpecific_of (t := { witness with several := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h)

/-- On the literal reading the later ZP prevails. -/
theorem settled_literal : Settled singleFine gravestLiteral := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_narrower hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Rank.noConfusion h.2.1
    · exact h

/-- Control: the clause of ZPIO čl. 2 st. 2 at full strength against the later law. -/
def gravestWithClause : Norm Case Nat := { gravestLiteral with overrides := fun src => src.act = "Zakon o prekršajima" }

theorem conflict_literal_with_clause : GenuineConflict gravestWithClause singleFine :=
  ⟨witness, collide_literal,
    fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

end BihLaw.Findings.Bih3206
