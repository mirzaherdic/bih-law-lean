import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2450: severance of a Bosansko-podrinjski police officer declared surplus with under 15 years of work and over 15 of insurance: 12 net salaries (KU čl. 52 st. 1 tač. b) vs six (ZPS čl. 104 st. 1–2)

Formalized in MH-1838.

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"):
* čl. 52 st. 1: 'Policijski službenik kojem prestaje radni odnos zbog prekobrojnosti ima pravo na otpremninu i to: a) Za penzijski staž osiguranja do 15 godina, naknada
  iznosi 6 neto plaća policijskog službenika, b) Za penzijski staž osiguranja preko 15 godina i više naknada iznosi 12 neto plaća policijskog službenika.'
* čl. 52 st. 2: the net salary is that 'ostvario u posljednjem mjesecu prije proglašenja prekobrojnosti'.
* čl. 11 st. 1: 'svakih efektivno provedenih 12 mjeseci na poslovima i zadacima policijskog službenika računa kao 16 mjeseci staža osiguranja.'
* čl. 3 st. 2: 'Ako je neko pravo iz radnog odnosa različito uređeno drugim propisima i drugim aktima koji regulišu radno-pravne odnose za uposlenike se
  primjenjuje najpovoljnije pravo.'
* čl. 71 st. 1 and 3, 73: applied from 1. 2. 2026 to 31. 12. 2026 and, without a new agreement, at most 90 days more.

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21; "ZPS"):
* čl. 104 st. 1: 'U slučaju prestanka radnog odnosa zbog prekobrojnosti … policijski službenik kojem je prestao radni odnos ima pravo na otpremninu u iznosu od šest njegovih
  posljednjih isplaćenih mjesečnih neto plaća.'
* čl. 104 st. 2: 'Otpremnina iz stava (1) ovog člana policijskom službeniku koji ima najmanje 15 godina radnog staža isplaćuje se u iznosu od 12 njegovih posljednjih
  isplaćenih mjesečnih neto plaća.'
* čl. 115 st. 1: 'Policijskom službeniku svakih efektivno provedenih 12 mjeseci na poslovima i zadacima policijskog službenika računa se kao 16 mjeseci staža osiguranja.'
* čl. 108: 'Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori kojima se uređuju prava i obaveze iz radnih odnosa primjenjuju se na
  policijskog službenika ukoliko nije drugačije određeno ovim Zakonom.'

**The two clauses**, decided as in MH-1070 (`docs/method/conflicts.md`, "A collective agreement against a law").
* KU čl. 3 st. 2 stands in the lower act (FBiH Zakon o radu čl. 141 st. 1: 'u skladu sa zakonom i drugim propisima'), so it cannot put the agreement before a law
  that gives less: encoded as `overrides`, without effect across ranks. Where the law gives more, the agreement itself gives way: encoded as an exception.
* ZPS čl. 108 names the law as the norm to apply, as the hierarchy does (`law_prevails`), and does not cure the lower rule. Read instead as an exception that takes
  such cases out of the agreement, nothing collides (`not_genuine_if_excluded`).

**'Radni staž' and 'staž osiguranja' are two measures in the law.** The law counts 12 months as 16 only 'kao 16 mjeseci staža osiguranja' (čl. 115 st. 1), and writes 'staž
osiguranja' where it means that service (čl. 75 st. 2, 116, 136 st. 1 d) but 'radni staž' in čl. 98 st. 3, 104 st. 2 and 112 st. 2. So the 15 years of čl. 104 are years of work.
This is a reading of the act's own two terms, no definition: the act defines neither. (The federal pay law, BIH-2413, has only 'radni staž' and gives no such contrast; there
the term was left open.) If 'radni staž' took in the increased duration, nothing would collide (`no_collision_if_same_years`): the main doubt.

**'Penzijski staž osiguranja'** (KU) is no term of the pension law, which has 'penzijski staž' and, as its part, 'staž osiguranja' (FBiH Zakon o penzijskom i invalidskom
osiguranju čl. 2 tač. d, e). Both take in the increased duration, and the witness has no special service, so the choice changes nothing.

Modelling choices.
* Situation: an officer whose employment ends as surplus while the agreement applies. Service in whole months. The two texts take the net salary of slightly different months
  (before the declaration; the last ones paid), so there are two fields; the six or 12 last salaries of the law are taken as equal from month to month.
* 'preko 15 godina' is more than 180 months, 'najmanje 15 godina' at least 180.
* Conduct: the severance paid, in KM.
-/

namespace BihLaw.Findings.Bih2450

open BihLaw

/-- A police officer of the canton whose employment ends 'zbog prekobrojnosti' while the agreement applies. -/
structure Surplus where
  /-- months effectively spent on police work (KU čl. 11 st. 1, ZPS čl. 115 st. 1) -/
  policeMonths : Nat
  /-- months of other work under insurance -/
  otherMonths : Nat
  /-- net salary of the last month before the declaration of surplus, in KM (KU čl. 52 st. 2) -/
  netBeforeDeclaration : Nat
  /-- the last monthly net salaries paid, each, in KM (ZPS čl. 104) -/
  netLastPaid : Nat
  deriving Repr

/-- Months of insurance service: 12 months of police work count as 16. A begun block of 12 is counted singly, the lower count. -/
def insuranceMonths (o : Surplus) : Nat := o.policeMonths + 4 * (o.policeMonths / 12) + o.otherMonths

/-- Months of 'radni staž': time spent in employment. -/
def serviceMonths (o : Surplus) : Nat := o.policeMonths + o.otherMonths

def agreementAct : String := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw, act := agreementAct,
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

def lawAct : String := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := lawAct,
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- What ZPS čl. 104 gives, in KM: 12 salaries from 15 years of service (st. 2), six otherwise (st. 1). -/
def lawAmount (o : Surplus) : Nat := (if 180 ≤ serviceMonths o then 12 else 6) * o.netLastPaid

/-- KU čl. 52 st. 1 tač. b with st. 2 (quoted above): 12 net salaries.

Conditions: employment ends as surplus (the situation type); more than 15 years of insurance service; čl. 3 st. 2 as an exception where the law gives more. -/
def agreement : Norm Surplus Nat :=
  { source := agreementSource "čl. 52 st. 1 tač. b"
    enacted := 20260204
    scope := fun o => 180 < insuranceMonths o
    exceptions := [{ source := agreementSource "čl. 3 st. 2", holds := fun o => 12 * o.netBeforeDeclaration < lawAmount o }]
    overrides := fun src => src.act = lawAct
    deontic := .duty fun o c => c = 12 * o.netBeforeDeclaration }

/-- ZPS čl. 104 st. 1 (quoted above): six net salaries.

Conditions: employment ends as surplus (the situation type); st. 2 (at least 15 years of service) as an exception. -/
def law : Norm Surplus Nat :=
  { source := lawSource "čl. 104 st. 1"
    enacted := 20191113
    scope := fun _ => True
    exceptions := [{ source := lawSource "čl. 104 st. 2", holds := fun o => 180 ≤ serviceMonths o }]
    deontic := .duty fun o c => c = 6 * o.netLastPaid }

/-- Exactly 12 years of police work and no other: 16 years of insurance. The net salary of 1.500 KM is for illustration. -/
def witness : Surplus := { policeMonths := 144, otherMonths := 0, netBeforeDeclaration := 1500, netLastPaid := 1500 }

/-- The two collide for every officer with over 15 years of insurance and under 15 of service, where 12 net salaries of the agreement's month are more
than six of the law's. -/
theorem collide_of_service (o : Surplus) (h₁ : 180 < insuranceMonths o) (h₂ : serviceMonths o < 180)
    (h₃ : 6 * o.netLastPaid < 12 * o.netBeforeDeclaration) : Collide agreement law o := by
  have ha : lawAmount o = 6 * o.netLastPaid := by
    unfold lawAmount
    rw [if_neg (Nat.not_le.2 h₂)]
  refine ⟨⟨h₁, ?_⟩, ⟨trivial, ?_⟩, ?_⟩
  · intro e he hh
    have e' := List.mem_singleton.1 he
    subst e'
    have hh' : 12 * o.netBeforeDeclaration < lawAmount o := hh
    omega
  · intro e he hh
    have e' := List.mem_singleton.1 he
    subst e'
    exact Nat.not_le.2 h₂ hh
  · intro c ⟨h₄, h₅⟩
    have e₁ : c = 12 * o.netBeforeDeclaration := h₄
    have e₂ : c = 6 * o.netLastPaid := h₅
    omega

theorem conflict_at_witness : Collide agreement law witness := collide_of_service witness (by decide) (by decide) (by decide)

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- An officer with exactly 12 years, all on police work: 16 years of insurance, so 12 net salaries (18.000 KM) by the agreement; 12 years of 'radni staž', so six (9.000 KM) by
the law. One severance is paid. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law := ⟨witness, conflict_at_witness, unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    conflict_at_witness.2.1 conflict_at_witness.1).2

/-- Control, the other reading of ZPS čl. 108: it takes what the police law regulates out of the agreement. -/
def agreementExcluded : Norm Surplus Nat :=
  { agreement with exceptions := [{ source := lawSource "čl. 108", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

/-- The law with 'radni staž' read as the agreement's insurance service. -/
def lawSameYears : Norm Surplus Nat :=
  { law with exceptions := [{ source := lawSource "čl. 104 st. 2", holds := fun o => 180 ≤ insuranceMonths o }] }

/-- Control: on that reading st. 1 is never reached where the agreement gives 12 salaries; st. 2 gives 12 too. -/
theorem no_collision_if_same_years (o : Surplus) : ¬ Collide agreement lawSameYears o :=
  fun hc => hc.2.1.2 _ (List.mem_singleton.2 rfl) (Nat.le_of_lt hc.1.1)

/-- Control: from 15 years of service the law's st. 1 does not apply; both give 12. -/
theorem no_collision_fifteen (o : Surplus) (h : 180 ≤ serviceMonths o) : ¬ Collide agreement law o :=
  fun hc => hc.2.1.2 _ (List.mem_singleton.2 rfl) h

/-- The law's six salaries read as the least the officer gets. -/
def lawMinimum : Norm Surplus Nat :=
  { law with deontic := .duty fun o c => 6 * o.netLastPaid ≤ c }

/-- Control: on that reading a sum large enough for the agreement honours both, where the net salary is the same. -/
theorem compatible_if_minimum (o : Surplus) (h : o.netBeforeDeclaration = o.netLastPaid) : ¬ Collide agreement lawMinimum o := by
  intro ⟨_, _, hc⟩
  refine hc (12 * o.netBeforeDeclaration) ⟨rfl, ?_⟩
  show 6 * o.netLastPaid ≤ 12 * o.netBeforeDeclaration
  omega

end BihLaw.Findings.Bih2450
