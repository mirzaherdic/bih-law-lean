import BihLaw.Findings.Bih2939

/-!
# BIH-2940: acquiring or selling a larger quantity of category B firearms in Hercegovačko-neretvanski kanton: six months to five years (HNK weapons law čl. 65 st. 2) vs one to ten years (FBiH Krivični zakon čl. 371 st. 2)

Formalized in MH-2049. The shared definitions and the reading as one offence are in the module of BIH-2938, the basic cantonal offence in that of BIH-2939.

* HNK čl. 65 st. 2: 'Ako je predmet djela iz stava (1) ovog člana veća količina oružja ili bitnih dijelova za oružje kategorije B, počinitelj će se
  kazniti kaznom zatvora od šest mjeseci do pet godina.'
* KZ čl. 371 st. 2: 'Ko učini krivično djelo iz stava 1. ovog člana u odnosu na veću količinu vatrenog oružja, municije ili eksplozivnih materija,
  kaznit će se kaznom zatvora od jedne do deset godina.'

**'Veća količina'** is defined in neither law; the court decides it, for each law on its own. So there are two open terms and `conflict` takes both
as a hypothesis. The clash of the two articles does not depend on the answers: whichever paragraph each article applies, the KZ allows a sentence
the canton does not (`conflict_whatever_the_quantity`).

Mitigation: the witness sentence of `conflict` (seven years) is above a ceiling. In `conflict_whatever_the_quantity` only the case 'larger for the
canton, not for the KZ' has a sentence below a floor (three months), so there no particularly mitigating circumstances are assumed.
-/

namespace BihLaw.Findings.Bih2940

open BihLaw Bih2938

/-- An act of `Bih2938.Case` with a number of pieces. -/
structure Deal where
  case : Case
  pieces : Nat
  deriving Repr

/-- The larger quantity of the canton. -/
def largerCanton : OpenTerm Deal :=
  { term := "veća količina oružja ili bitnih dijelova za oružje kategorije B"
    source := Bih2939.cantonalSource "čl. 65 st. 2"
    decidedBy := "the criminal court"
    why := "the law gives no number" }

/-- The larger quantity of the KZ. -/
def largerFederal : OpenTerm Deal :=
  { term := "veću količinu vatrenog oružja, municije ili eksplozivnih materija"
    source := kzSource "čl. 371 st. 2"
    decidedBy := "the criminal court"
    why := "the code gives no number" }

/-- KZ čl. 371 st. 2 (quoted above). Conditions: the offence of st. 1 and a larger quantity. The court may impose any punishment of the band. -/
def federal : Norm Deal Punishment :=
  { source := kzSource "čl. 371 st. 2"
    enacted := 20030801
    scope := fun d => Bih2938.Described d.case ∧ largerFederal.Holds d
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- HNK čl. 65 st. 2 (quoted above). Conditions: the act of st. 1 tač. a and a larger quantity. Tač. b to d (carrying) are left out: carrying is no
act of KZ čl. 371. The court must stay within the band. -/
def cantonal : Norm Deal Punishment :=
  { source := Bih2939.cantonalSource "čl. 65 st. 2"
    enacted := 20170615
    scope := fun d => Bih2939.Described d.case ∧ largerCanton.Holds d
    deontic := .duty fun _ p => prisonFromTo 6 60 p }

/-- A person buys forty pistols without a document. -/
def witness : Deal := { case := buyer, pieces := 40 }

/-- The witness in words: a person in Mostar buys forty pistols without a document, and the court holds that to be a larger quantity under both laws.
Seven years of prison is within the federal band and above the cantonal one, which ends at five years. -/
theorem conflict (h : Determined [largerCanton, largerFederal] witness) : GenuineConflict federal cantonal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Bih2938.buyer_described, h _ (List.Mem.tail _ (List.Mem.head _))⟩,
      Norm.applies_of_no_exceptions rfl ⟨Bih2939.buyer_described, h _ (List.Mem.head _)⟩,
      .prison 84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Whatever the court holds on the quantity -/

/-- KZ čl. 371 as a whole: the band of st. 2 for a larger quantity, else that of st. 1. -/
def federalArticle : Norm Deal Punishment :=
  { source := kzSource "čl. 371 st. 1 and 2"
    enacted := 20030801
    scope := fun d => Bih2938.Described d.case
    deontic := .permission fun d p =>
      (largerFederal.Holds d ∧ prisonFromTo 12 120 p) ∨ (¬ largerFederal.Holds d ∧ prisonFromTo 1 36 p) }

/-- HNK čl. 65 as a whole, for the act of st. 1 tač. a. -/
def cantonalArticle : Norm Deal Punishment :=
  { source := Bih2939.cantonalSource "čl. 65 st. 1 tač. a and st. 2"
    enacted := 20170615
    scope := fun d => Bih2939.Described d.case
    deontic := .duty fun d p =>
      (largerCanton.Holds d ∧ prisonFromTo 6 60 p) ∨ (¬ largerCanton.Holds d ∧ fineOrPrisonTo 12 p) }

/-- For each pair of answers the KZ allows a sentence the canton does not: seven years if the KZ quantity is larger; two years if neither is; three
months if only the cantonal one is. -/
theorem conflict_whatever_the_quantity : GenuineConflict federalArticle cantonalArticle := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl Bih2938.buyer_described,
    Norm.applies_of_no_exceptions rfl Bih2939.buyer_described, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  by_cases hf : largerFederal.Holds witness
  · refine ⟨.prison 84, Or.inl ⟨hf, by decide, by decide⟩, ?_⟩
    rintro (⟨_, h⟩ | ⟨_, h⟩)
    · exact absurd h.2 (by decide)
    · exact absurd h.2 (by decide)
  · by_cases hc : largerCanton.Holds witness
    · refine ⟨.prison 3, Or.inr ⟨hf, by decide, by decide⟩, ?_⟩
      rintro (⟨_, h⟩ | ⟨h, _⟩)
      · exact absurd h.1 (by decide)
      · exact h hc
    · refine ⟨.prison 24, Or.inr ⟨hf, by decide, by decide⟩, ?_⟩
      rintro (⟨h, _⟩ | ⟨_, h⟩)
      · exact hc h
      · exact absurd h.2 (by decide)

/-! ## Controls -/

/-- From one to five years honours both bands. -/
theorem shared_sentence : prisonFromTo 12 120 (.prison 36) ∧ prisonFromTo 6 60 (.prison 36) := by
  constructor <;> exact ⟨by decide, by decide⟩

/-- A sentence for one of two offences. -/
def federalIfTwo : Norm Deal Fixing :=
  { source := federal.source, scope := federal.scope, deontic := .permission fun _ f => f.forFederal = true ∧ prisonFromTo 12 120 f.punishment }

def cantonalIfTwo : Norm Deal Fixing :=
  { source := cantonal.source, scope := cantonal.scope, deontic := .duty fun _ f => f.forFederal = false → prisonFromTo 6 60 f.punishment }

/-- If the act were two offences (KZ čl. 54 st. 1), nothing would collide. -/
theorem no_collision_if_two (d : Deal) : ¬ Collide federalIfTwo cantonalIfTwo d := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

/-- Unauthorised sale of a stock of explosives. -/
def explosivesDeal : Deal := { case := explosivesSeller, pieces := 1000 }

/-- If both provisions stood in one legal order, the later cantonal one would prevail (the KZ paragraph reaches explosives, if that stock is a larger
quantity). -/
theorem settled_if_one_order (h : largerFederal.Holds explosivesDeal) :
    Settled { cantonal with source := { Bih2939.cantonalSource "čl. 65 st. 2" with jurisdiction := .fbih } } federal :=
  settled_of_later rfl rfl (by decide) (by decide) (by decide)
    (not_moreSpecific_of (t := explosivesDeal) ⟨explosivesSeller_described, h⟩
      (fun h => h.1.2.2.2.elim (fun e => Object.noConfusion e) (fun e => Object.noConfusion e))) rfl id id id

end BihLaw.Findings.Bih2940
