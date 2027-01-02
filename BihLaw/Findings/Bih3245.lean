import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-3245: severance of a Srednjobosanski kanton police officer dismissed as surplus, up to 15 years of pension service: six net salaries (KU čl. 54 st. 1 a) vs five salaries (ZPN čl. 19 st. 1)

Formalized in MH-2239.

Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 7/25; "KU"):
* čl. 54 st. 1 tač. a: 'Policijski službenik kome se prekida radni odnos koji ima do 15 godina penzijskog staža ima pravo na naknadu koja odgovara iznosu šest mjesečnih neto plaća policijskog
  službenika u vrijeme kada je proglašen viškom.'
* čl. 74: 'na period od 1 (jedne) godine', then 'još 90 dana'; čl. 80: 'primjenjivat će se od 01. 05. 2025.godine'.

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26; "ZPN"):
* čl. 19 st. 1 (as in 11/11, never amended): 'U slučaju otpuštanja zbog viška policijskih službenika, u skladu sa zakonom, otpušteni policijski službenik koji ima do 15 godina penzijskoga staža ima
  pravo na otpremninu koja odgovara iznosu plaće koju je primio u vrijeme kada je proglašen viškom, obračunate za period od pet mjeseci.'
* čl. 35 tač. a: the provisions of the police officials law on pay and other income 'ako su drugačije uređena ovim zakonom' cease.

The older rule of the police officials law (12/06 čl. 92: six salaries, nine from 10 years of service, twelve from 15) regulates the same severance differently, so it ended with ZPN čl. 35 tač. a and is no
ground for the sixth salary. The decree 13/26 čl. 10 follows ZPN čl. 19.

**Priority.** An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1), so KU stands below ZPN. Čl. 97 of the police officials
law lets agreements in where *that* law does not provide otherwise and does not speak of ZPN. KU čl. 5 st. 3 ('Ako je neko pravo iz radnog odnosa različito uređeno Zakonom o radu F BiH ili drugim
zakonima koji definišu radno-pravne odnose, ovim Ugovorom, … primjenjuje se za policijskog službenika povoljnije pravo') is encoded as `overrides`; it stands in the lower act and has no
effect across ranks (`docs/method/conflicts--pay-and-collective-agreements.md`, MH-1070).

**Five salaries are no minimum.** ZPN čl. 33 fines the minister 'ako odredi naknade protivno članovima od 14. do 28. ovoga zakona', and where the law means a minimum it says so (čl. 6 st. 3 'ne može biti manja od',
čl. 17 st. 5 'ne može biti niža od'). Čl. 19 names one sum and does not send to the agreement, as čl. 16, 17, 20 and 22 do. A control has the other reading.

**'Plaća koju je primio' is the net salary**: what the officer received. Čl. 5 has a gross and a net amount, and čl. 26 writes 'netoplaća' for the severance on retirement, so an inference. Were it the gross one,
the two sums would still differ unless five gross salaries were just six net ones (`collide_if_gross`), but where the law's is the higher, the hierarchy and KU's clause both lead to it and no finding is left.

Modelling choices.
* Situation: an officer declared surplus and dismissed; the monthly salary of that time, net and gross, in fening. Conduct: the severance paid, in fening. One severance is due ('naknada' and 'otpremnina' for the
  same loss of the post).
-/

namespace BihLaw.Findings.Bih3245

open BihLaw

set_option maxRecDepth 8000

/-- The dismissal of a police officer as surplus. -/
structure Dismissal where
  day : Date
  /-- 'penzijski staž', full years -/
  pensionYears : Nat
  /-- the monthly salary when declared surplus, net, in fening -/
  net : Nat
  /-- the same, gross -/
  gross : Nat
  deriving Repr

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 7/25", article }

def zpnSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26", article }

/-- KU čl. 80: applied from 1 May 2025. -/
def kuFrom : Date := { year := 2025, month := 5, day := 1 }

/-- KU čl. 74: one year and 90 more days, so to 29 July 2026 (`kuTo_eq`). -/
def kuTo : Date := { year := 2026, month := 7, day := 29 }

theorem kuTo_eq : ({ year := 2026, month := 4, day := 30 } : Date).addDays 90 = kuTo := by decide

/-- KU čl. 54 st. 1 tač. a (quoted above). Conditions: dismissed as surplus (the situation type) while KU applies; up to 15 years of pension service. Compliant: six net salaries. -/
def agreement : Norm Dismissal Nat :=
  { source := kuSource "čl. 54 st. 1 tač. a"
    scope := fun d => kuFrom ≤ d.day ∧ d.day ≤ kuTo ∧ d.pensionYears ≤ 15
    overrides := fun src => src.rank = .law
    deontic := .duty fun d paid => paid = 6 * d.net }

/-- ZPN čl. 19 st. 1 (quoted above). Condition: dismissed as surplus; up to 15 years of pension service. Compliant: the salary received, for five months. -/
def law : Norm Dismissal Nat :=
  { source := zpnSource "čl. 19 st. 1"
    scope := fun d => d.pensionYears ≤ 15
    deontic := .duty fun d paid => paid = 5 * d.net }

/-- Dismissed on 15 March 2026 with eight years of pension service; the salary was 1.500 KM net, 2.300 KM gross (figures chosen for the example). -/
def witness : Dismissal := { day := { year := 2026, month := 3, day := 15 }, pensionYears := 8, net := 150000, gross := 230000 }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Every officer with a salary whom KU čl. 54 st. 1 tač. a reaches. -/
theorem collide_all (d : Dismissal) (hs : agreement.scope d) (hn : 0 < d.net) : Collide agreement law d := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs.2.2, ?_⟩
  intro paid ⟨h₁, h₂⟩
  have h₁ : paid = 6 * d.net := h₁
  have h₂ : paid = 5 * d.net := h₂
  omega

theorem witness_in_scope : agreement.scope witness := ⟨by decide, by decide, by decide⟩

/-- An officer with eight years of pension service is declared surplus and dismissed in March 2026: KU gives six net salaries, the law five. No sum is both; KU stands below the law, and no reconciling
rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_all witness witness_in_scope (by decide), unsettled⟩

/-- The rule to apply is the law's: it is the higher one. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (collide_all witness witness_in_scope (by decide)).2.1 (collide_all witness witness_in_scope (by decide)).1).2

/-- ZPN čl. 19 st. 1 read as a minimum. -/
def lawMinimum : Norm Dismissal Nat := { law with deontic := .duty fun d paid => 5 * d.net ≤ paid }

/-- Control: on that reading, not taken, six salaries honour both. -/
theorem compatible_if_minimum (d : Dismissal) : ¬ Collide agreement lawMinimum d :=
  fun hc => hc.2.2 (6 * d.net) ⟨rfl, show 5 * d.net ≤ 6 * d.net by omega⟩

/-- ZPN čl. 19 st. 1 with 'plaća' read as the gross salary. -/
def lawGross : Norm Dismissal Nat := { law with deontic := .duty fun d paid => paid = 5 * d.gross }

/-- Control: on that reading the sums still differ unless five gross salaries are exactly six net ones; in the witness the law's sum is then the higher one. -/
theorem collide_if_gross (d : Dismissal) (hs : agreement.scope d) (h : 5 * d.gross ≠ 6 * d.net) : Collide agreement lawGross d := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs.2.2, ?_⟩
  intro paid ⟨h₁, h₂⟩
  have h₁ : paid = 6 * d.net := h₁
  have h₂ : paid = 5 * d.gross := h₂
  omega

theorem gross_gives_more : 6 * witness.net < 5 * witness.gross := by decide

end BihLaw.Findings.Bih3245
