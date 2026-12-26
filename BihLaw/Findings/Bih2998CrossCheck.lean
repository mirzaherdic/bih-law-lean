import BihLaw.Defeasible

/-!
# BIH-2998, cross-check (MH-2373)

The candidates who fill the chair and the deputies' posts of the Assembly of Kanton Sarajevo and choose the chair among
themselves: four, one of them from the club of the Others (Ustav Kantona Sarajevo čl. 18a), or three, one from each
constituent people's club (Ustav Federacije BiH čl. V.7 st. 2 to 5).

Written from the articles in `corpus/` and the claim only.
-/

namespace BihLaw.Findings.Bih2998CrossCheck

/-- Ustav Kantona Sarajevo, the 1996 text with its amendments to 31/17 applied. -/
def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution
    act := "Ustav Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17"
    article := article }

/-- Ustav Federacije BiH, Amendments I–CIX; 79/22 (Amendment CXXVI) changes only the reference in čl. V.7b st. 3. -/
def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom.' The federal constitution has priority over
the constitution of a canton. -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "Sarajevo" ∧ src.rank = .constitution

inductive Group where
  | bosniaks
  | croats
  | serbs
  | others
  deriving DecidableEq

/-- 'konstitutivni narod': Bosniaks, Croats and Serbs, not the Others. -/
def Group.constituent : Group → Bool
  | .others => false
  | _ => true

/-- A cantonal assembly that chooses its leadership. -/
structure Assembly where
  kantonSarajevo : Bool
  /-- The group has at least one deputy, so its club is formed (canton čl. 17 st. 5 and 6; federal čl. V.7 st. 2). -/
  represented : Group → Bool

/-- How many candidates of each group's club the assembly confirms; these choose the chair among themselves. -/
abbrev Leadership := Group → Nat

/-- Čl. 18a st. 1: 'Skupština ima predsjedavajućeg i tri zamjenika predsjedavajućeg, koji se biraju iz reda
konstitutivnih naroda i Ostalih'; st. 2: each club 'konstitutivnih naroda i Ostalih' proposes one candidate; st. 4: the
place of a group not represented stays vacant; st. 5: 'Četiri kandidata koje potvrdi Skupština odlučuju između sebe
ko će biti predsjedavajući Skupštine.' -/
def cantonRule : Norm Assembly Leadership :=
  { source := cantonSource "čl. 18a st. 1, 2, 4 i 5"
    scope := fun a => a.kantonSarajevo = true
    deontic := .duty fun a l => ∀ g, l g = if a.represented g then 1 else 0 }

/-- Čl. V.7 st. 2: a club is that of a 'konstitutivnog naroda'; st. 3: 'Svaki klub delegata predlaže jednog
kandidata iz reda svojih članova'; st. 4: the place of a constituent people not represented stays vacant; st. 5: 'Tri
kandidata koja potvrdi skupština kantona odlučuju između sebe ko će biti predsjedavajući.' Three is read as exactly
three: no candidate of another group. Every cantonal assembly. -/
def federalRule : Norm Assembly Leadership :=
  { source := federalSource "čl. V.7 st. 2, 3, 4 i 5"
    scope := fun _ => True
    outranks := overCantonConstitution
    deontic := .duty fun a l => ∀ g, l g = if g.constituent && a.represented g then 1 else 0 }

/-- All four groups have a deputy in the Assembly of Kanton Sarajevo. -/
def witness : Assembly := { kantonSarajevo := true, represented := fun _ => true }

/-- In the witness the canton's rule gives four candidates and the federal rule three, the numbers the articles state. -/
theorem numbers (l : Leadership) :
    ((∀ g, l g = if witness.represented g then 1 else 0) →
      l .bosniaks + l .croats + l .serbs + l .others = 4) ∧
    ((∀ g, l g = if g.constituent && witness.represented g then 1 else 0) →
      l .bosniaks + l .croats + l .serbs + l .others = 3) := by
  constructor <;> intro h <;> rw [h .bosniaks, h .croats, h .serbs, h .others] <;> rfl

/-- Witness: the Assembly of Kanton Sarajevo with deputies of all four groups. The canton's constitution has the
candidate of the Others confirmed as the fourth; the federal one knows three, one of each constituent people. -/
theorem conflict : GenuineConflict cantonRule federalRule := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩, ?_⟩
  · intro l ⟨ha, hb⟩
    have h1 : l .others = 1 := ha .others
    have h0 : l .others = 0 := hb .others
    omega
  · exact unsettled_of_order_ne (by simp [cantonRule, federalRule, cantonSource, federalSource]) id id

/-- Control: where no deputy is of the Others, the same confirmations meet both rules. -/
theorem no_collision_without_others (a : Assembly) (h : a.represented .others = false) :
    ¬ Collide cantonRule federalRule a := by
  intro ⟨_, _, hc⟩
  refine hc (fun g => if a.represented g then 1 else 0) ⟨fun _ => rfl, ?_⟩
  intro g
  cases g <;> simp [Group.constituent, h]

end BihLaw.Findings.Bih2998CrossCheck
