import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1543: seniority increase of a Kanton Sarajevo police officer: each started year, at most 24 % (KU čl. 27 st. 3) vs each full year, at most 20 % (KS 25/06 čl. 86 tač. b)

Formalized in MH-1070.

Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona Sarajevo 13/26; "KU"):
* čl. 27 st. 3: 'Plata iz stava (2) ovog člana se povećava za 0,6% (minuli rad) za svaku započetu godinu staža osiguranja, s tim da ukupno
  povećanje ne može biti veće od 24%.'
* čl. 3 st. 3: 'Ako je neko pravo iz radnog odnosa različito uređeno odredbama važećeg Zakona o radu ili drugim propisima koji definišu
  radnopravne odnose, ovim ili drugim kolektivnim ugovorom, … za uposlenike se primjenjuje najpovoljnije pravo.'
* čl. 81: applied from 1. 1. 2026 to 31. 12. 2027; in force from the signing (25. 3. 2026).

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 25/06, 4/08; "25/06"), čl. 86 tač. b: 'plaća se uvećava za
0,6% za svaku punu godinu radnog staža, s tim da ukupno povećanje ne može biti veće od 20%.'

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26; "38/18"):
* čl. 133 st. 2: čl. 84–96 of 25/06 'će se nastaviti primjenjivati do donošenja Zakona o platama i naknadama policijskih službenika Kantona
  Sarajevo'. No such law is in the act lists the corpus notes report.
* čl. 93: 'Zakon o radu Federacije Bosne i Hercegovine, ostali zakoni, podzakonski akti i kolektivni ugovori kojima se uređuju prava i obaveze iz
  radnih odnosa primjenjuju se na policijske službenike, ukoliko nije drugačije određeno ovim zakonom.'

**The two clauses, decided for BIH-1543 to 1546.**
* KU čl. 3 st. 3 does not settle the pair for the agreement. It stands in the lower act: an agreement regulates rights 'u skladu sa zakonom i drugim
  propisima' (FBiH Zakon o radu čl. 141 st. 1). The law that lets an agreement give more than the law speaks only of rights 'utvrđenih ovim
  zakonom' (čl. 19 st. 2), and reaches police officers only where the police law does not provide otherwise (38/18 čl. 93). The clause is encoded as
  `overrides`; across ranks it has no effect.
* 38/18 čl. 93 names the law as the norm to apply, and so does the hierarchy (`law_prevails`). It is read as a clause of the higher act on acts below
  it, which does not cure the lower rule (`docs/method/conflicts.md`): the agreement is made for police officers alone, claims to apply to them and
  binds the Uprava policije (čl. 2 st. 1 tač. c). Read instead as an exception that takes such cases out of the agreement, nothing collides
  (`not_genuine_if_excluded`).

Modelling choices.
* Situation: a police officer of the canton and a salary for work between 1. 1. 2026 and 31. 12. 2027. Started years of insurance and full years of
  service are two measures and stay two fields.
* Conduct: the seniority increase paid, in basis points of the salary it is counted on.
* `enacted` of the law is the day 38/18 entered into force, as in BIH-1410; across ranks dates decide nothing.
-/

namespace BihLaw.Findings.Bih1543

open BihLaw BihLaw.Patterns

/-- A police officer of Kanton Sarajevo (38/18 čl. 2) paid for work in the period of KU čl. 81. -/
structure Officer where
  /-- 'započeta godina staža osiguranja' -/
  startedInsuranceYears : Nat
  /-- 'puna godina radnog staža' -/
  fullServiceYears : Nat
  deriving Repr

def lawAct : String := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)"

/-- KU čl. 27 st. 3 (quoted above): 0,6 % for each started year, at most 24 %.

Conditions: a police officer of the canton in the period of application (the situation type). -/
def agreement : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .bylaw,
                act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 13/26", article := "čl. 27 st. 3" }
    enacted := 20260325
    scope := fun _ => True
    overrides := fun src => src.act = lawAct
    deontic := exactly fun o => ⟨min (60 * o.startedInsuranceYears) 2400⟩ }

/-- 25/06 čl. 86 tač. b, kept applied by 38/18 čl. 133 st. 2 (quoted above): 0,6 % for each full year, at most 20 %.

Conditions: a police officer of the canton (the situation type). -/
def law : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := lawAct,
                gazette := "Službene novine Kantona Sarajevo 25/06, 4/08", article := "čl. 86 st. 1 tač. b" }
    enacted := 20180921
    scope := fun _ => True
    deontic := exactly fun o => ⟨min (60 * o.fullServiceYears) 2000⟩ }

/-- 39 full years, the 40th begun, all of them in the service. -/
def witness : Officer := { startedInsuranceYears := 40, fullServiceYears := 39 }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- An officer with 39 full years and the 40th begun: the agreement orders an increase of 24 %, the law one of 20 %, which it says may not be
exceeded. One increase is paid. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    clash_exactly (by decide)⟩, unsettled⟩

/-- The two collide already in the first years: whenever one more year is started than is full. -/
theorem collide_of_started (o : Officer) (h : o.startedInsuranceYears = o.fullServiceYears + 1) :
    Collide agreement law o := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (60 * o.startedInsuranceYears) 2400 ≠ min (60 * o.fullServiceYears) 2000
  omega

/-- The law's 20 % alone, as a limit on what may be paid. -/
def lawCeiling : Norm Officer (Qty .basisPoint) :=
  { law with deontic := atMost fun _ => ⟨2000⟩ }

/-- The conflict does not need the law's rate: from the 34th started year the agreement passes the law's limit itself. -/
theorem collide_ceiling (o : Officer) (h : 34 ≤ o.startedInsuranceYears) : Collide agreement lawCeiling o := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h₁, h₂⟩
  have h₂' : c.val ≤ 2000 := h₂
  rw [show c = ⟨min (60 * o.startedInsuranceYears) 2400⟩ from h₁] at h₂'
  have h₃ : min (60 * o.startedInsuranceYears) 2400 ≤ 2000 := h₂'
  omega

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl trivial)).2

/-- Control, the other reading of 38/18 čl. 93: it takes what the police law regulates out of the agreement. -/
def agreementExcluded : Norm Officer (Qty .basisPoint) :=
  { agreement with exceptions := [
      { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
                    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article := "čl. 93" }
        holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

/-- Control: where started and full years are equal in number, up to 33, both give the same increase. -/
theorem no_collision_equal (o : Officer) (h : o.startedInsuranceYears = o.fullServiceYears) (h₁ : o.fullServiceYears ≤ 33) :
    ¬ Collide agreement law o := by
  intro ⟨_, _, hc⟩
  refine hc ⟨60 * o.fullServiceYears⟩ ⟨?_, ?_⟩
  · show (⟨60 * o.fullServiceYears⟩ : Qty .basisPoint) = ⟨min (60 * o.startedInsuranceYears) 2400⟩
    rw [Qty.ext_iff']; show 60 * o.fullServiceYears = min (60 * o.startedInsuranceYears) 2400; omega
  · show (⟨60 * o.fullServiceYears⟩ : Qty .basisPoint) = ⟨min (60 * o.fullServiceYears) 2000⟩
    rw [Qty.ext_iff']; show 60 * o.fullServiceYears = min (60 * o.fullServiceYears) 2000; omega

end BihLaw.Findings.Bih1543
