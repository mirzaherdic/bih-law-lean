import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1141, cross-check (MH-1233)

Second formalization, written without reading `BihLaw.Findings.Bih1141` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1233 and the texts in
`corpus/canton-hercegovacko-neretvanski/zakon-o-predskolskom-odgoju/` and
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/`.

**The texts.**

* Canton, čl. 7 st. 4: "Dječji vrtić mogu osnovati i druge domaće pravne i fizičke osobe (u daljnjem tekstu: dječji vrtić u privatnom
  vlasništvu) uz prethodno pribavljenu suglasnost općinskog tijela uprave …"
* Canton, čl. 8 st. 4: "Akt o osnivanju dječjeg vrtića u privatnom vlasništvu donosi domaća pravna, odnosno fizička osoba koja ga
  osniva."
* State, čl. 18 st. 3: "Privatnu predškolsku ustanovu mogu osnovati domaća i strana fizička i pravna lica, u skladu s principima
  utvrđenim ovim zakonom i ostalim uvjetima i kriterijima utvrđenim u propisima u oblasti odgoja i obrazovanja."
* State, čl. 3: the cantons "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom"; čl. 51: they had six months
  to bring their laws into line.

**Readings.**

* Čl. 7 of the canton lists who may found a kindergarten (a municipality, several, the canton's Government, 'druge domaće' persons), and
  čl. 8 lets the founding act of a private one be adopted only by a domestic person. Čl. 7 alone is worded as a permission, but
  čl. 8 st. 4 is not: without an act of a domestic founder there is no private kindergarten. That is the duty.
* The state law's 'ostalim uvjetima i kriterijima' are conditions a founder has to meet. They do not hand to the canton the question
  who may found, which the same sentence answers ('domaća i strana'), so they are no clause by which the state norm yields. They are
  kept as a condition of the permission: the founder meets everything the law of education asks apart from being domestic.
-/

namespace BihLaw.Findings.Bih1141CrossCheck

open BihLaw

inductive Origin where
  | domaca
  | strana
  deriving DecidableEq, Repr

inductive PersonKind where
  | fizicka
  | pravna
  deriving DecidableEq, Repr

/-- A private person's plan to found a kindergarten in the canton. -/
structure Situation where
  /-- the day of the founding act, `YYYYMMDD` -/
  day : Nat
  /-- the kindergarten is to be private (canton čl. 7 st. 4; state čl. 18 st. 3) -/
  isPrivate : Bool
  /-- the municipal body has given its consent (canton čl. 7 st. 4) -/
  municipalConsent : Bool
  /-- the plan keeps to the principles of the state law and meets the other conditions of the law of education (state čl. 18 st. 3;
  canton čl. 9 and 12) -/
  otherConditionsMet : Bool
  deriving DecidableEq, Repr

/-- The founder who adopts the founding act. -/
structure Conduct where
  origin : Origin
  kind : PersonKind
  deriving DecidableEq, Repr

/-- Čl. 7 st. 4 and čl. 8 st. 4. Condition: a private kindergarten in the canton, since 15. 8. 2000 (čl. 92). Duty: its founder, who
adopts the founding act, is a domestic natural or legal person. -/
def domesticFounder : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
      act := "Zakon o predškolskom odgoju"
      gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00"
      article := "čl. 7 st. 4, čl. 8 st. 4" }
  enacted := 20000815
  scope s := 20000815 ≤ s.day ∧ s.isPrivate = true
  deontic := .duty fun _ c => c.origin = .domaca

/-- Čl. 18 st. 3. Conditions: a private preschool institution, since 21. 11. 2007 (čl. 55); the principles of the law and the other
conditions are met, the municipal consent among them. Allows: a founder who is a domestic or foreign, natural or legal person. -/
def anyFounder : Norm Situation Conduct where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
      gazette := "Službeni glasnik BiH 88/07"
      article := "čl. 18 st. 3" }
  enacted := 20071121
  scope s := 20071121 ≤ s.day ∧ s.isPrivate = true ∧ s.municipalConsent = true ∧ s.otherConditionsMet = true
  deontic := .permission fun _ c =>
    (c.origin = .domaca ∨ c.origin = .strana) ∧ (c.kind = .fizicka ∨ c.kind = .pravna)

def witness : Situation := { day := 20261224, isPrivate := true, municipalConsent := true, otherConditionsMet := true }

/-- For every private kindergarten the state law lets anyone found, the cantonal law shuts out a foreign founder. -/
theorem collide_always {s : Situation} (h : anyFounder.scope s) : Collide domesticFounder anyFounder s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Nat.le_trans (by decide) h.1, h.2.1⟩, Norm.applies_of_no_exceptions rfl h,
    ⟨.strana, .pravna⟩, ⟨Or.inr rfl, Or.inr rfl⟩, fun e => by cases e⟩

/-- A foreign company with the municipality's consent, meeting every other condition, founds a private kindergarten in the canton. The
state law allows it; under the cantonal law only a domestic person may found it and adopt its founding act. The norms are of
different legal orders and neither yields. -/
theorem conflict : GenuineConflict domesticFounder anyFounder :=
  ⟨witness, collide_always ⟨by decide, rfl, rfl, rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1141CrossCheck
