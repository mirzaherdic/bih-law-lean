import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-4428: jobless owner of a registered company without income in Kanton 10: not an unemployed person (K10 law 1/13 čl. 3 tač. a) vs deemed unemployed up to 25 % of the average pay (FBiH law čl. 3 st. 2)

Formalized in MH-3761.

**The cantonal law**: Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije (Narodne novine Hercegbosanske županije 1/13), čl. 3: 'Neuposlenom osobom, glede ovog Zakona, smatra se osoba
sposobna za rad koja nije u radnom odnosu, a koja: a) nema registrirani obrt ili gospodarsko društvo; …' b) is no registered farmer, c) no pensioner, d) no regular pupil or student, e) has an income of at most 25 % of the average pay, f) seeks
work actively. The items are joined, so an owner of a registered company is out whatever the income.

**The federal law**: Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba (Službene novine Federacije BiH 41/01, 22/05, 9/08; unofficial consolidation), čl. 3.
* St. 1: 'Nezaposlenom osobom, u smislu ovog zakona, smatra se osoba sposobna za rad koja nije u radnom odnosu a koja: a) nema registrirano privredno društvo ili drugo pravno lice, odnosno ne ostvaruje dividendu po osnovu udjela u privrednom
  društvu ili drugom pravnom licu; b) nema registriran obrt; c) se ne bavi poljoprivrednom djelatnošću; …'.
* St. 2: 'Osobe iz stava 1. tač. a) i f) smatrat će se nezaposlenim ukoliko njihov prihod ne prelazi mjesečno 25% prosječne plaće u toku prethodne godine prema podacima Federalnog zavoda za statistiku.'

**Reading taken** for st. 2: the 'osobe iz tač. a)' are those item a) is about, owners of a company and receivers of a dividend, and st. 2 takes them back among the unemployed up to the limit. 'Smatrat će se' deems something that would not follow
from st. 1 alone.

**The reading not taken** (`no_collision_if_cap`): they are the persons who meet item a), who have no company, and st. 2 only adds the limit to the conditions of st. 1. Then an owner is not unemployed under federal law either. Čl. 3b st. 1 d) speaks for
it: the service stops keeping a person who 'registrira privredno društvo … odnosno ostvari dividendu … u visini određenoj u članu 3. stav 2.', where the limit stands beside the dividend and not clearly beside the registration. No words of the law
decide between the two, which is why the finding stays a candidate.

The items on which the two laws may differ otherwise (farming, BIH-4429; a craft business, which both leave out) are conditions of both norms, so that the witness touches only item a). What does not decide it: as in BIH-4427 (two legal orders, shared
competence, no clause by which either law gives way).

Conduct: whether the cantonal service keeps the person as unemployed.
-/

namespace BihLaw.Findings.Bih4428

open BihLaw BihLaw.Patterns

/-- A person who asks the employment service of Kanton 10 to be kept as unemployed. -/
structure Person where
  /-- 'sposobna za rad' -/
  fitForWork : Bool
  /-- 'u radnom odnosu' -/
  employed : Bool
  /-- has a registered company ('gospodarsko društvo', 'privredno društvo') -/
  company : Bool
  /-- has a registered craft business ('obrt') -/
  craft : Bool
  /-- does farming, registered or not -/
  farms : Bool
  pensioner : Bool
  /-- regular pupil or student -/
  student : Bool
  /-- seeks work actively (cantonal čl. 4, federal čl. 3a) -/
  seeksWork : Bool
  /-- monthly income from every source, dividends included, as a share of last year's average pay -/
  income : Qty .basisPoint
  deriving Repr

inductive Status where
  | unemployed
  | notUnemployed
  deriving Repr, DecidableEq

def canton (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 1/13", article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba",
    gazette := "Službene novine Federacije BiH 41/01, 22/05, 9/08", article }

/-- The conditions of both articles other than the company and the income. -/
def Otherwise (p : Person) : Prop :=
  p.fitForWork = true ∧ p.employed = false ∧ p.craft = false ∧ p.farms = false ∧ p.pensioner = false ∧
    p.student = false ∧ p.seeksWork = true

/-- Cantonal čl. 3 tač. a, quoted above. Condition: the person has a registered company. Compliant: not kept as unemployed. -/
def ownerOut : Norm Person Status :=
  { source := canton "čl. 3 tač. a", enacted := 20130122
    scope := fun p => p.company = true
    deontic := .duty fun _ s => s = .notUnemployed }

/-- Federal čl. 3 st. 2 with st. 1 tač. a, quoted above, on the reading taken. Conditions: the rest of st. 1; the person has a company; an income of at most 25 % of the average pay. Compliant: kept as unemployed. -/
def ownerIn : Norm Person Status :=
  { source := federal "čl. 3 st. 2"
    scope := fun p => Otherwise p ∧ p.company = true ∧ p.income ≤ pct 25
    deontic := .duty fun _ s => s = .unemployed }

/-- A worker who has owned a dormant company for years loses the job, has no income and looks for work. -/
def owner : Person :=
  { fitForWork := true, employed := false, company := true, craft := false, farms := false, pensioner := false,
    student := false, seeksWork := true, income := pct 0 }

theorem collide : Collide ownerOut ownerIn owner :=
  ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, rfl, by decide⟩,
    fun _ h => Status.noConfusion (h.1.symm.trans h.2)⟩

/-- The witness in words: a worker who has long owned a dormant company loses the job, has no income and looks for work. The cantonal law leaves out whoever has a registered company; the federal law, as read here, deems the owner unemployed while the
income is within the limit. The service keeps the person as unemployed or it does not. Two legal orders, and neither law gives way to the other. -/
theorem conflict : GenuineConflict ownerOut ownerIn :=
  ⟨owner, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Federal čl. 3 on the reading not taken: no company, and the limit of st. 2 as one more condition. -/
def capOnly : Norm Person Status :=
  { ownerIn with scope := fun p => Otherwise p ∧ p.company = false ∧ p.income ≤ pct 25 }

/-- On that reading nothing collides: the federal law does not deem an owner unemployed. -/
theorem no_collision_if_cap : ¬ GenuineConflict ownerOut capOnly :=
  not_genuine_of_no_collide fun _ h => Bool.noConfusion (h.1.1.symm.trans h.2.1.1.2.1)

/-- Above the limit nothing collides. -/
theorem no_collision_above_limit (p : Person) (h : pct 25 < p.income) : ¬ Collide ownerOut ownerIn p :=
  fun hc => Nat.not_le_of_lt h hc.2.1.1.2.2

end BihLaw.Findings.Bih4428
