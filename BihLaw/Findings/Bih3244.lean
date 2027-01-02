import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-3244: who concludes the contract on the accident insurance of Srednjobosanski kanton police officers: the Government (KU čl. 49 st. 3) vs the minister (ZPN čl. 22 st. 3)

Formalized in MH-2239.

Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 7/25; "KU"):
* čl. 49 st. 3: 'Ugovor o osiguranju sa osiguravajućom kućom zaključuje Vlada Srednjobosanskog kantona'. St. 4: the rights are realised with the company of that contract.
* čl. 74: 'na period od 1 (jedne) godine', then 'još 90 dana'; čl. 80: 'primjenjivat će se od 01. 05. 2025.godine'.

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26; "ZPN"):
* čl. 22 st. 3 (as in 11/11, never amended): 'Ugovor o osiguranju s osiguravajućom kućom sklapa ministar za sve policijske službenike, u skladu sa Kolektivnim ugovorom.'

**'U skladu sa Kolektivnim ugovorom'** is read as the content of the insurance (the risks and the sum of st. 1 and 2), not as leave for KU to name another signatory: the same sentence says 'sklapa ministar', and
these words would say nothing if an agreement could replace them (`docs/method/conflicts.md`, "A law that refers a matter to another law": not where the reference would empty the rule). An inference;
read as a clause by which the law gives way, it settles the pair for KU (`settled_if_law_yields`).

**The Government through the minister.** If 'zaključuje Vlada' is met when the Government decides and the minister signs, one contract honours both (`compatible_if_through_minister`). Not read so: KU and
ZPN each name one act (to conclude the contract) and one body, and KU itself was signed by the minister with the Government's prior consent, a form its čl. 49 does not name.

**Priority.** An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1), so KU stands below ZPN. Čl. 97 of the police officials
law lets agreements in where *that* law does not provide otherwise and does not speak of ZPN. KU čl. 5 st. 3 (the more favourable right) does not speak to the pair: the right is the same, only the body differs (as
in BIH-2416).

Modelling choices.
* Situation: the day an insurance contract for the officers is concluded. Conduct: the body that concludes it; one contract covers all officers ('za sve policijske službenike').
-/

namespace BihLaw.Findings.Bih3244

open BihLaw

set_option maxRecDepth 8000

/-- The conclusion of the insurance contract for the canton's police officers. -/
structure Contracting where
  day : Date
  deriving Repr

inductive Body where
  | government
  | minister
  deriving DecidableEq, Repr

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

/-- KU čl. 49 st. 3 (quoted above). Condition: the contract is concluded while KU applies by its own terms (čl. 74, 80). Compliant: the Government concludes it. -/
def agreement : Norm Contracting Body :=
  { source := kuSource "čl. 49 st. 3"
    scope := fun c => kuFrom ≤ c.day ∧ c.day ≤ kuTo
    deontic := .duty fun _ b => b = .government }

/-- ZPN čl. 22 st. 3 (quoted above). Condition: an insurance contract for police officers (the situation type). Compliant: the minister concludes it. -/
def law : Norm Contracting Body :=
  { source := zpnSource "čl. 22 st. 3"
    scope := fun _ => True
    deontic := .duty fun _ b => b = .minister }

/-- The insurance for 2026 is contracted on 15 December 2025. -/
def witness : Contracting := { day := { year := 2025, month := 12, day := 15 } }

theorem agreement_applies : agreement.applies witness := Norm.applies_of_no_exceptions rfl (by constructor <;> decide)

theorem law_applies (c : Contracting) : law.applies c := Norm.applies_of_no_exceptions rfl trivial

/-- In December 2025 the insurance of the officers for the next year is contracted: KU has the Government conclude the contract, the law the minister. One body concludes one contract, so not both rules are
kept. KU stands below the law, and no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, ⟨agreement_applies, law_applies _, fun _ ⟨h₁, h₂⟩ => Body.noConfusion (h₁.symm.trans h₂)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The rule to apply is the law's: it is the higher one. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (law_applies _) agreement_applies).2

/-- ZPN čl. 22 st. 3 with 'u skladu sa Kolektivnim ugovorom' read as giving way to KU also on who concludes the contract. -/
def lawYielding : Norm Contracting Body :=
  { law with yields := fun src => src = agreement.source }

/-- Control: on that reading, not taken, KU's rule is the one the law wants and the pair is settled. -/
theorem settled_if_law_yields : Settled agreement lawYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact absurd hp.2.1 (fun h => Rank.noConfusion h)
  | posterior => exact absurd hp.2.1 (fun h => Rank.noConfusion h)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

/-- The two steps apart: who decides on the contract and who signs it. -/
structure Steps where
  decides : Body
  signs : Body
  deriving DecidableEq, Repr

def agreementDecides : Norm Contracting Steps :=
  { source := agreement.source, scope := agreement.scope, deontic := .duty fun _ s => s.decides = .government }

def lawSigns : Norm Contracting Steps :=
  { source := law.source, scope := law.scope, deontic := .duty fun _ s => s.signs = .minister }

/-- Control: if KU asks only for the Government's decision and the law only for the minister's signature, nothing collides. -/
theorem compatible_if_through_minister (c : Contracting) : ¬ Collide agreementDecides lawSigns c :=
  fun hc => hc.2.2 ⟨.government, .minister⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3244
