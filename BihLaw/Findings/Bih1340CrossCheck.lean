import BihLaw.Defeasible

/-!
# BIH-1340, cross-check (MH-1320)

Second formalization, written without reading `BihLaw.Findings.Bih1340` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1320 and the texts in
`corpus/canton-tuzlanski/zakon-o-drzavnoj-sluzbi-u-tuzlanskom-kantonu/` (the cantonal law, TK) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The cantonal law.** Čl. 109 st. 2: from the day the law 7/17 entered into force (18. 5. 2017), "на подручју Кантона се престаје
примјењивати Закон о намјештеницима у органима државне службе у Федерацији Босне и Херцеговине". Čl. 1 and 2 st. 1: the law
governs the employees of the bodies of the canton, the city and the municipalities. Čl. 101: proceedings begun before that day end
under the law under which they began.

**The federal law.** Čl. 1: "Ovim Zakonom uređuje se radno-pravni status namještenika u organima državne uprave Federacije …,
kantona, grada i općina". Čl. 15 st. 1: the head of the body decides on employees' rights, duties and responsibilities "na osnovu
ovog, drugih zakona i podzakonskih propisa". Čl. 2: the labour law governs only what this law does not. The provisions on pay no
longer apply (Zakon o plaćama i naknadama u organima vlasti, 45/10, čl. 69).

**Reading.** The conduct is whether the head decides under the federal law. The words 'на подручју Кантона' would also reach
federal bodies seated there; the cantonal law does not govern them, and they are left out.

**Priority.** Two legal orders. The federal law keeps no room for cantonal law here (its čl. 79 orders the cantons to repeal their
laws on the employment of employees), and the cantonal law does not give way to it (its čl. 109 st. 2 sets it aside), so no
reconciling rule decides.
-/

namespace BihLaw.Findings.Bih1340CrossCheck

open BihLaw

/-- The body in which the person works. -/
inductive Level where
  | federal
  | cantonal
  | city
  | municipal
  deriving DecidableEq, Repr

/-- TK čl. 2 st. 1: the bodies of the canton, its city and its municipalities. FBiH čl. 1 names the same three
levels, and the federal one. -/
def Level.Local : Level → Prop
  | .federal => False
  | _ => True

/-- What the decision is about. -/
inductive Matter where
  /-- a matter the federal law regulates (posts, duties, appraisal, discipline, end of employment, …) -/
  | regulated
  /-- pay and allowances (45/10 čl. 69) -/
  | pay
  /-- a matter it leaves to the labour law (čl. 2) -/
  | leftToLabourLaw
  deriving DecidableEq, Repr

/-- A decision on the rights, duties or responsibilities of a person employed in a body. -/
structure Situation where
  level : Level
  /-- the body is in Tuzlanski kanton -/
  inCanton : Bool
  /-- the person is an employee (namještenik) -/
  employee : Bool
  matter : Matter
  /-- the day of the decision, YYYYMMDD -/
  day : Nat
  /-- the proceedings began before 18. 5. 2017 -/
  begunBefore : Bool
  deriving DecidableEq, Repr

/-- The conduct: whether the head decides under the federal law on employees. -/
abbrev UnderFederalLaw := Bool

/-- TK čl. 109 st. 2: from 18. 5. 2017 the federal law is not applied; čl. 101 takes out proceedings begun earlier. -/
def notApplied : Norm Situation UnderFederalLaw where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о државној служби у Тузланском кантону"
      gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst"
      article := "čl. 109 st. 2" }
  enacted := 20170518
  scope s := s.level.Local ∧ s.inCanton = true ∧ s.employee = true ∧ 20170518 ≤ s.day
  exceptions :=
    [{ source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о државној служби у Тузланском кантону"
      gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst"
      article := "čl. 101" }
       holds := fun s => s.begunBefore = true }]
  deontic := .duty fun _ c => c = false

/-- FBiH čl. 1, 2 and 15 st. 1: at every level of government the head decides on the matters this law regulates under it; the
provisions on pay no longer apply. -/
def applied : Norm Situation UnderFederalLaw where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 1, čl. 15 st. 1" }
  enacted := 20050816
  scope s := s.employee = true ∧ s.matter ≠ .leftToLabourLaw ∧ 20050816 ≤ s.day
  exceptions :=
    [{ source :=
        { jurisdiction := .fbih, rank := .law
          act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine"
          gazette := "Službene novine Federacije BiH 45/10"
          article := "čl. 69" }
       holds := fun s => s.matter = .pay }]
  deontic := .duty fun _ c => c = true

/-- Every decision on a regulated matter of a local body's employee, in proceedings begun since the cantonal law, is a case. -/
theorem conflict_at (s : Situation) (hl : s.level.Local) (hc : s.inCanton = true) (he : s.employee = true)
    (hm : s.matter = .regulated) (hd : 20170518 ≤ s.day) (hb : s.begunBefore = false) :
    GenuineConflictAt notApplied applied s := by
  refine ⟨⟨⟨⟨hl, hc, he, hd⟩, ?_⟩, ⟨⟨he, by rw [hm]; decide, Nat.le_trans (by decide) hd⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e h
    simp only [notApplied, List.mem_singleton] at h
    subst h
    simp [hb]
  · intro e h
    simp only [applied, List.mem_singleton] at h
    subst h
    simp [hm]
  · intro c h
    exact Bool.noConfusion (h.1.symm.trans h.2)

/-- In 2025 the head of a cantonal ministry in Tuzla decides on the appraisal of an employee: the cantonal law says the federal law
is no longer applied, the federal law says it governs the matter. -/
theorem conflict : GenuineConflict notApplied applied :=
  ⟨⟨.cantonal, true, true, .regulated, 20250115, false⟩,
    conflict_at _ trivial rfl rfl rfl (by decide) rfl⟩

end BihLaw.Findings.Bih1340CrossCheck
