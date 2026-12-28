import BihLaw.Defeasible

/-!
# BIH-2381, second formalization (MH-2186)

Written from the claim and the articles alone. Two rulebooks of the Federal Minister of Labour keep from the licensed work of an
authorised organisation every person who meets the 'uvjete za sticanje prava iz penzijsko-invalidskog osiguranja'. The pension
law lists those rights (čl. 4 st. 1), among them two that go with full work: the rights of an insured person with changed working
capacity (tač. c) and the compensation for physical incapacity (tač. d). The labour law forbids discrimination by disability in
the conditions for employment and the choice of candidates for a job.

* **The reading.** The rulebooks send for these conditions to the rules on pension and disability insurance ('u skladu sa
  propisima iz oblasti …'), and čl. 4 st. 1 there says which the 'prava iz penzijskog i invalidskog osiguranja' are. Nothing
  limits the words to the rights that end work. The narrower reading (only a pension of one's own, because the words stand
  beside the conditions for the end of employment, joined by 'odnosno') is `no_collision_if_only_pensions`.
* Whoever has changed working capacity has 'invalidnost' in the words of the pension law (čl. 48 st. 1, 2) and can work full time
  in another job; the labour law orders the employer to offer one (čl. 73). The rulebooks bar the person from all licensed work.
* Čl. 11 st. 1 is an exception whose terms a court decides, so the theorem takes as a hypothesis that it is not met.
-/

namespace BihLaw.Findings.Bih2381CrossCheck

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

/-- 'Invalidnost' of an insured person (pension law čl. 48). -/
inductive Disability where
  | none
  /-- 'promijenjena radna sposobnost' (st. 2): cannot do the old job, can do another full time. -/
  | changedCapacity
  /-- 'gubitak radne sposobnosti', category I (st. 3). -/
  | lossOfCapacity
  deriving Repr, DecidableEq

/-- Whether a person who works or seeks work is taken for the licensed work of an authorised organisation. -/
structure Situation where
  rulebook : Rulebook
  /-- 'radnika kao i lica koje traži zaposlenje' -/
  workerOrJobSeeker : Bool
  /-- The matter is the conditions for employment or the choice for a given job (čl. 10 st. 1 tač. a). -/
  selectionForJob : Bool
  disability : Disability
  /-- 'fizička onesposobljenost', per cent. -/
  physicalIncapacity : Nat
  /-- It comes from an injury at work or an illness caused by work. -/
  causedByWork : Bool
  /-- The person meets the service conditions of a disability pension (čl. 58), or needs none. -/
  disabilityPensionService : Bool
  /-- The person meets the conditions for an old-age pension or for the end of employment by age or service. -/
  oldAge : Bool
  /-- The person meets the conditions for a family pension (čl. 68). -/
  familyPension : Bool
  directorElsewhere : Bool
  insuredInRepublikaSrpska : Bool
  /-- The person is able to do this job, and a person without the disability in the same position (the same profession, experience
  and examination) is or would be taken: 'u odnosu na druga lica u istoj ili sličnoj situaciji' (čl. 8 st. 3). -/
  takenIfNotDisabled : Bool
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
    why := "Whether the absence of a disability is a real and decisive condition of examinations, training and risk assessment depends on the job and the disability and is weighed case by case." }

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

/-- Pension law čl. 4 st. 1 tač. b, čl. 58: category I and the service conditions. -/
def disabilityPension (s : Situation) : Prop := s.disability = .lossOfCapacity ∧ s.disabilityPensionService = true

/-- Pension law čl. 67 st. 2: "Pravo na novčanu naknadu zbog fizičke onesposobljenosti stiče osiguranik čija je fizička
onesposobljenost u iznosu od najmanje 30% nastala kao rezultat povrede na radu ili bolesti uzrokovane radom." -/
def incapacityCompensation (s : Situation) : Prop := 30 ≤ s.physicalIncapacity ∧ s.causedByWork = true

/-- Pension law čl. 4 st. 1: "Prava iz penzijskog i invalidskog osiguranja su: a) pravo na starosnu penziju, b) pravo na
invalidsku penziju, c) prava osiguranika sa promijenjenom radnom sposobnošću, d) pravo po osnovu fizičke onesposobljenosti, e)
pravo na porodičnu penziju." The rights of tač. c follow from the changed capacity alone (čl. 52 st. 1). -/
def anyRight (s : Situation) : Prop :=
  s.oldAge = true ∨ disabilityPension s ∨ s.disability = .changedCapacity ∨ incapacityCompensation s ∨ s.familyPension = true

/-- The narrower reading: only the person's own pension. -/
def ownPension (s : Situation) : Prop := s.oldAge = true ∨ disabilityPension s

/-- The bar of the rulebooks, with the rights it is read to cover. -/
def barFor (rights : Situation → Prop) (r : Rulebook) : Norm Situation Conduct :=
  { source := rulebookSource r
    enacted := rulebookEnacted r
    scope := fun s => s.rulebook = r ∧
      (rights s ∨ s.directorElsewhere = true ∨ s.insuredInRepublikaSrpska = true)
    deontic := .duty fun _ c => c.taken = false }

/-- 23/21 čl. 12 st. 2, 24/21 čl. 9: "Poslove iz člana 4. ovog pravilnika ne može obavljati lice koje je u skladu sa propisima iz
oblasti radnih odnosa i penzijskog i invalidskog osiguranja ispunilo uvjete za prestanak radnog odnosa, odnosno uvjete za
sticanje prava iz penzijsko-invalidskog osiguranja, radnik koji obavlja poslove direktora u drugom pravnom licu ili radnik koji
je po osnovu radnog odnosa prijavljen na obavezna osiguranja u entitetu Republika Srpska." -/
def rightsBar (r : Rulebook) : Norm Situation Conduct := barFor anyRight r

/-- Čl. 8 st. 1: "Zabranjena je diskriminacija radnika kao i lica koje traži zaposlenje, s obzirom na … invalidnost … zdravstveni
status …"; st. 3: "… svako postupanje uzrokovano nekim od osnova … kojim se radnik, kao i lice koje traži zaposlenje stavlja … u
nepovoljniji položaj u odnosu na druga lica u istoj ili sličnoj situaciji."; čl. 10 st. 1 tač. a: "Diskriminacija … zabranjena je
u odnosu na: uvjete za zapošljavanje i izbor kandidata za obavljanje određenog posla". A physical incapacity may exist without
'invalidnost' (pension law čl. 67 st. 1); it is then 'zdravstveni status'. -/
def noDiscrimination : Norm Situation Conduct :=
  { source := labourLaw "čl. 8 st. 1, 3; čl. 10 st. 1 tač. a"
    scope := fun s => s.workerOrJobSeeker = true ∧ s.selectionForJob = true ∧
      (s.disability ≠ .none ∨ 0 < s.physicalIncapacity) ∧ s.takenIfNotDisabled = true
    exceptions := [occupationalRequirement]
    yields := yieldsToOtherLaws
    deontic := .duty fun _ c => c.taken = true }

/-- An engineer who can no longer work as a fitter in the field (changed working capacity) but is able to do the examinations
and risk assessments of an authorised organisation full time seeks that job. -/
def witness (r : Rulebook) : Situation :=
  { rulebook := r, workerOrJobSeeker := true, selectionForJob := true, disability := .changedCapacity
    physicalIncapacity := 0, causedByWork := false, disabilityPensionService := false, oldAge := false
    familyPension := false, directorElsewhere := false, insuredInRepublikaSrpska := false, takenIfNotDisabled := true }

theorem clash (r : Rulebook) (s : Situation) : Deontic.Clash (rightsBar r).deontic noDiscrimination.deontic s :=
  fun _ h => Bool.noConfusion (Eq.trans (Eq.symm h.1) h.2)

theorem rightsBar_applies (r : Rulebook) : (rightsBar r).applies (witness r) :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (Or.inr (Or.inr (Or.inl rfl)))⟩

theorem noDiscrimination_applies (r : Rulebook) (h : ¬ occupationalRequirement.holds (witness r)) :
    noDiscrimination.applies (witness r) := by
  refine ⟨⟨rfl, rfl, Or.inl (fun h => Disability.noConfusion h), rfl⟩, fun e he => ?_⟩
  rw [List.mem_singleton.mp he]
  exact h

theorem unsettled (r : Rulebook) :
    ¬ Settled (rightsBar r) noDiscrimination ∧ ¬ Settled noDiscrimination (rightsBar r) := by
  have hr : (rightsBar r).source.rank = .bylaw := by cases r <;> rfl
  refine unsettled_of_rank_ne ?_ (fun h => h) ?_
  · rw [hr]; exact (by decide : Rank.bylaw ≠ Rank.law)
  · intro h
    have h' : (rightsBar r).source.rank = .law := h.1
    rw [hr] at h'; cases h'

/-- Each rulebook conflicts with the labour law. -/
theorem conflict_each (r : Rulebook) (h : ¬ occupationalRequirement.holds (witness r)) :
    GenuineConflict (rightsBar r) noDiscrimination :=
  ⟨witness r, ⟨rightsBar_applies r, noDiscrimination_applies r h, clash r _⟩, unsettled r⟩

/-- **BIH-2381.** The engineer with changed working capacity: the rulebook keeps them from the work because they have a right
from disability insurance; the labour law forbids refusing them for the disability, unless a court finds that the exception of
čl. 11 st. 1 is met. A rulebook against a law: its narrower case and later date settle nothing, and čl. 1 of the
labour law gives way only to another law. -/
theorem conflict (h : ¬ occupationalRequirement.holds (witness .authorisedOrganisations)) :
    GenuineConflict (rightsBar .authorisedOrganisations) noDiscrimination := conflict_each _ h

/-- An engineer with a physical incapacity of 40% from an injury at work, and no 'invalidnost'. -/
def injured (r : Rulebook) : Situation :=
  { witness r with disability := .none, physicalIncapacity := 40, causedByWork := true }

/-- The same conflict for whoever draws the compensation of čl. 67 st. 2. -/
theorem conflict_injured (r : Rulebook) (h : ¬ occupationalRequirement.holds (injured r)) :
    GenuineConflict (rightsBar r) noDiscrimination := by
  refine ⟨injured r, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (Or.inr (Or.inr (Or.inr (Or.inl
    ⟨by show 30 ≤ 40; decide, rfl⟩))))⟩, ⟨⟨rfl, rfl, Or.inr (by show 0 < 40; decide), rfl⟩, fun e he => ?_⟩, clash r _⟩,
    unsettled r⟩
  rw [List.mem_singleton.mp he]
  exact h

/-- The bar turns on the disability: without it the rulebook does not bar the person. -/
theorem bar_turns_on_disability (r : Rulebook) : ¬ (rightsBar r).scope { witness r with disability := .none } := by
  rintro ⟨_, (h | h | h | h | h) | h | h⟩
  · cases h
  · cases h.1
  · cases h
  · cases h.2
  all_goals cases h

/-- Control: nothing collides if the absence of the disability is a real and decisive condition of this work and the purpose is justified. -/
theorem no_collision_if_occupational_requirement (r : Rulebook) (h : Determined [realAndDecisive, justifiedPurpose] (witness r)) :
    ¬ Collide (rightsBar r) noDiscrimination (witness r) :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl,
    h _ (List.mem_cons_self ..), h _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))⟩

/-- Control: on the narrower reading neither witness is barred, so nothing collides there. -/
theorem no_collision_if_only_pensions (r : Rulebook) :
    ¬ Collide (barFor ownPension r) noDiscrimination (witness r) ∧
      ¬ Collide (barFor ownPension r) noDiscrimination (injured r) := by
  constructor <;> (rintro ⟨⟨⟨_, (h | h) | h | h⟩, _⟩, _⟩ <;> first | (cases h.1; done) | (cases h; done))

end BihLaw.Findings.Bih2381CrossCheck
