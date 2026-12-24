import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1664: the salary base a cantonal government sets without an agreement: not below the base in force (čl. 5 st. 3), not above the federal base (čl. 59 st. 2)

Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10, 111/12, 20/17; the text
in `corpus/` is 45/10 with both amendments applied, not an official consolidated text). Formalized in MH-1239.

* čl. 5 st. 3 (as replaced by 20/17): "Utvrđivanje osnovice i bodova vrši se u pregovorima sa reprezentativnim sindikatom … Ukoliko se ne
  postigne dogovor, Vlada FBiH, vlade kantona, odnosno gradska i opštinska vijeća će utvrditi osnovicu i bod, pri čemu visina osnovice ne može
  biti niža od prethodno dogovorene, odnosno važeće."
* čl. 59 (as replaced by 111/12) st. 1: "Vlade kantona, odnosno općinski načelnici i gradonačelnici u dogovoru sa sindikatom će utvrditi
  osnovicu za obračun plaća u skladu sa članom 5. ovog Zakona." St. 2: "Ne može se utvrditi veća osnovica od osnovice utvrđene na federalnom
  nivou."

**Is a base in force above the federal one a case the law admits?** Yes, without any unlawful step. Čl. 59 st. 2 speaks of *setting* a base.
A cantonal base equal to the federal one when set stands above it once the federal base falls, and the federal base may fall by agreement: the
floor of čl. 5 st. 3 holds only 'Ukoliko se ne postigne dogovor'. The witness is such a case (`lawful_when_set`), the one of BIH-1492, where
the law of Tuzlanski kanton has the same two bounds in one sentence.

**Does čl. 59 st. 2 bind the cantons?** The corpus notes on this law (MH-982, on the judgments of the Constitutional Court of FBiH read in
full) say that U-25/17 takes coefficients, pay grades, allowances and supplements out of the law's reach, but does not name the base, and
that U-30/11 names it as fixed by the law. The ceiling is read as binding.

**Priority.** One act, so *lex posterior* does not order the two. Each is wider than the other in one respect: čl. 5 st. 3 also binds the
Government of the Federation, čl. 59 st. 2 also covers an agreed base. No clause gives way: 'u skladu sa članom 5.' in čl. 59 st. 1 refers to
čl. 5 for the way of setting the base and says nothing about which bound yields.

**What the result rests on.** Two other readings remove it, and both are proved below. If čl. 5 st. 3 is split into one rule per level, its
rule for the cantons is the narrower one and *lex specialis* settles the pair for the floor (`settled_if_split_by_level`). If the ceiling holds only
for the agreed base of čl. 59 st. 1, nothing collides (`no_collision_if_agreed_only`). Neither is taken: čl. 5 st. 3 is one sentence for all
levels, and čl. 59 st. 2 is worded without a condition.

**Modelling choices.** Conduct: the amount of the base, in fening; the point ('bod') has no bounds and is left out. 'prethodno dogovorene,
odnosno važeće' is one amount, the base in force. The federal base is the one set for the same year.
-/

namespace BihLaw.Findings.Bih1664

open BihLaw

/-- The level whose base is set. -/
inductive Level where
  /-- 'Vlada FBiH' -/
  | federation
  /-- 'vlade kantona' -/
  | canton
  /-- cities and municipalities -/
  | localUnit
  deriving DecidableEq, Repr

/-- Setting the base for the next year. -/
structure Situation where
  level : Level
  /-- an agreement ('dogovor') with the representative union was reached -/
  agreement : Bool
  /-- the base agreed before, in force at that level, in fening -/
  inForce : Nat
  /-- the federal base when the base in force was set, in fening -/
  federalThen : Nat
  /-- the federal base set for the next year, in fening -/
  federalNow : Nat
  deriving Repr

/-- The base that is set, in fening. -/
structure Decision where
  base : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article }

/-- Čl. 5 st. 3 (quoted above). Condition encoded: no agreement. It names the Government of the Federation, the cantonal governments and the
city and municipal councils, so every level is in scope. Compliant: a base not lower than the one in force. -/
def floor : Norm Situation Decision :=
  { source := src "čl. 5 st. 3"
    scope := fun s => s.agreement = false
    deontic := .duty fun s d => s.inForce ≤ d.base }

/-- Čl. 59 st. 2 (quoted above). Condition encoded: the base is set in a canton, city or municipality (the title of chapter V and st. 1).
With or without an agreement: the sentence has no such condition. Compliant: a base not higher than the federal one. -/
def ceiling : Norm Situation Decision :=
  { source := src "čl. 59 st. 2"
    scope := fun s => s.level ≠ .federation
    deontic := .duty fun s d => d.base ≤ s.federalNow }

/-- The two collide exactly when a canton or local unit has no agreement and its base in force is above the federal one. -/
theorem collide_iff (s : Situation) :
    Collide floor ceiling s ↔ s.agreement = false ∧ s.level ≠ .federation ∧ s.federalNow < s.inForce := by
  constructor
  · intro ⟨ha, hb, hc⟩
    refine ⟨ha.1, hb.1, ?_⟩
    have hn : ¬ (s.inForce ≤ s.inForce ∧ s.inForce ≤ s.federalNow) := hc ⟨s.inForce⟩
    omega
  · intro ⟨ha, hl, hlt⟩
    refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hl, ?_⟩
    intro d hd
    have h1 : s.inForce ≤ d.base := hd.1
    have h2 : d.base ≤ s.federalNow := hd.2
    omega

theorem unsettled : ¬ Settled floor ceiling ∧ ¬ Settled ceiling floor := by
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro h
    exact h.1 ⟨.federation, false, 0, 0, 0⟩ rfl rfl
  · intro h
    have h' : true = false := h.1 ⟨.canton, true, 0, 0, 0⟩ (fun h => nomatch h)
    exact nomatch h'

/-- Witness (invented figures): for this year the federal and the cantonal base are 400 KM. The federal Government and its union agree on
380 KM for the next year. In the canton no agreement is reached. -/
def witness : Situation :=
  { level := .canton, agreement := false, inForce := 40000, federalThen := 40000, federalNow := 38000 }

/-- The witness's base respected čl. 59 st. 2 when it was set. -/
theorem lawful_when_set : witness.inForce ≤ witness.federalThen := by decide

/-- The witness in words: the cantonal government must set the base itself. Čl. 5 st. 3 names it and forbids less than the 400 KM in force;
čl. 59 st. 2 forbids a canton more than the federal 380 KM. No amount meets both. -/
theorem conflict : GenuineConflict floor ceiling :=
  ⟨witness, (collide_iff witness).2 ⟨rfl, fun h => (nomatch h), by decide⟩, unsettled⟩

/-! ### Controls and the readings not taken -/

/-- Where the base in force was lawful when set and the federal base has not fallen, nothing collides. -/
theorem no_collision_if_federal_not_lowered (s : Situation) (hl : s.inForce ≤ s.federalThen) (hf : s.federalThen ≤ s.federalNow) :
    ¬ Collide floor ceiling s := by
  intro h
  have := ((collide_iff s).1 h).2.2
  omega

/-- Čl. 59 st. 2 read as a limit on the agreed base of st. 1 only. -/
def ceilingAgreedOnly : Norm Situation Decision :=
  { ceiling with scope := fun s => s.level ≠ .federation ∧ s.agreement = true }

theorem no_collision_if_agreed_only (s : Situation) : ¬ Collide floor ceilingAgreedOnly s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.agreement = false := ha.1
  have h2 : s.agreement = true := hb.1.2
  rw [h1] at h2
  exact nomatch h2

/-- Čl. 5 st. 3 split by level: the rule for cantons, cities and municipalities alone. -/
def floorBelowFederation : Norm Situation Decision :=
  { floor with scope := fun s => s.level ≠ .federation ∧ s.agreement = false }

/-- On that split the floor is the narrower rule and prevails as *lex specialis*. -/
theorem settled_if_split_by_level : Settled floorBelowFederation ceiling :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨.canton, true, 0, 0, 0⟩, (fun h => nomatch h), fun h => nomatch h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1664
