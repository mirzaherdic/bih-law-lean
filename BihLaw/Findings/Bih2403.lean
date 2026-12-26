import BihLaw.Defeasible

/-!
# BIH-2403: fine for an employer that is an institution of BiH (labour law čl. 102 st. 1) vs BiH cannot be liable for a misdemeanour (state Zakon o prekršajima čl. 15d st. 1): no genuine conflict

Formalized in MH-1811. **Rejected.** "ZRI": Zakon o radu u institucijama Bosne i Hercegovine (26/04 to 88/23); "ZP": Zakon o prekršajima (41/07 to 65/20).

* ZRI čl. 102 st. 1: 'Ako zakonom nije drugačije propisano, novčanom kaznom u iznosu od 800 KM do 3.000 KM kaznit će se poslodavac za prekršaj, ako: …'
* ZRI čl. 2 tač. a: 'poslodavac - institucije Bosne i Hercegovine i njeni organi i druga pravna lica i druge institucije navedene u članu 1. stavu 2.'
* ZP čl. 15d st. 1: 'Bosna i Hercegovina, … ne mogu prekršajno odgovarati.' St. 3 keeps the liability of the responsible person 'u organima iz st. (1) i (2)'.

**The clause decides.** The opening words stand before the whole sentence, so they reach whether the employer is fined and not only how much: a law by which this
employer cannot be liable at all provides otherwise. They name any 'zakon', with no limit to special laws or to laws on labour. The clause is written here as an
exception of čl. 102 st. 1 (`clause`), as in BIH-2164, because it takes the case out of the article whatever else would order the two laws.

**Whether čl. 15d covers a ministry makes no difference** (`not_genuine`, `no_collision_if_state_only`). If it does, the labour law gives way; if it names only the
state as such and not its bodies, the two never meet.

**The sentence keeps its use**: employers that are legal persons of their own are still fined (`sentence_not_empty`), and so is the responsible person (čl. 102 st. 2).
-/

namespace BihLaw.Findings.Bih2403

open BihLaw

/-- The employer. -/
inductive Employer where
  /-- a ministry or another body of BiH without legal personality of its own -/
  | ministry
  /-- a public enterprise, agency or other employer of ZRI čl. 1 st. 2 that is a legal person of its own -/
  | ownLegalPerson
  deriving DecidableEq, Repr

structure Case where
  employer : Employer
  /-- one of the acts of ZRI čl. 102 st. 1 tač. a to v -/
  labourBreach : Bool
  /-- a misdemeanour of another law -/
  otherOffence : Bool
  deriving DecidableEq, Repr

/-- The decision on the misdemeanour. -/
inductive Decision where
  /-- liable and fined, in KM -/
  | fined (amount : Nat)
  | notLiable
  deriving DecidableEq, Repr

def zriSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 102 st. 1" }

/-- ZP čl. 15d st. 1 (quoted above), read with st. 3 as covering the state acting through its bodies. Compliant: not held liable. -/
def notLiable : Norm Case Decision :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima", gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20",
                article := "čl. 15d st. 1" }
    enacted := 20140520
    scope := fun c => c.employer = .ministry ∧ (c.labourBreach = true ∨ c.otherOffence = true)
    deontic := .duty fun _ d => d = .notLiable }

/-- ZRI čl. 102 st. 1 with čl. 2 tač. a (quoted above), without its opening words. Conditions: any employer; one of the acts listed. Compliant: a fine of 800 to
3.000 KM. -/
def fineBare : Norm Case Decision :=
  { source := zriSource
    scope := fun c => c.labourBreach = true
    deontic := .duty fun _ d => ∃ x, d = .fined x ∧ 800 ≤ x ∧ x ≤ 3000 }

/-- 'Ako zakonom nije drugačije propisano': another law provides otherwise for this employer. -/
def clause : Exception Case := { source := zriSource, holds := notLiable.scope }

/-- ZRI čl. 102 st. 1 with its opening words. -/
def fineOwed : Norm Case Decision := { fineBare with exceptions := [clause] }

/-- The rejection: whomever čl. 15d exempts, čl. 102 st. 1 itself leaves to that law. -/
theorem not_genuine : ¬ GenuineConflict fineOwed notLiable := by
  intro ⟨c, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨clause, by simp [fineOwed], h.1.2.1.1⟩) h

/-- Čl. 102 st. 1 still governs a public enterprise that breaks the labour law. -/
theorem sentence_not_empty : fineOwed.applies ⟨.ownLegalPerson, true, false⟩ := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [fineOwed, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Employer.noConfusion h.1

/-! ## Controls -/

/-- The other reading of čl. 15d: it names the state alone, and a ministry is not exempt. None of the employers here is then covered. -/
def stateOnly : Norm Case Decision := { notLiable with scope := fun _ => False }

theorem no_collision_if_state_only (c : Case) : ¬ Collide fineBare stateOnly c :=
  fun h => h.2.1.1

/-- A ministry concludes an employment contract without the data of čl. 12. -/
def witness : Case := ⟨.ministry, true, false⟩

/-- Without the opening words the two do collide. -/
theorem collide_bare : Collide fineBare notLiable witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩

end BihLaw.Findings.Bih2403
