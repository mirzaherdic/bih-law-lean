import BihLaw.Defects

/-!
# BIH-1492: the salary base set by the Government of Tuzlanski kanton without an agreement (pay law čl. 5 st. 2), when the base in force is above the federal one

Formalized in MH-1050.

TK Zakon o plaćama i naknadama u organima vlasti (2/25) čl. 5:
* st. 1: the base is set in the budget execution law or the decision on temporary financing 'na temelju prethodno postignutog dogovora između
  Vlade … i reprezentativnog sindikata, i primjenjuje se od 01.01. za svaku narednu godinu'. It names no ceiling.
* st. 2: 'Ukoliko se ne postigne dogovor o visini osnovice i boda za obračun plaće, Vlada Kantona će utvrditi osnovicu i bod, pri čemu visina
  osnovice ne može biti niža od prethodno dogovorene, odnosno važeće, niti veća od osnovice utvrđene za federalne organe državne službe.'

**Is a base in force above the federal one a situation the law admits?** FBiH Zakon o plaćama i naknadama u organima vlasti (45/10, 111/12,
20/17) čl. 59 st. 2 forbids every cantonal base above the federal one: 'Ne može se utvrditi veća osnovica od osnovice utvrđene na
federalnom nivou.' It speaks of *setting* a base and compares it with the federal base set at that time. A cantonal base that was lawful when
set can stand above the federal one afterwards, when the federal base falls. The federal law allows that fall: its čl. 5 st. 3 forbids a
base below the earlier one only 'Ukoliko se ne postigne dogovor'; by agreement with the union the federal base may be lowered. So the
situation is admitted also when the cantonal law is read together with čl. 59 st. 2, and the proof uses such a case (`lawful_when_set`). An
agreed cantonal base above the federal one is a second, unlawful way into it; nothing here rests on it.

Modelling choices.
* Conduct: the amount of the base the Government sets for the next year, in fening. The point ('bod') has no bounds and is left out.
* 'prethodno dogovorene, odnosno važeće' is read as one amount, the base in force, agreed or set earlier.
* 'osnovice utvrđene za federalne organe' is the federal base set for the same year. If the federal base for that year were not yet set and
  the one of the year before counted, a lawful base in force could always be kept (`met_if_old_ceiling`).
* The way out by a new agreement is the parties', not the Government's; without it st. 2 governs.
* The federal law binds the canton to the same two bounds in two articles (čl. 5 st. 3 and 59 st. 2, BIH-1664), so reading the cantonal
  provision with it frees no amount.
-/

namespace BihLaw.Findings.Bih1492

/-- Setting the base for the next year. -/
structure Situation where
  /-- The Government and the representative union agreed on the base for the next year. -/
  agreement : Bool
  /-- The cantonal base agreed before, in force, in fening. -/
  inForce : Nat
  /-- The federal base when the base in force was set, in fening. -/
  federalThen : Nat
  /-- The federal base set for the next year, in fening. -/
  federalNow : Nat
  deriving Repr

/-- The base the Government sets, in fening. -/
structure Decision where
  base : Nat
  deriving DecidableEq, Repr

/-- Čl. 5 st. 2 (quoted above).

Conditions encoded: no agreement on the base. Compliant: a base not lower than the one in force and not higher than the federal one. -/
def setBase : Norm Situation Decision :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona",
        gazette := "Službene novine Tuzlanskog kantona 2/25", article := "čl. 5 st. 2" }
    enacted := 20250130
    scope := fun s => s.agreement = false
    deontic := .duty fun s d => s.inForce ≤ d.base ∧ d.base ≤ s.federalNow }

/-- Without an agreement the duty is impossible exactly when the base in force is above the federal one. -/
theorem impossible_iff (s : Situation) (h : s.agreement = false) : ImpossibleDutyAt setBase s ↔ s.federalNow < s.inForce := by
  constructor
  · intro hi
    have hc : ¬ (s.inForce ≤ s.inForce ∧ s.inForce ≤ s.federalNow) := hi.2 ⟨s.inForce⟩
    omega
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl h, fun d hd => ?_⟩
    have hd : s.inForce ≤ d.base ∧ d.base ≤ s.federalNow := hd
    omega

/-- Witness (invented figures): for this year both bases are 400 KM. The federal Government and its union agree on 380 KM for the next
year. In the canton no agreement is reached: the Government must set at least 400 KM and at most 380 KM. -/
def witness : Situation := { agreement := false, inForce := 40000, federalThen := 40000, federalNow := 38000 }

/-- The witness's base respected čl. 59 st. 2 of the federal law when it was set. -/
theorem lawful_when_set : witness.inForce ≤ witness.federalThen := by decide

theorem defect : ImpossibleDuty setBase := ⟨witness, (impossible_iff witness rfl).2 (by decide)⟩

/-- Control: where the base in force was lawful when set and the federal base has not fallen, the duty can be met. -/
theorem met_if_federal_not_lowered (s : Situation) (h : s.agreement = false) (hl : s.inForce ≤ s.federalThen)
    (hf : s.federalThen ≤ s.federalNow) : ¬ ImpossibleDutyAt setBase s := by
  intro hi
  have := (impossible_iff s h).1 hi
  omega

/-- The other reading of the ceiling: the federal base in force when the cantonal one was set. -/
def setBaseOldCeiling : Norm Situation Decision :=
  { setBase with deontic := .duty fun s d => s.inForce ≤ d.base ∧ d.base ≤ s.federalThen }

theorem met_if_old_ceiling (s : Situation) (hl : s.inForce ≤ s.federalThen) : ¬ ImpossibleDutyAt setBaseOldCeiling s :=
  fun h => h.2 ⟨s.inForce⟩ ⟨Nat.le_refl _, hl⟩

end BihLaw.Findings.Bih1492
