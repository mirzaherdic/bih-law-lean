import BihLaw.Defeasible

/-!
# BIH-1825, cross-check (MH-1691)

Entry into force of a municipal regulation in Hercegovačko-neretvanski kanton before its publication.
Written from the articles alone, before the first formalization was opened.

Outside the norms, but read for them:
* Ustav Federacije BiH čl. V.4: "Ustavi kantona moraju biti u skladu sa ovim ustavom." A priority of the
  federal constitution, not a clause by which the canton's article gives way: `outranks`, not `yields`.
* Ustav HNK čl. 9 a): the canton "djeluje u skladu sa Ustavom Federacije i ovim Ustavom". A duty to comply with
  both; it does not say that čl. 73 applies only where the federal constitution is silent.
* Ustav HNK čl. 66 st. 2: "Statut općine i drugi propisi moraju biti u skladu sa Ustavom Federacije, ovim
  Ustavom i kantonalnim zakonodavstvom." It binds the municipality to both constitutions; it does not say that
  čl. 73 gives way.
* Čl. 73 names the municipality's gazette, čl. VI.5 st. 3 none. Publication anywhere is counted, and the witness
  is published nowhere in time.
-/

namespace BihLaw.Findings.Bih1825CrossCheck

/-- Where the municipality lies. -/
inductive Kanton where
  | hercegovackoNeretvanski
  | drugi
  deriving DecidableEq

/-- Who issued the regulation. Both articles speak of 'općinski propisi'; a city has its own provisions
(čl. VI.A and VI.C of the federal constitution). -/
inductive Donosilac where
  | opcina
  | grad
  deriving DecidableEq

/-- A local regulation. Days are counted from its adoption. -/
structure Propis where
  kanton : Kanton
  donosilac : Donosilac
  /-- The day of entry into force the regulation itself sets. -/
  utvrdjeni_dan : Nat
  /-- The days it is published, in the municipality's gazette or elsewhere. -/
  dani_objave : List Nat

/-- The regulation has been published, in any official gazette, on `dan` or earlier. -/
def Propis.objavljenDo (p : Propis) (dan : Nat) : Prop :=
  ∃ d ∈ p.dani_objave, d ≤ dan

def ustavHnk : Source where
  jurisdiction := .canton "Hercegovačko-neretvanski"
  rank := .constitution
  act := "Ustav Hercegovačko-neretvanskog kantona"
  gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04"
  article := "čl. 73"

def ustavFbih : Source where
  jurisdiction := .fbih
  rank := .constitution
  act := "Ustav Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
  article := "čl. VI.5 st. 3"

/-- Ustav HNK čl. 73: "Općinski propisi stupaju na snagu kao što je u njima propisano, ali u pravilu ne prije
nego što budu objavljeni u službenom glasilu općine."
Conditions: a regulation of a municipality of this canton. Content: it takes effect on the day it sets. 'U
pravilu' makes prior publication the rule and leaves room to depart from it, and names no condition for that. -/
def dopustenje : Norm Propis Nat where
  source := ustavHnk
  scope p := p.donosilac = .opcina ∧ p.kanton = .hercegovackoNeretvanski
  deontic := .permission fun p dan => dan = p.utvrdjeni_dan

/-- Ustav Federacije BiH čl. VI.5 st. 3: "Općinski propisi stupaju na snagu kao što je u njima propisano ali ne
prije nego što budu objavljeni."
Conditions: a regulation of a municipality of the Federation. Content: no entry into force before publication,
without exception.
Its priority over cantonal constitutions: čl. V.4, "Ustavi kantona moraju biti u skladu sa ovim ustavom." -/
def zabrana : Norm Propis Nat where
  source := ustavFbih
  scope p := p.donosilac = .opcina
  outranks := fun src => src = ustavHnk
  deontic := .duty fun p dan => p.objavljenDo dan

/-- A regulation of a municipality of the canton, adopted on day 0, that sets day 10 for its entry into force
and is published only on day 20. -/
def primjer : Propis where
  kanton := .hercegovackoNeretvanski
  donosilac := .opcina
  utvrdjeni_dan := 10
  dani_objave := [20]

theorem unsettled : ¬ Settled dopustenje zabrana ∧ ¬ Settled zabrana dopustenje :=
  unsettled_of_order_ne (by simp [dopustenje, zabrana, ustavHnk, ustavFbih]) (fun h => h) (fun h => h)

/-- **The conflict.** Witness: `primjer`. Čl. 73 of the cantonal constitution lets it take effect on
day 10, the day it sets; the federal constitution forbids that before its publication on day 20. -/
theorem conflict : GenuineConflict dopustenje zabrana := by
  refine ⟨primjer, ⟨⟨⟨rfl, rfl⟩, by simp [dopustenje]⟩, ⟨rfl, by simp [zabrana]⟩, 10, rfl, ?_⟩, unsettled⟩
  rintro ⟨d, hd, hle⟩
  simp [primjer] at hd
  omega

/-- The federal provision is the one to apply where the two collide (čl. V.4): a finding, not a settled pair. -/
theorem federal_prevails : PrevailsBy .superior zabrana dopustenje :=
  ⟨Or.inr (Or.inr rfl), fun h => h⟩

/-- The permission on a narrower reading: a departure from the rule is lawful only in the cases `Odstupanje`,
which the article does not name. -/
def dopustenjeSamo (Odstupanje : Propis → Prop) : Norm Propis Nat :=
  { dopustenje with scope := fun p => dopustenje.scope p ∧ Odstupanje p }

/-- **Control.** Whatever the cases of departure are, the conflict stays as soon as one of them is a
municipal regulation whose own day comes before any publication. -/
theorem conflict_whatever_departure (Odstupanje : Propis → Prop) (p : Propis)
    (hh : dopustenje.scope p) (hf : zabrana.scope p) (ho : Odstupanje p)
    (hd : ¬ p.objavljenDo p.utvrdjeni_dan) : GenuineConflict (dopustenjeSamo Odstupanje) zabrana :=
  ⟨p, ⟨⟨⟨hh, ho⟩, by simp [dopustenjeSamo, dopustenje]⟩, ⟨hf, by simp [zabrana]⟩, _, rfl, hd⟩,
    unsettled_of_order_ne (by simp [dopustenjeSamo, dopustenje, zabrana, ustavHnk, ustavFbih])
      (fun h => h) (fun h => h)⟩

/-- Added after the comparison with the first module, which reads 'u pravilu' as an open term: the same condition here.
If the body that adopts the regulation may treat `primjer` as a case outside the rule, the conflict holds. -/
theorem conflict_open_term (t : OpenTerm Propis) (h : Determined [t] primjer) :
    GenuineConflict (dopustenjeSamo t.Holds) zabrana :=
  conflict_whatever_departure t.Holds primjer ⟨rfl, rfl⟩ rfl (h t (List.mem_singleton.2 rfl))
    (by rintro ⟨d, hd, hle⟩; simp [primjer] at hd hle; omega)

/-- **Control.** Where the regulation is published by the day it sets, the two never collide. -/
theorem no_collision_when_published (p : Propis) (h : p.objavljenDo p.utvrdjeni_dan) :
    ¬ Collide dopustenje zabrana p := by
  rintro ⟨_, _, dan, hdan, hn⟩
  subst hdan
  exact hn h

end BihLaw.Findings.Bih1825CrossCheck
