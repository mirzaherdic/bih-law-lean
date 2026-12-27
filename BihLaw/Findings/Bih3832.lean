import BihLaw.Defeasible

/-!
# BIH-3832: income tax base of a person domiciled in Brčko who stays there less than 183 days and works there: with the personal deduction, as a resident (Zakon o porezu na dohodak čl. 2 e, čl. 8 st. 1), and without it, as a non-resident (čl. 2 f, čl. 8 st. 2)

Brčko Zakon o porezu na dohodak, Službeni glasnik Brčko distrikta BiH 60/10, 14/17, 24/20, 21/22, 45/22, 5/25 (the Assembly's unofficial
consolidation, later amendments applied in `corpus/`). Formalized in MH-78.

* čl. 2 e): "“rezident Distrikta”, u skladu sa ovim zakonom, je fizičko lice koje: 1) ima prebivalište na području Distrikta, 2) na području Distrikta
  neprekidno ili sa prekidima boravi 183 ili više dana u bilo kojem poreznom periodu, 3) ima prebivalište u Distriktu, a na osnovu obavljanja
  nesamostalne djelatnosti izvan područja Distrikta ostvaruje prihode iz budžeta Distrikta;"
* čl. 2 f): "“nerezident”, u skladu sa ovim zakonom, je fizičko lice koje na području Distrikta boravi manje od 183 dana;"
* čl. 3 st. 1: b) a non-resident with an independent activity through a permanent place of business in the District, "c) nerezident koji obavlja
  nesamostalnu djelatnost na području Distrikta;", d) a non-resident with other income there; "e) iznimno, rezidentom Distrikta smatra se i fizička
  osoba s prebivalištem u entitetima koja ostvaruje dohodak od nesamostalne djelatnosti kod poslodavca koji ima sjedište na području Distrikta."
* čl. 8 st. 1: the base of a resident is income less deductions "kao što su preneseni gubitak, rashodi nužni za sticanje tog prihoda i lični odbitak".
* čl. 8 st. 2: the base of a non-resident under čl. 3 st. 1 b), c) and d) is income less deductions "kao što su preneseni gubitak i rashodi nužni za
  sticanje tog prihoda". The personal deduction is left out here, and čl. 25 gives it only to a "rezidentni porezni obveznik".

**The readings taken.** The three points of e) are alternatives: point 3 repeats the domicile of point 1, which a list of joint conditions would not do,
and jointly they would leave as residents only people paid from the District's budget for work outside it. The definition of the non-resident is
taken as written: it asks for the stay only.

**The readings not taken.** The points of e) are joint conditions (`apart_if_joint`), or 'nerezident' means only a person who is not a resident, as the
word suggests and čl. 9 st. 2 a) ("rezident … postane nerezident ili obrnuto") seems to assume (`apart_if_complement`). Nothing collides then. Neither is
written in čl. 2.

Persons exempt from the tax (čl. 4: diplomats, consuls and others), and those for whom a treaty against double taxation provides otherwise (čl. 37 st. 6),
are outside the situations. The two bases differ in amount where some income is left before the personal deduction.
-/

namespace BihLaw.Findings.Bih3832

open BihLaw

/-- A natural person with taxable income in a tax period, not exempt under čl. 4 and not under a treaty of čl. 37 st. 6. -/
structure Person where
  /-- "prebivalište na području Distrikta" -/
  domicile : Bool
  /-- days of stay in the District in the period -/
  days : Nat
  /-- income from the District's budget for employment outside the District (čl. 2 e 3) -/
  budgetPayOutside : Bool
  /-- domicile in an entity and employment with an employer seated in the District (čl. 3 st. 1 e) -/
  entityEmployee : Bool
  /-- čl. 3 st. 1 b): an independent activity through a permanent place of business in the District -/
  businessHere : Bool
  /-- čl. 3 st. 1 c): "obavlja nesamostalnu djelatnost na području Distrikta" -/
  employedHere : Bool
  /-- čl. 3 st. 1 d): other taxable income in the District -/
  otherIncomeHere : Bool

/-- How the base is reckoned. -/
inductive Base where
  | withPersonalDeduction
  | withoutPersonalDeduction
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službeni glasnik Brčko distrikta BiH 60/10, 14/17, 24/20, 21/22, 45/22, 5/25", article }

/-- čl. 2 e), the points as alternatives. -/
def Resident (p : Person) : Prop :=
  p.domicile = true ∨ 183 ≤ p.days ∨ (p.domicile = true ∧ p.budgetPayOutside = true)

/-- čl. 2 e), the points as joint conditions. -/
def ResidentJoint (p : Person) : Prop :=
  p.domicile = true ∧ 183 ≤ p.days ∧ (p.domicile = true ∧ p.budgetPayOutside = true)

/-- Čl. 8 st. 1. Condition: a resident (čl. 2 e, on the reading `R`), or a person čl. 3 st. 1 e) deems one. Compliant: a base that takes the personal
deduction into account. -/
def residentBaseAt (R : Person → Prop) : Norm Person Base :=
  { source := src "čl. 8 st. 1", scope := fun p => R p ∨ p.entityEmployee = true,
    deontic := .duty fun _ b => b = .withPersonalDeduction }

def residentBase : Norm Person Base := residentBaseAt Resident

/-- Čl. 8 st. 2. Conditions: a non-resident (čl. 2 f: a stay of less than 183 days; `N` is any further condition a reading adds) in one of the cases of čl. 3
st. 1 b), c), d). Exception: whoever čl. 3 st. 1 e) deems a resident ("iznimno"). Compliant: a base without the personal deduction. -/
def nonResidentBaseAt (N : Person → Prop) : Norm Person Base :=
  { source := src "čl. 8 st. 2",
    scope := fun p => p.days < 183 ∧ N p ∧ (p.businessHere = true ∨ p.employedHere = true ∨ p.otherIncomeHere = true),
    exceptions := [{ source := src "čl. 3 st. 1 tač. e", holds := fun p => p.entityEmployee = true }],
    deontic := .duty fun _ b => b = .withoutPersonalDeduction }

def nonResidentBase : Norm Person Base := nonResidentBaseAt fun _ => True

theorem unsettled : ¬ Settled residentBase nonResidentBase ∧ ¬ Settled nonResidentBase residentBase :=
  unsettled_within_act_of_incomparable rfl
    -- domiciled and present all year
    (not_moreSpecific_of (t := ⟨true, 365, false, false, false, true, false⟩) (Or.inl (Or.inl rfl)) (fun h => absurd h.1 (by decide)))
    -- a foreigner who works in Brčko for a hundred days
    (not_moreSpecific_of (t := ⟨false, 100, false, false, false, true, false⟩) ⟨by decide, trivial, Or.inr (Or.inl rfl)⟩
      (fun h => by simp [residentBase, residentBaseAt, Resident] at h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a person with registered domicile in Brčko works there for four months (120 days) and spends the rest of the year abroad. By čl. 2
e) 1) the person is a resident and čl. 8 st. 1 reduces the base by the personal deduction; by čl. 2 f) the person is a non-resident employed in the
District (čl. 3 st. 1 c) and čl. 8 st. 2 does not. -/
theorem conflict : GenuineConflict residentBase nonResidentBase := by
  refine ⟨⟨true, 120, false, false, false, true, false⟩, ⟨?_, ⟨?_, ?_⟩, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl (Or.inl (Or.inl rfl))
  · exact ⟨by decide, trivial, Or.inr (Or.inl rfl)⟩
  · intro e he
    simp [nonResidentBase, nonResidentBaseAt] at he
    subst he
    exact Bool.noConfusion
  · exact fun _ h => Base.noConfusion (h.1.symm.trans h.2)

/-- A reading not taken: the three points of e) are joint conditions. No resident then stays less than 183 days. -/
theorem apart_if_joint (p : Person) : ¬ Collide (residentBaseAt ResidentJoint) nonResidentBase p := by
  intro ⟨ha, hb, _⟩
  rcases ha.1 with h | h
  · exact absurd hb.1.1 (Nat.not_lt.mpr h.2.1)
  · exact hb.2 _ (List.mem_singleton.mpr rfl) h

/-- The other reading not taken: a non-resident is only a person who is not a resident. -/
theorem apart_if_complement (p : Person) : ¬ Collide residentBase (nonResidentBaseAt fun p => ¬ Resident p) p := by
  intro ⟨ha, hb, _⟩
  rcases ha.1 with h | h
  · exact hb.1.2.1 h
  · exact hb.2 _ (List.mem_singleton.mpr rfl) h

end BihLaw.Findings.Bih3832
