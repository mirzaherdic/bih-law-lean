import BihLaw.Definitions

/-!
# BIH-1989 (rejected): 'namjenski prihodi' in the FBiH budget law (čl. 2 tač. 40 against čl. 47 st. 1)

`definition_defect`, failure `unsatisfiable` as recorded (MH-1082), rejected in MH-1429. Zakon o budžetima u Federaciji Bosne i Hercegovine
(Službene novine Federacije BiH 102/13 … 6/26; the amendments applied in `corpus/`):
* čl. 2 tač. 40: 'namjenski prihodi su prihodi čije je korištenje i namjena utvrđena posebnim propisima;'
* čl. 47 st. 1: 'Namjenski prihodi su javni prihodi koji su utvrđeni u skladu s posebnim zakonima i čije je korištenje i namjena utvrđeno tim
  zakonima, kao i donacije, prihodi od prodaje ili zamjene imovine u vlasništvu Federacije i namjenski primici od zaduživanja, emisije
  vrijednosnih papira i prodaje dionica i učešća.'
* čl. 2 tač. 15: 'donacija je namjenski prihod budžeta, budžetskih i vanbudžetskih korisnika i vanbudžetskih fondova ostvaren davanjima …'.

**The candidate's reading** (`Role.exclusive`): each is a full definition. A donation whose purpose only the donor's contract sets is then
earmarked revenue under čl. 47 st. 1 and not under tač. 40 (`exclusive_unsatisfiable`).

**Why it is rejected** (`Role.together`): the act does not treat tač. 40 as closed.
* Tač. 15, in the same glossary, calls every donation 'namjenski prihod', whoever set its purpose. With tač. 40 closed the glossary would
  contradict itself without čl. 47.
* Čl. 47 st. 1 repeats the content of tač. 40 and adds further revenue with 'kao i'. That is the form of an extension.
* One amending law, 25a/22, wrote both in their present words (its čl. 1 and čl. 27). Čl. 47 is not a remnant that a later glossary
  overlooked.
Read together, each provision names revenue that counts, and the term covers what either names. The definitions then have a meaning
(`together_satisfiable`) and only one (`together_determined`).

Against it: čl. 49 st. 2 lists 'donacije' beside 'namjenski prihodi'. The list also has overlapping items otherwise ('pomoći', 'transferi za
posebne namjene') and shows no more than care to name each source.
-/

namespace BihLaw.Findings.Bih1989

open BihLaw BihLaw.Definitions

def budgetLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
    article }

/-- The one term the set defines. -/
inductive Term where
  | namjenskiPrihod
  deriving DecidableEq, Repr

/-- An inflow of the budget, with the facts the definitions ask about. -/
structure Inflow where
  /-- tač. 40: 'čije je korištenje i namjena utvrđena posebnim propisima' -/
  purposeByRegulation : Bool
  /-- čl. 47 st. 1: a public revenue set under special laws, 'čije je korištenje i namjena utvrđeno tim zakonima' -/
  publicRevenueByLaw : Bool
  /-- 'donacije' -/
  donation : Bool
  /-- 'prihodi od prodaje ili zamjene imovine u vlasništvu Federacije' -/
  saleOfProperty : Bool
  /-- 'namjenski primici od zaduživanja, emisije vrijednosnih papira i prodaje dionica i učešća' -/
  earmarkedReceipt : Bool
  deriving DecidableEq, Repr

/-- How the provisions work side by side. -/
inductive Role where
  /-- each is a full definition: what it does not name is not earmarked revenue (the candidate's reading) -/
  | exclusive
  /-- each names revenue that counts, and the term covers what any of them names -/
  | together
  deriving DecidableEq, Repr

def words40 (x : Inflow) : Bool := x.purposeByRegulation
def words47 (x : Inflow) : Bool := x.publicRevenueByLaw || x.donation || x.saleOfProperty || x.earmarkedReceipt
/-- What tač. 15 adds: a donation is earmarked revenue. -/
def words15 (x : Inflow) : Bool := x.donation

def either (x : Inflow) : Bool := words40 x || words47 x || words15 x

/-- čl. 2 tač. 40 (quoted above). -/
def def40 (r : Role) : Definition Term Inflow :=
  { term := .namjenskiPrihod, source := budgetLaw "čl. 2 tač. 40",
    scope := "Termini koji se koriste u ovome zakonu imaju sljedeće značenje:",
    quote := "namjenski prihodi su prihodi čije je korištenje i namjena utvrđena posebnim propisima;",
    meaning := fun _ x => match r with
      | .exclusive => words40 x
      | .together => either x }

/-- čl. 47 st. 1 (quoted above). -/
def def47 (r : Role) : Definition Term Inflow :=
  { term := .namjenskiPrihod, source := budgetLaw "čl. 47 st. 1", scope := "",
    quote := "Namjenski prihodi su javni prihodi koji su utvrđeni u skladu s posebnim zakonima i čije je korištenje i namjena utvrđeno tim zakonima, kao i donacije, prihodi od prodaje ili zamjene imovine u vlasništvu Federacije i namjenski primici od zaduživanja, emisije vrijednosnih papira i prodaje dionica i učešća.",
    meaning := fun _ x => match r with
      | .exclusive => words47 x
      | .together => either x }

def namjenskiPrihodi (r : Role) : DefinitionSet Term Inflow :=
  { defs := [def40 r, def47 r],
    defined := by intro t; cases t; exact ⟨def40 r, by simp, rfl⟩,
    readings := [
      { words := "namjenski prihodi su prihodi čije je korištenje i namjena utvrđena posebnim propisima",
        source := budgetLaw "čl. 2 tač. 40",
        taken := match r with
          | .exclusive => "a closed definition for the whole act"
          | .together => "the main case; čl. 47 st. 1 ('kao i') and čl. 2 tač. 15 add to it",
        why := "Čl. 2 tač. 15 calls every donation 'namjenski prihod'; čl. 47 st. 1 repeats tač. 40 and adds with 'kao i'; 25a/22 wrote both." }] }

/-- A donation whose purpose only the donor's contract sets. -/
def donacija : Inflow :=
  { purposeByRegulation := false, publicRevenueByLaw := false, donation := true, saleOfProperty := false, earmarkedReceipt := false }

/-- On the candidate's reading no meaning satisfies both. -/
theorem exclusive_unsatisfiable : DefinitionUnsatisfiable (namjenskiPrihodi .exclusive) := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm (def40 .exclusive) (by simp [namjenskiPrihodi])) donacija
  have h₂ := congrFun (hm (def47 .exclusive) (by simp [namjenskiPrihodi])) donacija
  have h₁ : m .namjenskiPrihod donacija = false := h₁
  have h₂ : m .namjenskiPrihod donacija = true := h₂
  exact Bool.noConfusion (h₁.symm.trans h₂)

/-- With tač. 40 closed, tač. 15 of the same glossary already contradicts it, čl. 47 aside. -/
theorem glossary_against_itself : words15 donacija = true ∧ words40 donacija = false := ⟨rfl, rfl⟩

/-- **The rejection.** Read together, the definitions have a meaning. -/
theorem together_satisfiable : ¬ DefinitionUnsatisfiable (namjenskiPrihodi .together) :=
  not_unsatisfiable_of_satisfied (m := fun _ => either) (by
    intro d hd
    simp only [namjenskiPrihodi, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

/-- … and only one. -/
theorem together_determined : (namjenskiPrihodi .together).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  exact (h₁ (def40 .together) (by simp [namjenskiPrihodi])).trans (h₂ (def40 .together) (by simp [namjenskiPrihodi])).symm

end BihLaw.Findings.Bih1989
