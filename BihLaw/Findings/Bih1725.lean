import BihLaw.Defeasible

/-!
# BIH-1725: who sets the price of travel documents: the Council of Ministers (state Zakon o putnim ispravama čl. 28 st. 4) or the Ministry of Civil Affairs (čl. 28 st. 5)

Zakon o putnim ispravama Bosne i Hercegovine (Službeni glasnik BiH 4/97 … 60/13), with the amendments applied in the corpus;
paragraphs are counted by position. Formalized in MH-1269.

* Čl. 28 st. 4: 'Na prijedlog Agencije, Vijeće ministara Bosne i Hercegovine utvrđuje cijenu putnih isprava.'
* Čl. 28 st. 5: 'Ministarstvo civilnih poslova BiH će posebnim aktom definirati cijene putnih isprava.'

33/08 čl. 20 wrote the article with st. 5 as its last paragraph. 60/13 čl. 12 put the text of st. 4 in place of another paragraph (on
standards for equipment) and did not touch the last one.

**One price, one setter.** Both paragraphs name the body that sets the same prices, those of the travel documents of this law. They are
read as rules of competence, as in BIH-0266: the price act has one author. Čl. 19 st. 5 (the price of a document issued within a shorter
time) is another price and is not modelled.

**Reading not taken.** If 'posebnim aktom definirati cijene' were met by an act of the Ministry that only repeats the prices the
Council has set, both could be honoured (`apart_if_ministry_repeats`). The words do not say so: 'definirati' is what st. 3 uses for
the rules the Agency itself makes.

**Priority.** One act, so no *lex posterior*, although st. 4 is the younger text; the same scope, so no *lex specialis*; no clause.
-/

namespace BihLaw.Findings.Bih1725

open BihLaw

/-- The prices of the travel documents of the law. -/
structure Pricing where
  /-- the prices are to be set or changed -/
  toBeSet : Bool
  deriving Repr

inductive Body where
  | councilOfMinisters
  | ministryOfCivilAffairs
  deriving DecidableEq, Repr

/-- The act that sets the prices. -/
structure PriceAct where
  setBy : Body
  /-- the Agency for identification documents proposed the prices -/
  agencyProposed : Bool
  /-- the Ministry repeats the prices in an act of its own -/
  repeatedByMinistry : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article }

/-- Čl. 28 st. 4 (quoted above). Condition encoded: the prices are to be set. Compliant: the Council of Ministers sets them, on
the Agency's proposal. -/
def byCouncil : Norm Pricing PriceAct :=
  { source := src "čl. 28 st. 4"
    scope := fun s => s.toBeSet = true
    deontic := .duty fun _ a => a.setBy = .councilOfMinisters ∧ a.agencyProposed = true }

/-- Čl. 28 st. 5 (quoted above). Condition encoded: the prices are to be set. Compliant: the Ministry of Civil Affairs sets them. -/
def byMinistry : Norm Pricing PriceAct :=
  { source := src "čl. 28 st. 5"
    scope := fun s => s.toBeSet = true
    deontic := .duty fun _ a => a.setBy = .ministryOfCivilAffairs }

/-- The witness: the price of the passport is to be changed. St. 4 has the Council of Ministers set it on the Agency's proposal, st. 5
has the Ministry of Civil Affairs set it. The act that sets the price has one author, so one paragraph stays unmet; both have the same
conditions and stand in one act. -/
theorem conflict : GenuineConflict byCouncil byMinistry :=
  ⟨⟨true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.1.symm.trans h2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- St. 5 under the reading **not** taken: an act of the Ministry repeating the Council's prices is enough. -/
def byMinistryRepeating : Norm Pricing PriceAct :=
  { byMinistry with
    deontic := .duty fun _ a => a.setBy = .ministryOfCivilAffairs ∨ a.repeatedByMinistry = true }

/-- Under that reading nothing collides. -/
theorem apart_if_ministry_repeats (s : Pricing) : ¬ Collide byCouncil byMinistryRepeating s :=
  fun ⟨_, _, h⟩ => h ⟨.councilOfMinisters, true, true⟩ ⟨⟨rfl, rfl⟩, Or.inr rfl⟩

end BihLaw.Findings.Bih1725
