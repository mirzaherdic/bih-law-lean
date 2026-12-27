import BihLaw.Patterns.Numeric

/-!
# BIH-3876, cross-check (MH-2598)

Second formalization, written without reading `BihLaw.Findings.Bih3876` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim, the Banking Agency's decision
(`corpus/rs/odluka-o-uslovima-i-postupku-izdavanja-dozvola-odobrenja-i-saglasnosti-bankama-koje-obavljaju-djelatnost-u-republici-srpskoj/`),
`corpus/rs/zakon-o-prekrsajima-republike-srpske/` and čl. 41 to 45 of `corpus/rs/zakon-o-bankama-republike-srpske/`.

* Decision čl. 17 st. 1: natural and legal persons apply "за стицање или повећање значајног власничког интереса у банци преко 20%, 30%
  и 50%". St. 2: "Уз захтјев из става 1. овог члана, доставља се сљедећа документација: … 2) Физичка лица: … 2. доказ из евиденција
  надлежних органа да ли је кандидату изречена казна, мјера или прекршајна санкција за дјела из т. 15. и 16. Упитника у периоду од
  пет година …". Čl. 1 st. 10: the Agency may ask for what is missing and rejects the application without it.
* Zakon o prekršajima čl. 228 st. 5: "Niko nema pravo da traži od građana da podnesu dokaze o svojoj kažnjivosti ili nekažnjivosti." It
  stands in the article on the misdemeanour records and has no exception. St. 6 gives a person their own data on request; it does
  not let anyone ask for them.
* Zakon o bankama čl. 41 st. 6: the Agency "propisuje dokumentaciju i podatke koji se prilažu uz zahtjev". It names no proof of
  penalties, and čl. 44 st. 1 tač. 2 makes criminal offences and economic offences, not misdemeanours, a ground of unfitness. So it
  is not read as an exception; `no_conflict_if_banking_law_excepts` is the other reading.

**Not read**: the Упитник (Прилог 1) is not in the corpus. That its items 15 and 16 cover misdemeanours is taken from
the decision's own words "прекршајна санкција за дјела из т. 15. и 16. Упитника".
-/

namespace BihLaw.Findings.Bih3876CrossCheck

open BihLaw

/-- An application to the Agency for consent to a holding in a bank. -/
structure Application where
  naturalPerson : Bool
  /-- one of the "građani" -/
  citizen : Bool
  /-- the share of the capital or votes to be reached, in percent -/
  share : Nat

/-- What the Agency asks the applicant to hand in. -/
structure Demand where
  /-- proof whether a misdemeanour sanction was imposed on the applicant -/
  misdemeanourProof : Bool
  /-- a certified copy of an identity document -/
  identityDocument : Bool

def bankingDecision : Norm Application Demand :=
  { source := { jurisdiction := .rs, rank := .bylaw,
                act := "Одлука о условима и поступку издавања дозвола, одобрења и сагласности банкама које обављају дјелатност у Републици Српској",
                gazette := "Službeni glasnik Republike Srpske 96/25, 18/26", article := "čl. 17 st. 2 tač. 2" },
    enacted := 20251115,
    scope := fun a => a.naturalPerson = true ∧ 20 < a.share,
    deontic := .permission fun _ _ => True }

/-- čl. 228 st. 5: nobody, so not the Agency either, may ask a citizen for proof of having been penalised or not. -/
def noProofFromCitizens : Norm Application Demand :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
                gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article := "čl. 228 st. 5" },
    enacted := 20140726,
    scope := fun a => a.naturalPerson = true ∧ a.citizen = true,
    deontic := .duty fun _ d => d.misdemeanourProof = false }

/-- A citizen who wants to acquire a quarter of a bank's shares. -/
def witness : Application := ⟨true, true, 25⟩

theorem collide : Collide bankingDecision noProofFromCitizens witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, true⟩, trivial,
    fun h => by cases h⟩

/-- A citizen applies for consent to acquire 25 % of an RS bank. The decision has the Agency ask for proof whether a misdemeanour sanction
was imposed on them; the law lets nobody ask a citizen for that. The decision is a bylaw, and neither text gives way to the
other: the conflict is genuine. -/
theorem conflict : GenuineConflict bankingDecision noProofFromCitizens :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails noProofFromCitizens bankingDecision witness :=
  (superior_beats_posterior (a := noProofFromCitizens) (b := bankingDecision) rfl (by decide) (fun h => h) (fun h => h)
    collide.2.1 collide.1).2

/-! ## Controls -/

/-- The ban if čl. 41 st. 6 of the banking law were an exception of it for these applications. -/
def banUnlessBankingLaw : Norm Application Demand :=
  { noProofFromCitizens with
    exceptions := [{ source := { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
                                 gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25",
                                 article := "čl. 41 st. 6" },
                     holds := fun a => 20 < a.share }] }

theorem no_conflict_if_banking_law_excepts : ¬ GenuineConflict bankingDecision banUnlessBankingLaw := by
  intro ⟨s, hg⟩
  exact hg.1.2.1.2 _ (List.mem_singleton.2 rfl) hg.1.1.1.2

/-- A legal person's application (čl. 17 st. 2 tač. 1) is outside both norms. -/
theorem legal_person_outside (a : Application) (h : a.naturalPerson = false) : ¬ Collide bankingDecision noProofFromCitizens a := by
  intro hc
  have h' : a.naturalPerson = true := hc.1.1.1
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih3876CrossCheck
