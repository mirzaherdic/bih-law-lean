import BihLaw.Defeasible

/-!
# BIH-2380, second formalization (MH-2186)

Written from the claim and the articles alone. Two rulebooks of the Federal Minister of Labour keep from the licensed work of an
authorised organisation every person who meets the conditions for the end of employment or for a right from pension
insurance, so also whoever meets those for an old-age pension. The labour law forbids discrimination by age in the conditions for
employment and the choice of candidates for a job.

* The labour law itself ends employment at 65 with 15 years of insurance only 'ako se poslodavac i radnik drugačije ne dogovore'
  (čl. 94 tač. c): it lets such a person go on working or start a job. The rulebooks leave no room for such an agreement.
* The conflict is claimed only for the limb with an age (65 years). The other limb of čl. 40, forty years of insurance 'bez
  obzira na godine života', does not turn on age.
* Čl. 11 st. 1 is an exception whose terms a court decides, so the theorem takes as a hypothesis that it is not met.
-/

namespace BihLaw.Findings.Bih2380CrossCheck

/-- The two rulebooks of the Federal Minister of Labour, whose articles on this point read alike. -/
inductive Rulebook where
  /-- 23/21: the four kinds of professional work of čl. 4 (periodic examinations of harmful agents, of equipment and
  installations, training of workers, risk assessment). -/
  | authorisedOrganisations
  /-- 24/21: the expert finding on which shorter working hours rest (čl. 4). -/
  | shorterHours
  deriving Repr, DecidableEq

def rulebookSource : Rulebook → Source
  | .authorisedOrganisations =>
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu"
      gazette := "Službene novine Federacije BiH 23/21", article := "čl. 12 st. 2" }
  | .shorterHours =>
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o postupku skraćivanja radnog vremena na poslovima sa povećanim rizikom"
      gazette := "Službene novine Federacije BiH 24/21", article := "čl. 9" }

/-- In force on the day after publication (čl. 26 and čl. 25): 24 and 26 March 2021. -/
def rulebookEnacted : Rulebook → Nat
  | .authorisedOrganisations => 20210325
  | .shorterHours => 20210327

/-- Whether a person who works or seeks work is taken for the licensed work of an authorised organisation. -/
structure Situation where
  rulebook : Rulebook
  /-- The person is employed under a contract of employment or seeks employment ('radnika kao i lica koje traži zaposlenje'). -/
  workerOrJobSeeker : Bool
  /-- The matter is the conditions for employment or the choice for a given job (čl. 10 st. 1 tač. a). -/
  selectionForJob : Bool
  age : Nat
  /-- Full years of insurance ('staž osiguranja'). -/
  insuranceYears : Nat
  /-- Full years of pension service ('penzijski staž'). -/
  pensionServiceYears : Nat
  /-- Years by which the age limit falls for service counted with increased duration (pension law čl. 41). -/
  ageReduction : Nat
  directorElsewhere : Bool
  insuredInRepublikaSrpska : Bool
  /-- The person has another right from pension and disability insurance. -/
  otherPensionInsuranceRight : Bool
  /-- A younger person in the same position (the same profession, experience, examination and years of service) is or would be
  taken: 'u odnosu na druga lica u istoj ili sličnoj situaciji' (čl. 8 st. 3). -/
  youngerPersonTaken : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- The person is taken for the work. -/
  taken : Bool
  deriving Repr, DecidableEq

def labourLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
    article := article }

/-- Čl. 11 st. 1: "… karakteristike povezane sa nekim od osnova iz člana 8. ovog zakona predstavljaju stvarni i odlučujući uvjet
obavljanja posla …" -/
def realAndDecisive : OpenTerm Situation :=
  { term := "stvarni i odlučujući uvjet obavljanja posla", source := labourLaw "čl. 11 st. 1"
    decidedBy := "the court in a dispute on discrimination (čl. 12)"
    why := "Whether youth is a real and decisive condition of examinations, training and risk assessment depends on the job and is weighed case by case." }

/-- Čl. 11 st. 1: "… te da je svrha koja se time želi postići opravdana." -/
def justifiedPurpose : OpenTerm Situation :=
  { term := "svrha koja se time želi postići opravdana", source := labourLaw "čl. 11 st. 1"
    decidedBy := "the court in a dispute on discrimination (čl. 12)"
    why := "The rulebooks state no purpose of the bar, and whether one is justified is a judgment." }

/-- Čl. 11 st. 1: a difference is no discrimination where the ground is a real and decisive condition of the job **and** the
purpose is justified ('te da'). -/
def occupationalRequirement : Exception Situation :=
  { source := labourLaw "čl. 11 st. 1"
    holds := fun s => realAndDecisive.Holds s ∧ justifiedPurpose.Holds s }

/-- Čl. 1: the law applies 'ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno': it gives way to
another law, not to a rulebook. (A treaty on this point is not in play.) -/
def yieldsToOtherLaws (src : Source) : Prop := src.rank = .law ∧ src.act ≠ "Zakon o radu"

/-- Pension law čl. 40: "Pravo na starosnu penziju ima osiguranik kada navrši 65 godina života i najmanje 15 godina staža
osiguranja, odnosno najmanje 20 godina penzijskog staža …"; čl. 41 lowers the age for service with increased duration. -/
def oldAgeByAge (s : Situation) : Prop :=
  65 ≤ s.age + s.ageReduction ∧ (15 ≤ s.insuranceYears ∨ 20 ≤ s.pensionServiceYears)

/-- Čl. 40: "… ili kada navrši 40 godina staža osiguranja bez obzira na godine života." -/
def oldAgeByService (s : Situation) : Prop := 40 ≤ s.insuranceYears

/-- 'ispunilo uvjete za prestanak radnog odnosa' by age and service: labour law čl. 94 tač. c (65 years and 15 years of
insurance) and d (40 years of insurance). -/
def endOfEmployment (s : Situation) : Prop :=
  (65 ≤ s.age ∧ 15 ≤ s.insuranceYears) ∨ 40 ≤ s.insuranceYears

/-- 23/21 čl. 12 st. 2, 24/21 čl. 9: "Poslove iz člana 4. ovog pravilnika ne može obavljati lice koje je u skladu sa propisima iz
oblasti radnih odnosa i penzijskog i invalidskog osiguranja ispunilo uvjete za prestanak radnog odnosa, odnosno uvjete za
sticanje prava iz penzijsko-invalidskog osiguranja, radnik koji obavlja poslove direktora u drugom pravnom licu ili radnik koji
je po osnovu radnog odnosa prijavljen na obavezna osiguranja u entitetu Republika Srpska." Meeting the conditions is enough; the
person need not draw the pension. -/
def pensionBar (r : Rulebook) : Norm Situation Conduct :=
  { source := rulebookSource r
    enacted := rulebookEnacted r
    scope := fun s => s.rulebook = r ∧ (endOfEmployment s ∨ oldAgeByAge s ∨ oldAgeByService s ∨
      s.otherPensionInsuranceRight = true ∨ s.directorElsewhere = true ∨ s.insuredInRepublikaSrpska = true)
    deontic := .duty fun _ c => c.taken = false }

/-- Čl. 8 st. 1: "Zabranjena je diskriminacija radnika kao i lica koje traži zaposlenje, s obzirom na … starost …"; st. 3: "…
svako postupanje uzrokovano nekim od osnova … kojim se radnik, kao i lice koje traži zaposlenje stavlja … u nepovoljniji položaj
u odnosu na druga lica u istoj ili sličnoj situaciji."; čl. 10 st. 1 tač. a: "Diskriminacija … zabranjena je u odnosu na: uvjete
za zapošljavanje i izbor kandidata za obavljanje određenog posla". Where a younger person in the same position is
taken, refusing the older one is caused by age. -/
def noDiscrimination : Norm Situation Conduct :=
  { source := labourLaw "čl. 8 st. 1, 3; čl. 10 st. 1 tač. a"
    scope := fun s => s.workerOrJobSeeker = true ∧ s.selectionForJob = true ∧ s.youngerPersonTaken = true
    exceptions := [occupationalRequirement]
    yields := yieldsToOtherLaws
    deontic := .duty fun _ c => c.taken = true }

/-- An engineer of 66 with 20 years of insurance and every professional qualification seeks the job. -/
def witness (r : Rulebook) : Situation :=
  { rulebook := r, workerOrJobSeeker := true, selectionForJob := true, age := 66, insuranceYears := 20
    pensionServiceYears := 20, ageReduction := 0, directorElsewhere := false, insuredInRepublikaSrpska := false
    otherPensionInsuranceRight := false, youngerPersonTaken := true }

theorem clash (r : Rulebook) (s : Situation) : Deontic.Clash (pensionBar r).deontic noDiscrimination.deontic s :=
  fun _ h => Bool.noConfusion (Eq.trans (Eq.symm h.1) h.2)

theorem pensionBar_applies (r : Rulebook) : (pensionBar r).applies (witness r) :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inl ⟨by show 65 ≤ 66 + 0; decide, Or.inl (by show 15 ≤ 20; decide)⟩)⟩

theorem noDiscrimination_applies (r : Rulebook) (h : ¬ occupationalRequirement.holds (witness r)) :
    noDiscrimination.applies (witness r) := by
  refine ⟨⟨rfl, rfl, rfl⟩, fun e he => ?_⟩
  rw [List.mem_singleton.mp he]
  exact h

theorem unsettled (r : Rulebook) :
    ¬ Settled (pensionBar r) noDiscrimination ∧ ¬ Settled noDiscrimination (pensionBar r) := by
  have hr : (pensionBar r).source.rank = .bylaw := by cases r <;> rfl
  refine unsettled_of_rank_ne ?_ (fun h => h) ?_
  · rw [hr]; exact (by decide : Rank.bylaw ≠ Rank.law)
  · intro h
    have h' : (pensionBar r).source.rank = .law := h.1
    rw [hr] at h'; cases h'

/-- Each rulebook conflicts with the labour law. -/
theorem conflict_each (r : Rulebook) (h : ¬ occupationalRequirement.holds (witness r)) :
    GenuineConflict (pensionBar r) noDiscrimination :=
  ⟨witness r, ⟨pensionBar_applies r, noDiscrimination_applies r h, clash r _⟩, unsettled r⟩

/-- **BIH-2380.** The engineer of 66: the rulebook keeps them from the work because they meet the conditions for an old-age
pension; the labour law forbids refusing them for their age, unless a court finds that the exception of čl. 11 st. 1 is
met. A rulebook against a law: its narrower case and later date settle nothing, and čl. 1 of the labour law gives way only to
another law. -/
theorem conflict (h : ¬ occupationalRequirement.holds (witness .authorisedOrganisations)) :
    GenuineConflict (pensionBar .authorisedOrganisations) noDiscrimination := conflict_each _ h

/-- The bar on the witness is caused by age: with the same service, at 64, the rulebook does not bar them. -/
theorem bar_turns_on_age (r : Rulebook) : ¬ (pensionBar r).scope { witness r with age := 64 } := by
  rintro ⟨_, h | h | h | h | h | h⟩
  · rcases h with ⟨h, _⟩ | h
    · exact absurd h (show ¬ 65 ≤ 64 by decide)
    · exact absurd h (show ¬ 40 ≤ 20 by decide)
  · exact absurd h.1 (show ¬ 65 ≤ 64 + 0 by decide)
  · exact absurd h (show ¬ 40 ≤ 20 by decide)
  all_goals cases h

/-- Control: nothing collides if the age is a real and decisive condition of this work and the purpose is justified. -/
theorem no_collision_if_occupational_requirement (r : Rulebook) (h : Determined [realAndDecisive, justifiedPurpose] (witness r)) :
    ¬ Collide (pensionBar r) noDiscrimination (witness r) :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl,
    h _ (List.mem_cons_self ..), h _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))⟩

end BihLaw.Findings.Bih2380CrossCheck
