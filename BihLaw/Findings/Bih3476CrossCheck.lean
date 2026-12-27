import BihLaw.Patterns.Numeric

/-!
# BIH-3476, second formalization (cross-check, MH-2547)

RS Krivični zakonik čl. 208b st. 4 (the truth of what is told of a person's private or family life is not proved) against
čl. 208g (no offence of čl. 208a or 208b if the person proves the truth of the claim). Written from the articles alone.
-/

namespace BihLaw.Findings.Bih3476CrossCheck

/-- The code as consolidated in `corpus/rs/krivicni-zakonik-republike-srpske`. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs
    rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article := article }

/-- What was told about another person. -/
structure Statement where
  /-- 'iz ličnog ili porodičnog života nekog lica' -/
  privateOrFamilyLife : Bool
  /-- The claim is one of fact and true. -/
  isTrue : Bool

inductive Charge where
  /-- čl. 208a, Kleveta -/
  | defamation
  /-- čl. 208b, Iznošenje ličnih i porodičnih prilika -/
  | privateMatters
  deriving DecidableEq

structure Case where
  statement : Statement
  charge : Charge
  /-- 'iznosi ili pronosi' -/
  toldOrSpread : Bool
  /-- Čl. 208g: the accused has, and puts forward, evidence that proves the claim ('ako lice dokaže istinitost'). -/
  accusedCanProveTruth : Bool

/-- Čl. 208b st. 1: 'što može škoditi njegovoj časti ili ugledu'. -/
def harmful : OpenTerm Statement :=
  { term := "može škoditi njegovoj časti ili ugledu"
    source := kz "čl. 208b st. 1"
    decidedBy := "the criminal court"
    why := "whether a fact can harm a person's honour or reputation is a value judgement on the case" }

/-- Čl. 208b st. 1: 'a što nije, niti može predstavljati činjenice koje su od opravdanog interesa'. -/
def noLegitimateInterest : OpenTerm Statement :=
  { term := "nije, niti može predstavljati činjenice koje su od opravdanog interesa"
    source := kz "čl. 208b st. 1"
    decidedBy := "the criminal court"
    why := "the code gives no criteria for a justified interest" }

/-- What the court does with the question of truth. -/
structure Handling where
  takesEvidenceOfTruth : Bool
  findsNoOffenceBecauseTrue : Bool

/-- Čl. 208b st. 4: 'Istinitost ili neistinitost onog što se iznosi ili pronosi iz ličnog ili porodičnog života nekog lica ne
dokazuje se.' Read with st. 1, whose offence it belongs to. St. 4 has no exception and does not mention čl. 208g. -/
def truthNotProved : Norm Case Handling :=
  { source := kz "čl. 208b st. 4"
    scope := fun s => s.charge = .privateMatters ∧ s.toldOrSpread = true ∧ s.statement.privateOrFamilyLife = true ∧
      harmful.Holds s.statement ∧ noLegitimateInterest.Holds s.statement
    deontic := .duty fun _ c => c.takesEvidenceOfTruth = false }

/-- Čl. 208g: 'Nema krivičnog djela iz čl. 208a. i 208b. ovog zakonika … ako lice dokaže istinitost svog tvrđenja'. The
accused may prove the truth, on either charge, and the court then finds no offence. The other grounds of čl. 208g (untrue
matter in scientific, journalistic or similar work, good reason to believe) are other cases, not modelled. -/
def truthDefence : Norm Case Handling :=
  { source := kz "čl. 208g"
    scope := fun s => (s.charge = .defamation ∨ s.charge = .privateMatters) ∧ s.toldOrSpread = true ∧
      s.accusedCanProveTruth = true ∧ s.statement.isTrue = true
    deontic := .permission fun _ c => c.takesEvidenceOfTruth = true ∧ c.findsNoOffenceBecauseTrue = true }

def illness : Statement := { privateOrFamilyLife := true, isTrue := true }

/-- Someone tells others of a neighbour's illness; it is true, and the accused brings the proof. -/
def witness : Case := { statement := illness, charge := .privateMatters, toldOrSpread := true, accusedCanProveTruth := true }

/-- If the court holds the fact harmful to honour and of no justified interest, čl. 208g lets the accused prove it true
and go free, and čl. 208b st. 4 forbids proving it. The conditions cross: st. 4 also governs a charge where the accused
proves nothing, čl. 208g also a charge of defamation. So *lex specialis* does not decide. -/
theorem conflict (h : Determined [harmful, noLegitimateInterest] illness) :
    GenuineConflict truthDefence truthNotProved := by
  have h1 := h harmful (by simp)
  have h2 := h noLegitimateInterest (by simp)
  refine Patterns.genuine_of_one_act (s := witness)
    (t₁ := { witness with charge := .defamation }) (t₂ := { witness with accusedCanProveTruth := false })
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h1, h2⟩, ⟨true, true⟩, ⟨rfl, rfl⟩, by simp [witness]⟩
    rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩ ?_ ⟨rfl, rfl, rfl, h1, h2⟩ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro hs; exact absurd hs.1 (by decide)
  · intro hs; exact absurd hs.2.2.1 (by decide)

/-- Control: čl. 208g naming čl. 208a alone. -/
def truthDefenceDefamationOnly : Norm Case Handling :=
  { truthDefence with scope := fun s => s.charge = .defamation ∧ s.toldOrSpread = true ∧
      s.accusedCanProveTruth = true ∧ s.statement.isTrue = true }

/-- Then nothing collides: the finding rests on the words 'i 208b.' in čl. 208g. -/
theorem no_conflict_if_defamation_only : ¬ GenuineConflict truthDefenceDefamationOnly truthNotProved := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact absurd (ha.1.1.symm.trans hb.1.1) (by decide)

/-! ## Added in the comparison with the first module (MH-2547) -/

/-- Čl. 208g confined to its reference to čl. 208b ('krivičnog djela iz čl. … 208b.'), so with all conditions of čl. 208b
st. 1: the two offences it names compared one by one, as the first module does. -/
def truthDefencePrivateOnly : Norm Case Handling :=
  { truthDefence with scope := fun s => truthNotProved.scope s ∧ s.accusedCanProveTruth = true ∧ s.statement.isTrue = true }

/-- If moreover the proof by the accused is a condition of čl. 208g ('ako lice dokaže istinitost'), every case of it is a
case of st. 4, which keeps the cases where nobody proves the truth: čl. 208g is then the special rule and prevails. The
first module has no such condition (the proof is only the conduct there) and so finds equal conditions. -/
theorem settled_if_compared_one_by_one (h : Determined [harmful, noLegitimateInterest] illness) :
    Settled truthDefencePrivateOnly truthNotProved :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ hs => hs.1, { witness with accusedCanProveTruth := false },
      ⟨rfl, rfl, rfl, h harmful (by simp), h noLegitimateInterest (by simp)⟩, fun hs => Bool.noConfusion hs.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3476CrossCheck
