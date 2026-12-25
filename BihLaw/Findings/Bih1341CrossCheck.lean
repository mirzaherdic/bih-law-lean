import BihLaw.Defeasible

/-!
# BIH-1341, cross-check (MH-1339)

Second formalization, written without reading `BihLaw.Findings.Bih1341` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1339 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj/`
(the cantonal law, ŽZH) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The texts.** ŽZH čl. 62: from the day the cantonal law 16/08 entered into force "na teritoriju Županije se prestaje primjenjivati Zakon o
namještenicima u organima državne službe u Federaciji (…, broj: 49/05)". FBiH čl. 1: "Ovim Zakonom uređuje se radno-pravni status
namještenika u organima državne uprave Federacije …, kantona, grada i općina". Čl. 15 st. 1: the head of the body decides on the
employee's rights, duties and responsibilities "na osnovu ovog, drugih zakona i podzakonskih propisa".

**The conduct** is what the head of the body bases the decision on. Other laws may be applied beside the federal one (čl. 15 st. 1), so
the conduct records the two laws separately; the clash is only over the federal one.

**Conditions.** A body of the canton, a city or a municipality in it (ŽZH čl. 1): čl. 62 speaks of the territory, but a law on the bodies of the
canton is not read as reaching a federal body seated there. An employee, by tasks (ŽZH čl. 3 and 6, FBiH čl. 3 and 6). A question the
federal law regulates; on others it sends to the labour law (FBiH čl. 2). A decision taken once the cantonal law 16/08 was in force
(18 November 2008). Pay and allowances are taken out of the federal law by another federal law (45/10, čl. 69). Čl. 62 names the
federal law by its first gazette number; what 103/21 later put into it (čl. 70 and 71) is left out of čl. 62's norm.

**Priority.** The norms belong to two legal orders, so *specialis* and *posterior* do not order them, and neither law has a clause
giving way to the other: FBiH čl. 79 orders the cantons to repeal their own laws on the employment of employees, ŽZH čl. 62 says
that the federal law stops applying on the canton's territory.
-/

namespace BihLaw.Findings.Bih1341CrossCheck

open BihLaw

/-- The level of the body in which the employee works. -/
inductive Level where
  | federal
  | cantonal
  | city
  | municipal
  deriving DecidableEq, Repr

/-- What the decision is about. -/
inductive Question where
  /-- regulated by the federal law as published in 49/05 -/
  | regulated2005
  /-- regulated by the articles 103/21 replaced (čl. 70 and 71) -/
  | regulated2021
  /-- pay and allowances (čl. 40 to 47) -/
  | pay
  /-- not regulated by the federal law (čl. 2) -/
  | other
  deriving DecidableEq, Repr

/-- A decision on a right, duty or responsibility from an employment relation. -/
structure Situation where
  level : Level
  /-- the body is one of the canton, or of a city or municipality in it -/
  inZzh : Bool
  /-- does the supplementary or auxiliary tasks of čl. 6 of either law (čl. 3) -/
  employee : Bool
  question : Question
  /-- day of the decision, `YYYYMMDD` -/
  day : Nat
  deriving DecidableEq, Repr

/-- The laws on employees the decision is based on. -/
structure Decision where
  appliesFederalLaw : Bool
  appliesCantonalLaw : Bool
  deriving DecidableEq, Repr

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- ŽZH čl. 62 with čl. 1 and 3: in the bodies of the canton, its city and municipalities the federal law 49/05 is not applied from
the day the law 16/08 entered into force. -/
def federalLawStops : Norm Situation Decision where
  source := zzh "čl. 62"
  enacted := 20081118
  scope s := s.inZzh = true ∧ s.level ≠ .federal ∧ s.employee = true ∧ s.question ≠ .regulated2021 ∧ 20081118 ≤ s.day
  deontic := .duty fun _ c => c.appliesFederalLaw = false

/-- FBiH čl. 1, 2, 3 and 15 st. 1: the status of the employees of the federal, cantonal, city and municipal bodies is decided on the
basis of the federal law in what it regulates. The exception is čl. 69 of the federal pay law 45/10. -/
def federalLawGoverns : Norm Situation Decision where
  source := fbih "čl. 1, čl. 15 st. 1"
  enacted := 20050816
  scope s := s.employee = true ∧ s.question ≠ .other ∧ 20050816 ≤ s.day
  exceptions :=
    [{ source :=
        { jurisdiction := .fbih, rank := .law
          act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine"
          gazette := "Službene novine Federacije BiH 45/10", article := "čl. 69" }
       holds := fun s => s.question = .pay }]
  deontic := .duty fun _ c => c.appliesFederalLaw = true

/-- Every decision in a body of the canton on a question the federal law of 2005 regulates is a case of the conflict. -/
theorem conflict_at (s : Situation) (hz : s.inZzh = true) (hl : s.level ≠ .federal) (he : s.employee = true)
    (hq : s.question = .regulated2005) (hd : 20081118 ≤ s.day) : GenuineConflictAt federalLawStops federalLawGoverns s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hz, hl, he, by simp [hq], hd⟩, ⟨⟨he, by simp [hq], by omega⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by simp [federalLawStops, federalLawGoverns, zzh, fbih]) (fun h => h) (fun h => h)⟩
  · intro e hm
    simp only [federalLawGoverns, List.mem_singleton] at hm
    subst hm
    simp [hq]
  · intro c ⟨h1, h2⟩
    have h1 : c.appliesFederalLaw = false := h1
    have h2 : c.appliesFederalLaw = true := h2
    simp [h1] at h2

/-- A clerk's leave, probation or appeal in a cantonal ministry in Široki Brijeg, decided in December 2026. -/
def witness : Situation :=
  { level := .cantonal, inZzh := true, employee := true, question := .regulated2005, day := 20261201 }

/-- The head of a cantonal ministry decides on a right of an employee which the federal law regulates. The cantonal law says the federal
law no longer applies there; the federal law says it governs the employees of cantonal bodies. The decision applies it or does not. -/
theorem conflict : GenuineConflict federalLawStops federalLawGoverns :=
  ⟨witness, conflict_at witness rfl (by decide) rfl rfl (by decide)⟩

/-- Control: on a question the federal law does not regulate the two do not collide. -/
theorem no_collision_on_other_questions (s : Situation) (h : s.question = .other) :
    ¬ Collide federalLawStops federalLawGoverns s :=
  fun hc => hc.2.1.1.2.1 h

/-- Control: in a federal body seated in the canton they do not collide either. -/
theorem no_collision_in_federal_body (s : Situation) (h : s.level = .federal) :
    ¬ Collide federalLawStops federalLawGoverns s :=
  fun hc => hc.1.1.2.1 h

end BihLaw.Findings.Bih1341CrossCheck
