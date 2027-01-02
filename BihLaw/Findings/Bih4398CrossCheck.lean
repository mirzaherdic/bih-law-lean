import BihLaw.Defeasible

/-!
# BIH-4398, cross-check (MH-3954)

Second formalization, written from the claim and the articles in `corpus/` only.

The veterans' law of Tuzlanski kanton lets the bodies that decide on supplementary rights publish, also on the Ministry's web page, the list of
the persons who were granted a right, with their personal data and the amounts (čl. 56 st. 2). Some of those rights exist only because of an
illness, a wound or a disability (čl. 9: medicines 'неопходни за лијечење рана, повреда, озљеда, болести'). The state law on personal data
forbids the processing of health data (čl. 11 st. 1) outside the conditions of st. 2.

Tač. g of st. 2 turns on the quality of the law behind the processing. Whether the canton's law has it is for the Agency or a court: an open
term, and `conflict` assumes that it is not met in the witness.
-/

namespace BihLaw.Findings.Bih4398CrossCheck

/-- Where a list is put up. Čl. 56 st. 2 names all of these places. -/
inductive Place where
  | ministryWebsite
  | cantonNoticeBoard
  | ministryInfoPoint
  | veteransAssociation
  | municipalService
  deriving DecidableEq

structure Situation where
  /-- The publisher conducts the procedure of čl. 53 or 54 (municipal service, Ministry, the Government's appeal commission). -/
  conductsProcedure : Bool
  /-- The person was granted a right under the canton's law. -/
  rightGranted : Bool
  /-- The publication serves the openness of the body's work. -/
  forTransparency : Bool
  /-- The right granted tells something of the person's state of health (čl. 9; also čl. 7, 8, 11). -/
  rightRevealsHealth : Bool
  /-- Data law čl. 5 st. 1: automated, or part of a collection of personal data. -/
  inCollection : Bool
  /-- Data law čl. 5 st. 3: a competent body acting against crime (Part Two does not apply). -/
  crimePurpose : Bool
  /-- Data law čl. 6 st. 1. -/
  seatInBiH : Bool
  /-- Čl. 11 st. 2 a. -/
  explicitConsent : Bool
  /-- Čl. 11 st. 2 b: needed to carry out duties or exercise rights of social protection, under a law with safeguards. -/
  neededForSocialRights : Bool
  /-- Čl. 11 st. 2 c. -/
  vitalInterest : Bool
  /-- Čl. 11 st. 2 d: a non-profit body, about its members, not disclosed outside. -/
  ownMembers : Bool
  /-- Čl. 11 st. 2 e. -/
  madePublicByPerson : Bool
  /-- Čl. 11 st. 2 f. -/
  legalClaimOrCourt : Bool
  /-- Čl. 11 st. 2 h and i: care and its management under professional secrecy, public health. -/
  healthCarePurpose : Bool
  /-- Čl. 11 st. 2 j: archives, research, statistics. -/
  archiveOrResearch : Bool
  /-- Čl. 116 st. 2: the processing had begun before the law applied. -/
  begunBefore : Bool
  /-- `YYYYMMDD`. -/
  date : Nat

/-- One entry of a published list. -/
structure Entry where
  place : Place
  /-- The person is named, or can be identified otherwise. -/
  identifiesPerson : Bool
  /-- The entry says which right was granted. -/
  namesRight : Bool

def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski"
    rank := .law
    act := "Закон о допунским правима бранилаца и чланова њихових породица"
    gazette := "Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst"
    article := article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25"
    article := article }

/-- Čl. 56 st. 2: 'Водитељи поступка из чланова 53. и 54. овог закона, у циљу транспарентности рада … могу вршити објаву листа лица која су
остварила право по овом закону са личним подацима и одобреним износима на службеној интернет страници Министарства, на огласним плочама
Кантона, …'. St. 1: 'могу се без претходних сагласности носиоца података објављивати лични подаци'.

The list is of everyone who was granted 'право по овом закону', so also of those granted a right of čl. 9, and no word leaves out the right or
any kind of personal data. No clause gives way to the data law: st. 1 only names a ground of the law of 2006 for publishing without consent
(the other reading: `no_conflict_if_reference_yields`). -/
def mayPublish : Norm Situation Entry where
  source := cantonLaw "čl. 56 st. 1 i 2, čl. 9"
  scope := fun s => s.conductsProcedure = true ∧ s.rightGranted = true ∧ s.forTransparency = true
  deontic := .permission fun _ _ => True

/-- Čl. 11 st. 2 tač. g. -/
def substantialInterestLaw : OpenTerm Situation where
  term := "neophodna za potrebe značajnog javnog interesa, na osnovu zakona koji je proporcionalan legitimnom cilju i kojim se poštuje suština prava na zaštitu ličnih podataka i osiguravaju primjerene i posebne mjere"
  source := dataLaw "čl. 11 st. 2 tač. g"
  decidedBy := "Agencija za zaštitu ličnih podataka u Bosni i Hercegovini, sud"
  why := "Necessity, a substantial public interest, proportionality and adequate safeguards are judgments on the canton's law"

/-- Čl. 11 st. 1: 'Obrada … podataka o zdravlju … je zabranjena.' Health data are personal data 'u vezi s fizičkim ili mentalnim zdravljem …,
uključujući pružanje zdravstvenih usluga, koji daje informacije o njegovom zdravstvenom stanju' (čl. 4 tač. s); processing includes 'otkrivanje
prijenosom, širenjem ili stavljanjem na raspolaganje' (tač. c). The forbidden entry names the person and a right that tells of their health.

Scope: čl. 5 st. 1 and 3, čl. 6 st. 1, and čl. 120 (applied after 210 days from 8 March 2025). Exceptions: every point of čl. 11 st. 2, and
čl. 116 st. 2 for processing already begun, until 8 March 2027. Čl. 25 lets a law restrict čl. 7, 14 to 24 and 36, not čl. 11. Čl. 53 st. 1
(personal data in official documents) is bound to protection 'u skladu s ovim zakonom' and is no exception here; see
`no_conflict_if_art53_excepts`. -/
def healthDataForbidden : Norm Situation Entry where
  source := dataLaw "čl. 11 st. 1"
  scope := fun s => s.rightRevealsHealth = true ∧ s.inCollection = true ∧ s.crimePurpose = false ∧ s.seatInBiH = true ∧
    20251005 ≤ s.date
  exceptions :=
    [ ⟨dataLaw "čl. 11 st. 2 tač. a", fun s => s.explicitConsent = true⟩,
      ⟨dataLaw "čl. 11 st. 2 tač. b", fun s => s.neededForSocialRights = true⟩,
      ⟨dataLaw "čl. 11 st. 2 tač. c", fun s => s.vitalInterest = true⟩,
      ⟨dataLaw "čl. 11 st. 2 tač. d", fun s => s.ownMembers = true⟩,
      ⟨dataLaw "čl. 11 st. 2 tač. e", fun s => s.madePublicByPerson = true⟩,
      ⟨dataLaw "čl. 11 st. 2 tač. f", fun s => s.legalClaimOrCourt = true⟩,
      ⟨dataLaw "čl. 11 st. 2 tač. g", fun s => substantialInterestLaw.Holds s⟩,
      ⟨dataLaw "čl. 11 st. 2 tač. h, i", fun s => s.healthCarePurpose = true⟩,
      ⟨dataLaw "čl. 11 st. 2 tač. j", fun s => s.archiveOrResearch = true⟩,
      ⟨dataLaw "čl. 116 st. 2", fun s => s.begunBefore = true ∧ s.date ≤ 20270308⟩ ]
  deontic := .duty fun _ c => ¬ (c.identifiesPerson = true ∧ c.namesRight = true)

/-- In June 2026 a war invalid is granted medicines for an illness contracted in service (čl. 9). The service began to publish such lists in
2026. The person did not consent. The right is already granted, so its exercise does not need the publication (tač. b), whose only aim is
openness. -/
def witness : Situation where
  conductsProcedure := true
  rightGranted := true
  forTransparency := true
  rightRevealsHealth := true
  inCollection := true
  crimePurpose := false
  seatInBiH := true
  explicitConsent := false
  neededForSocialRights := false
  vitalInterest := false
  ownMembers := false
  madePublicByPerson := false
  legalClaimOrCourt := false
  healthCarePurpose := false
  archiveOrResearch := false
  begunBefore := false
  date := 20260615

/-- **The conflict.** The canton's law lets the service put the war invalid's name and the right to medicines on the Ministry's web page; the
state law forbids it, if (assumed) the canton's law is not one that tač. g asks for. Two legal orders, and neither norm gives way by its words. -/
theorem conflict (hg : ¬ substantialInterestLaw.Holds witness) : GenuineConflict mayPublish healthDataForbidden := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨rfl, rfl, rfl, rfl, by decide⟩, ?_⟩,
    ⟨.ministryWebsite, true, true⟩, trivial, fun h => h ⟨rfl, rfl⟩⟩, ?_⟩
  · intro e he
    simp only [healthDataForbidden, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    case inr.inr.inr.inr.inr.inr.inl => exact hg
    all_goals simp [witness]
  · exact unsettled_of_order_ne (by simp [mayPublish, healthDataForbidden, cantonLaw, dataLaw]) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- Consent, a law of the quality of tač. g, or the transitional time removes the collision. -/
theorem no_conflict_if_excepted (s : Situation)
    (h : s.explicitConsent = true ∨ substantialInterestLaw.Holds s ∨ (s.begunBefore = true ∧ s.date ≤ 20270308)) :
    ¬ Collide mayPublish healthDataForbidden s := by
  intro hc
  have hall := hc.2.1.2
  simp only [healthDataForbidden, List.forall_mem_cons] at hall
  obtain ⟨a, _, _, _, _, _, g, _, _, t, _⟩ := hall
  rcases h with h | h | h
  · exact a h
  · exact g h
  · exact t h

/-- A right that tells nothing of the person's health (say, a scholarship) is not touched by čl. 11. -/
theorem no_conflict_if_no_health_data (s : Situation) (h : s.rightRevealsHealth = false) :
    ¬ Collide mayPublish healthDataForbidden s :=
  fun hc => absurd (h.symm.trans hc.2.1.1.1) (by decide)

/-- The reading not taken: 'са личним подацима' means ordinary personal data only, and the right is left out where it tells of health. -/
def mayPublishOrdinaryData : Norm Situation Entry :=
  { mayPublish with deontic := .permission fun s c => s.rightRevealsHealth = true → c.namesRight = false }

theorem no_conflict_if_ordinary_data_only (s : Situation) : ¬ Collide mayPublishOrdinaryData healthDataForbidden s := by
  intro ⟨_, hb, c, hp, hn⟩
  refine hn fun h => ?_
  exact absurd ((hp hb.1.1).symm.trans h.2) (by decide)

/-- The reading not taken: data law čl. 53 st. 1 as an exception of čl. 11 for whatever a law lets a public body disclose. -/
def forbiddenUnlessArt53 : Norm Situation Entry :=
  { healthDataForbidden with
    exceptions := ⟨dataLaw "čl. 53 st. 1", fun s => s.conductsProcedure = true⟩ :: healthDataForbidden.exceptions }

theorem no_conflict_if_art53_excepts (s : Situation) : ¬ Collide mayPublish forbiddenUnlessArt53 s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) hc.1.1.1

/-- The reading not taken: the heading of čl. 56 and the words of st. 1 'у складу са чланом 6. …  Закона о заштити личних података' make the
whole article give way to the state law on personal data. -/
def mayPublishIfDataLawAllows : Norm Situation Entry :=
  { mayPublish with yields := fun src => src.act = "Zakon o zaštiti ličnih podataka" }

theorem no_conflict_if_reference_yields : ¬ GenuineConflict mayPublishIfDataLawAllows healthDataForbidden := by
  intro ⟨_, _, _, h⟩
  refine h ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  have hj : ¬ SameOrder mayPublishIfDataLawAllows healthDataForbidden := by
    simp [SameOrder, mayPublishIfDataLawAllows, mayPublish, healthDataForbidden, cantonLaw, dataLaw]
  intro β hp
  cases β with
  | specialis => exact hj hp.1
  | posterior => exact hj hp.1
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4398CrossCheck
