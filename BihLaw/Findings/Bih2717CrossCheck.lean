import BihLaw.Defeasible

/-!
# BIH-2717, cross-check (MH-2755)

Second formalization, written from the claim and the articles only.

The decree of the Government of the Federation on appointments in the federal institutions of social protection
(95/22) has the body that notifies a selected candidate ask for proof that nothing bars the appointment, and names
a certificate of the police as the document that proves the candidate has no convictions. The Federation's law on
criminal procedure, čl. 227 st. 4, gives nobody the right to ask citizens for proof of that kind.
-/

namespace BihLaw.Findings.Bih2717CrossCheck

/-- The post a candidate was selected for (decree čl. 2: 'predsjednika i članova upravnih i nadzornog odbora, kao i na
poziciju direktora'). -/
inductive Post where
  | managementBoard
  | supervisoryBoard
  | director
  | other
  deriving Repr, DecidableEq

/-- One person and one body that deals with the person's appointment. -/
structure Situation where
  /-- the post -/
  post : Post
  /-- the institution is a 'federalna ustanova socijalne zaštite' (decree čl. 1, 2; law 64/22 čl. 1) -/
  federalInstitution : Bool
  /-- the person was chosen from the list of successful candidates (decree čl. 25, 26: 'odabrani kandidat') -/
  selected : Bool
  /-- the body is sending the written notice of the choice before the final appointment (decree čl. 27) -/
  notified : Bool
  /-- the person asked is a citizen ('građanin') -/
  citizen : Bool
  /-- the body asks as a participant in criminal proceedings (used only by a control) -/
  inCriminalProceedings : Bool
  /-- the person applied for the post of their own will (used only by a control) -/
  appliedFreely : Bool
  deriving Repr, DecidableEq

/-- What the body asks the person to submit: one field for each paragraph of decree čl. 29. -/
structure Request where
  /-- st. 1: certificate of a health institution -/
  health : Bool
  /-- st. 2: certificate of the police that the person has no convictions for the listed offences -/
  noConvictions : Bool
  /-- st. 3: certificate of a court on measures for domestic violence -/
  noFamilyMeasures : Bool
  /-- st. 4: signed statement on the other bars -/
  statement : Bool
  deriving Repr, DecidableEq

def decreeSource : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Uredba o postupku dokazivanja ispunjenosti opštih i posebnih uslova za imenovanje u tijela uprave, nadzora i rukovodstva u federalnim ustanovama socijalne zaštite"
  gazette := "Službene novine Federacije BiH 95/22"
  article := "čl. 28 st. 1; čl. 29 st. 2"

def zkpSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
  article := "čl. 227 st. 4"

/-- The decree reaches the situation: a post it covers, in a federal institution, a selected candidate being notified. -/
def DecreeScope (s : Situation) : Prop :=
  s.post ≠ .other ∧ s.federalInstitution = true ∧ s.selected = true ∧ s.notified = true

/-- Decree čl. 28 st. 1: 'Uz pisanu obavijest iz člana 27. ove uredbe od svakog se pojedinog odabranog kandidata traži i
dostavljanje dokaza o nepostojanju zapreka za njegovo imenovanje', for the management board, the supervisory board and
the director under čl. 48, 56 and 63 of the law; čl. 29 st. 2: 'Kao dokument kojim dokazuje neosuđivanost za kaznena
djela utvrđena odredbama člana 48. stav (1) tač. b), c) i d), … kandidat dostavlja uvjerenje ili potvrdu nadležnog
organa unutrašnjih poslova.' All four proofs of čl. 29 are asked for; no paragraph makes one of them optional.
In force 1 December 2022 (čl. 33). -/
def decreeRequest : Norm Situation Request where
  source := decreeSource
  enacted := 20221201
  scope := DecreeScope
  deontic := .duty fun _ r =>
    r.health = true ∧ r.noConvictions = true ∧ r.noFamilyMeasures = true ∧ r.statement = true

/-- ZKP čl. 227 st. 4: 'Niko nema pravo tražiti od građana da podnose dokaze o svojoj osuđivanosti, odnosno
neosuđivanosti.' The one condition is that the person asked is a citizen; the paragraph has no exception. St. 1 and 2
say to whom the keeper of the records may give data, st. 3 lets a citizen get their own: none lets a body ask the citizen.
In force 1 August 2003 (čl. 459). -/
def banOnRequest : Norm Situation Request where
  source := zkpSource
  enacted := 20030801
  scope := fun s => s.citizen = true
  deontic := .duty fun _ r => r.noConvictions = false

/-- A citizen of BiH selected for the management board of a federal institution, to whom the notice is being sent. -/
def witness : Situation where
  post := .managementBoard
  federalInstitution := true
  selected := true
  notified := true
  citizen := true
  inCriminalProceedings := false
  appliedFreely := true

theorem collide : Collide decreeRequest banOnRequest witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by simp [decreeRequest, DecreeScope, witness]),
    Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro r ⟨h, h'⟩
  have h1 : r.noConvictions = true := h.2.1
  have h2 : r.noConvictions = false := h'
  rw [h1] at h2
  cases h2

/-- **The conflict.** A citizen was selected for the management board of a federal institution of social protection. With
the notice of the choice the Ministry must ask for proof that nothing bars the appointment, among it the certificate of
the police on convictions; the law on criminal procedure gives nobody the right to ask a citizen for it. The norms are of
different rank and neither gives way to the other in words, so no rule reconciles them. -/
theorem conflict : GenuineConflict decreeRequest banOnRequest :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply: it stands above the decree. -/
theorem ban_prevails : Prevails banOnRequest decreeRequest witness :=
  (superior_beats_posterior (a := banOnRequest) (b := decreeRequest) rfl (by decide) (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- The conflict is the same for each of the three posts. -/
theorem collide_every_post (s : Situation) (hd : DecreeScope s) (hc : s.citizen = true) :
    Collide decreeRequest banOnRequest s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hc, ?_⟩
  intro r ⟨h, h'⟩
  have h1 : r.noConvictions = true := h.2.1
  have h2 : r.noConvictions = false := h'
  rw [h1] at h2
  cases h2

/-! ## Controls: the readings not taken -/

/-- Control 1: the request as if the law 64/22 itself ordered it. That law bars convicted persons (čl. 48, 56, 63) and
leaves to the Government 'bliže uslove u pogledu postupka za dokazivanje ispunjenosti opštih i posebnih uslova … i
potrebne dokumentacije' (čl. 47 st. 3, 55 st. 3, 62 st. 4). It names the conditions, not the bars, and no document on
convictions. The entry into force is not needed to the day: any date after 1 August 2003 gives the result. -/
def requestByLaw (day : Nat) : Norm Situation Request :=
  { decreeRequest with
    source := { decreeSource with
      rank := .law
      act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 64/22"
      article := "čl. 47 st. 3, čl. 55 st. 3, čl. 62 st. 4" }
    enacted := day }

/-- If the law 64/22 ordered the request, the later law would prevail and nothing would be left of the conflict. -/
theorem settled_if_law_orders_it (day : Nat) (h : 20030801 < day) :
    Settled (requestByLaw day) banOnRequest := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [requestByLaw, banOnRequest, zkpSource], by simp [banOnRequest], h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have := hp.2.2.1 { witness with post := .other } rfl
    exact this.1 rfl
  | posterior => exact Nat.lt_asymm h hp.2.2.2.2
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [requestByLaw, banOnRequest, zkpSource, Rank.Above])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control 2: the ban as a rule for participants in criminal proceedings only (ZKP čl. 1). -/
def banInProceedings : Norm Situation Request :=
  { banOnRequest with scope := fun s => s.citizen = true ∧ s.inCriminalProceedings = true }

/-- Under that reading a body that asks outside criminal proceedings is not reached. Not taken: the paragraph says 'Niko'
and 'od građana', and st. 5 calls the article special provisions that also relate to the law on access to information. -/
theorem no_collision_if_only_in_proceedings (s : Situation) (h : s.inCriminalProceedings = false) :
    ¬ Collide decreeRequest banInProceedings s := by
  intro hc
  have h' : s.inCriminalProceedings = true := hc.2.1.1.2
  rw [h] at h'
  cases h'

/-- Control 3: the ban as not reaching a person who applied for a post of their own will. -/
def banUnlessApplied : Norm Situation Request :=
  { banOnRequest with exceptions := [⟨zkpSource, fun s => s.appliedFreely = true⟩] }

/-- Under that reading nothing collides for a candidate. Not taken: the paragraph has no such words, and st. 3, on data
citizens need for their rights, speaks of what they may get, not of what may be asked of them. -/
theorem no_collision_if_applicants_left_out (s : Situation) (h : s.appliedFreely = true) :
    ¬ Collide decreeRequest banUnlessApplied s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih2717CrossCheck
