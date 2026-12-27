import BihLaw.Defeasible

/-!
# BIH-3892: Brčko worker's salary above 1.000 KM a month: enforcement without limit on the part above 1.000 KM (Zakon o izvršnom postupku čl. 157 st. 2) vs at most one half or one third of the salary (Zakon o radu čl. 97 st. 3)

Formalized and rejected in MH-2615 (`settled`, `not_genuine`). Službeni glasnik Brčko distrikta BiH 29/26 and 12/25 (official consolidated texts).

* Enforcement law čl. 157 st. 2: 'Ograničenje izvršenja na novčanim potraživanjima izvršenika iz stava 1 ovog člana primjenjuje se samo ako potraživanje ne prelazi 1.000,00 KM mjesečno. Ako su potraživanja veća od 1.000,00 KM mjesečno, ograničenje se primjenjuje do iznosa potraživanja od 1.000,00 KM mjesečno, a na preostalom
  dijelu potraživanja može se provesti izvršenje bez ograničenja.' St. 1: salaries, what replaces them, and pensions; one half for maintenance and claims for damage to health or lost maintenance, one third for other claims.
* Labour law čl. 97 st. 3: 'Najviše jedna polovina plate ili naknade plate radnika može se prisilno obustaviti radi ispunjenja obaveze zakonskog izdržavanja, a za ostale obaveze može se prisilno obustaviti najviše jedna trećina plate radnika.' St. 2: 'Prinudno izvršenje na plati ili naknadi plate radnika provodi se u skladu
  s odredbama propisa o izvršnom postupku.'
* Enforcement law čl. 1 st. 1: 'ako posebnim zakonom nije drugačije određeno'. Labour law čl. 1: 'ako posebnim zakonom nije drugačije određeno'.

**Dates.** Čl. 157 is word for word that of the law as adopted (39/13, in force 5. 12. 2013); 47/17 and 2/21 do not touch it. Čl. 97 is that of the law as adopted (34/19, in force 1. 1. 2020); 2/21, 6/21 and 15/22 do not touch it. So the labour law is the later one.

**Why it is settled.** The conditions cross (pensions; salaries up to 1.000 KM), so *lex specialis* orders nothing, and the later law prevails: čl. 97 st. 3. The clause of the enforcement law points the same way: for a worker's salary the labour law is the special one (`settled_with_clause`).

**The two references back. Inferences, not clauses.**
1. *Čl. 97 st. 2* sends to the enforcement rules for how enforcement is carried out. It stands beside st. 3 in one article; if it also brought in čl. 157 st. 2, st. 3 would mean nothing for salaries above 1.000 KM. The enforcement rules themselves give way to a special law, so the reference leads back to st. 3.
   Read as a clause by which st. 3 gives way, it would point against the later date and the conflict would be genuine (`conflict_if_st2_gives_way`).
2. *Čl. 1 of the labour law* gives way to a special law. The enforcement law has one rule for all income of every debtor and is not special for salaries. If each law were special to the other, the conflict would be genuine (`conflict_if_each_gives_way`).
-/

namespace BihLaw.Findings.Bih3892

inductive Kind where
  | salary
  | pension
  deriving Repr, DecidableEq

inductive Claim where
  | maintenance
  /-- damage to health, lost ability to work, or maintenance lost by the provider's death -/
  | healthDamage
  | other
  deriving Repr, DecidableEq

/-- Enforcement on a debtor's monthly income; a salary is that of a worker under the labour law of the District. -/
structure Income where
  kind : Kind
  claim : Claim
  /-- in fening -/
  monthly : Nat
  deriving Repr

/-- The amount taken each month, in fening. -/
abbrev Taken := Nat

/-- Enforcement law čl. 157 st. 1: a half or a third. -/
def denEnforcement : Claim → Nat
  | .other => 3
  | _ => 2

/-- Labour law čl. 97 st. 3: a half for maintenance only, else a third. -/
def denLabour : Claim → Nat
  | .maintenance => 2
  | _ => 3

def enforcementLaw : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 29/26", article := "čl. 157 st. 2" }

def labourLaw : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)", article := "čl. 97 st. 3" }

/-- Čl. 157 st. 2 (quoted above): income of st. 1 above 1.000 KM. -/
def restWithoutLimit : Norm Income Taken :=
  { source := enforcementLaw
    enacted := 20131205
    scope := fun i => 100000 < i.monthly
    deontic := .permission fun i c => c ≤ (i.monthly - 100000) + 100000 / denEnforcement i.claim }

/-- Čl. 97 st. 3 (quoted above): a worker's salary of any amount. -/
def shareOfSalary : Norm Income Taken :=
  { source := labourLaw
    enacted := 20200101
    scope := fun i => i.kind = .salary
    deontic := .duty fun i c => c * denLabour i.claim ≤ i.monthly }

/-- A salary of 2.000 KM and an ordinary claim. -/
def witness : Income := ⟨.salary, .other, 200000⟩

/-- The words do collide: 1.333 KM can be taken by the one law, 666 KM by the other. -/
theorem collision : Collide restWithoutLimit shareOfSalary witness :=
  ⟨Norm.applies_of_no_exceptions rfl (by decide : (100000 : Nat) < 200000), Norm.applies_of_no_exceptions rfl rfl, 133333,
    (by decide : 133333 ≤ (200000 - 100000) + 100000 / 3), (by decide : ¬ 133333 * 3 ≤ 200000)⟩

/-- The enforcement rule is not narrower: it covers pensions. -/
theorem not_narrower : ¬ MoreSpecific restWithoutLimit shareOfSalary :=
  not_moreSpecific_of (t := ⟨.pension, .other, 200000⟩) (by decide : (100000 : Nat) < 200000) (fun h => Kind.noConfusion h)

/-- The later labour law prevails, and no rule points to the enforcement law. -/
theorem settled : Settled shareOfSalary restWithoutLimit := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_narrower hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim (fun h => h) fun h => h.1

theorem not_genuine : ¬ GenuineConflict restWithoutLimit shareOfSalary :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## Controls -/

/-- Čl. 1 st. 1 of the enforcement law, with the labour law as the special law for a worker's salary. -/
def restWithClause : Norm Income Taken :=
  { restWithoutLimit with yields := fun src => src.act = labourLaw.act }

theorem settled_with_clause : Settled shareOfSalary restWithClause := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_narrower hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim (fun h => h) fun h => h.1

/-- Not taken: čl. 97 st. 2, or čl. 1 of the labour law, as a clause by which čl. 97 st. 3 gives way to the enforcement law. -/
def shareGivingWay : Norm Income Taken :=
  { shareOfSalary with yields := fun src => src.act = enforcementLaw.act }

theorem conflict_if_st2_gives_way : GenuineConflict restWithoutLimit shareGivingWay :=
  ⟨witness, collision, fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩, fun h => h.2 .express (Or.inl rfl)⟩

theorem conflict_if_each_gives_way : GenuineConflict restWithClause shareGivingWay :=
  ⟨witness, collision, fun h => h.2 .express (Or.inl rfl), fun h => h.2 .express (Or.inl rfl)⟩

end BihLaw.Findings.Bih3892
