import BihLaw.Defeasible

/-!
# BIH-3175, cross-check (MH-2773)

Second formalization, written from the claim and the articles in `corpus/` only.

The state rulebook on data about discrimination cases has every competent institution keep a record of each reported case, with the
'Nacionalnost' of the person who filed it (čl. 7 tač. 2 f; Obrazac 1). The state law on personal data forbids processing data that reveal
ethnic origin (čl. 11 st. 1) unless one of the conditions of st. 2 is met.

Two of those conditions turn on the quality of the law behind the processing (tač. g and j). The Zakon o zabrani diskriminacije čl. 8 orders
the records and leaves their content to the rulebook; it names neither nationality nor any safeguard. Whether it is still such a law is for
the Agency or a court, so both conditions are open terms and `conflict` assumes that neither is met in the witness.

Controls: consent, either open term, and the transitional period each remove the collision; so does 'Nacionalnost' read as citizenship, an
entry that no longer leads to the person, and rulebook čl. 6 read as a proviso on the whole record.
-/

namespace BihLaw.Findings.Bih3175CrossCheck

structure Situation where
  /-- An institution of rulebook čl. 4 st. 1 or 2 (čl. 2 tač. d: legislative, judicial, executive authorities, holders of public powers). -/
  competentInstitution : Bool
  /-- A case of reported discrimination (čl. 2 tač. f). -/
  reportedCase : Bool
  /-- Who filed is a natural person ('Pojedinac'); a group or a legal person has no personal data. -/
  filedByIndividual : Bool
  /-- The person's 'nacionalnost' tells their ethnic origin, and not only their citizenship. -/
  revealsEthnicOrigin : Bool
  /-- Data law čl. 5 st. 1: automated, or part of a collection of personal data or meant for one. -/
  inCollection : Bool
  /-- Čl. 5 st. 3: a competent body processing to prevent or prosecute crimes (Part Two, with čl. 11, does not apply). -/
  crimePurpose : Bool
  /-- Čl. 6 st. 1: the controller has its seat in BiH. -/
  seatInBiH : Bool
  /-- Čl. 11 st. 2 a. -/
  explicitConsent : Bool
  /-- Čl. 11 st. 2 b: necessary under labour, social insurance or social protection law. -/
  labourOrSocialLaw : Bool
  /-- Čl. 11 st. 2 c. -/
  vitalInterest : Bool
  /-- Čl. 11 st. 2 d: a non-profit body, about its own members. -/
  ownMembers : Bool
  /-- Čl. 11 st. 2 e. -/
  madePublicByPerson : Bool
  /-- Čl. 11 st. 2 f: necessary for a legal claim, or a court acting as a court. -/
  legalClaimOrCourt : Bool
  /-- Čl. 11 st. 2 h and i: medicine, health and social care, public health. -/
  healthPurpose : Bool
  /-- Čl. 116 st. 2: the controller had begun this processing before the law applied. -/
  begunBefore : Bool
  /-- `YYYYMMDD`. -/
  date : Nat

structure Conduct where
  /-- The nationality of the person who filed the case is written into the record. -/
  nationalityRecorded : Bool
  /-- The entry belongs to the numbered case, through which the person can be identified. -/
  tiedToCase : Bool

def rulebook (article : String) : Source :=
  { jurisdiction := .state
    rank := .bylaw
    act := "Pravilnik o načinu prikupljanja podataka o predmetima diskriminacije u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 51/23"
    article := article }

def protectionLaw (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25"
    article := article }

/-- Rulebook čl. 4 st. 1: the Ombudsmen 'i ostale nadležne institucije u Bosni i Hercegovini dužni su voditi redovnu evidenciju svih slučajeva
prijavljene diskriminacije'. Čl. 7: the record of the institutions of čl. 4 st. 1 and 2 'sadrže podatke o: … 2) Podnosiocu tužbe/žalbe/podneska: …
f) Nacionalnost'. The entry is made per case: the form 'se popunjava uz svaki predmet diskriminacije' (čl. 2 tač. b) and starts with the number of
the case ('Ev.br.: PD ___/___', Obrazac 1, which has the field 'Nacionalnost: ___').

Čl. 10 frees institutions with a database of their own from the forms, not from the content čl. 7 lays down, so it is no exception here.
Čl. 6 is read by its words: 'U slučaju potrebe, u izradi godišnjeg izvještaja … prikupljanje ličnih podataka vrši se u skladu sa Zakonom o zaštiti
ličnih podataka … u cilju razdvajanja predmeta diskriminacije'. It speaks of the reports and of telling cases apart, not of what čl. 7 has
every record contain. The other reading is `no_conflict_if_art6_covers_record`. -/
def recordNationality : Norm Situation Conduct :=
  { source := rulebook "čl. 4 st. 1; čl. 7 tač. 2; čl. 2 tač. b; Obrazac 1"
    enacted := 20230919
    scope := fun s => s.competentInstitution = true ∧ s.reportedCase = true ∧ s.filedByIndividual = true
    deontic := .duty fun _ c => c.nationalityRecorded = true ∧ c.tiedToCase = true }

/-- Čl. 11 st. 2 tač. g. The law at hand is the Zakon o zabrani diskriminacije čl. 8. -/
def substantialInterestLaw : OpenTerm Situation :=
  { term := "neophodna za potrebe značajnog javnog interesa, na osnovu zakona koji je proporcionalan legitimnom cilju i kojim se poštuje suština prava na zaštitu ličnih podataka i osiguravaju primjerene i posebne mjere"
    source := protectionLaw "čl. 11 st. 2 tač. g"
    decidedBy := "Agencija za zaštitu ličnih podataka u Bosni i Hercegovini, sud"
    why := "Necessity, a substantial public interest, proportionality and adequate safeguards are judgments on the law that orders the records" }

/-- Čl. 11 st. 2 tač. j, with the safeguards of čl. 56 st. 1. The same law is at hand. -/
def statisticsLaw : OpenTerm Situation :=
  { term := "neophodna za … statističke potrebe u skladu s članom 56. stav (1) ovog zakona, a na osnovu posebnog zakona, koji je proporcionalan legitimnom cilju i kojim se poštuje suština prava na zaštitu podataka i osiguravaju primjerene i posebne mjere"
    source := protectionLaw "čl. 11 st. 2 tač. j"
    decidedBy := "Agencija za zaštitu ličnih podataka u Bosni i Hercegovini, sud"
    why := "Whether statistics need the entry in each case, and whether the special law is proportionate and has adequate safeguards, are judgments" }

/-- Data law čl. 11 st. 1: 'Obrada ličnih podataka koji otkrivaju rasno ili etničko porijeklo … je zabranjena.' 'Obrada' includes 'prikupljanje,
evidentiranje, … čuvanje' (čl. 4 tač. c); personal data concern a person who can be identified, also indirectly (čl. 4 tač. a, b). So the
forbidden conduct is an entry tied to the person's case.

Scope: čl. 5 st. 1 and 3, čl. 6 st. 1; applied from October 2025 (čl. 120). Exceptions: every point of čl. 11 st. 2, and čl. 116 st. 2 until
8 March 2027 for processing already begun. Čl. 25 lets a law restrict čl. 7, 14 to 24 and 36, not čl. 11. -/
def ethnicDataForbidden : Norm Situation Conduct :=
  { source := protectionLaw "čl. 11 st. 1"
    enacted := 20250308
    scope := fun s => s.filedByIndividual = true ∧ s.revealsEthnicOrigin = true ∧ s.inCollection = true ∧ s.crimePurpose = false ∧
      s.seatInBiH = true ∧ 20251005 ≤ s.date
    exceptions :=
      [ { source := protectionLaw "čl. 11 st. 2 tač. a", holds := fun s => s.explicitConsent = true },
        { source := protectionLaw "čl. 11 st. 2 tač. b", holds := fun s => s.labourOrSocialLaw = true },
        { source := protectionLaw "čl. 11 st. 2 tač. c", holds := fun s => s.vitalInterest = true },
        { source := protectionLaw "čl. 11 st. 2 tač. d", holds := fun s => s.ownMembers = true },
        { source := protectionLaw "čl. 11 st. 2 tač. e", holds := fun s => s.madePublicByPerson = true },
        { source := protectionLaw "čl. 11 st. 2 tač. f", holds := fun s => s.legalClaimOrCourt = true },
        { source := protectionLaw "čl. 11 st. 2 tač. g", holds := fun s => substantialInterestLaw.Holds s },
        { source := protectionLaw "čl. 11 st. 2 tač. h, i", holds := fun s => s.healthPurpose = true },
        { source := protectionLaw "čl. 11 st. 2 tač. j", holds := fun s => statisticsLaw.Holds s },
        { source := protectionLaw "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.date ≤ 20270308 } ]
    deontic := .duty fun _ c => ¬ (c.nationalityRecorded = true ∧ c.tiedToCase = true) }

/-- A person complains to an administrative body in December 2026 that they were refused a service because of their age, and does not agree
to their nationality being recorded. The body began to keep such records in 2026. -/
def witness : Situation :=
  { competentInstitution := true, reportedCase := true, filedByIndividual := true, revealsEthnicOrigin := true, inCollection := true
    crimePurpose := false, seatInBiH := true, explicitConsent := false, labourOrSocialLaw := false, vitalInterest := false
    ownMembers := false, madePublicByPerson := false, legalClaimOrCourt := false, healthPurpose := false, begunBefore := false
    date := 20261201 }

/-- The rulebook has the body enter the complainant's nationality in the record of the case; the law forbids it, since the complaint is about
age, the person does not consent, and (assumed) the law behind the records is not one tač. g or j asks for. A bylaw against a law of
the same legal order, neither yielding: the later date does not settle it, *lex superior* only says that the law is applied. -/
theorem conflict (hg : ¬ substantialInterestLaw.Holds witness) (hj : ¬ statisticsLaw.Holds witness) :
    GenuineConflict recordNationality ethnicDataForbidden := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, rfl, rfl, by decide⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he
    simp only [ethnicDataForbidden, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    case inr.inr.inr.inr.inr.inr.inl => exact hg
    case inr.inr.inr.inr.inr.inr.inr.inr.inl => exact hj
    all_goals simp [witness]
  · intro c hc
    exact hc.2 hc.1
  · exact unsettled_of_rank_ne (by simp [recordNationality, ethnicDataForbidden, rulebook, protectionLaw]) (fun h => h) (fun h => h)

/-- Control: any exception of čl. 11 st. 2 or čl. 116 st. 2 removes the collision; here consent, the two open terms and the transition. -/
theorem no_conflict_if_excepted (s : Situation)
    (h : s.explicitConsent = true ∨ substantialInterestLaw.Holds s ∨ statisticsLaw.Holds s ∨ (s.begunBefore = true ∧ s.date ≤ 20270308)) :
    ¬ Collide recordNationality ethnicDataForbidden s := by
  intro hc
  have hall := hc.2.1.2
  simp only [ethnicDataForbidden, List.forall_mem_cons] at hall
  obtain ⟨a, _, _, _, _, _, g, _, j, t, _⟩ := hall
  rcases h with h | h | h | h
  · exact a h
  · exact g h
  · exact j h
  · exact t h

/-- Control: if 'Nacionalnost' told only the citizenship, čl. 11 would not be touched. -/
theorem no_conflict_if_citizenship (s : Situation) (h : s.revealsEthnicOrigin = false) :
    ¬ Collide recordNationality ethnicDataForbidden s :=
  fun hc => absurd (h.symm.trans hc.2.1.1.2.1) (by decide)

/-- Control: the law does not forbid figures by nationality that lead to nobody (the yearly report, Obrazac 2). Only the entry in the case does. -/
theorem figures_allowed (s : Situation) (c : Conduct) (h : c.tiedToCase = false) :
    ∃ f, ethnicDataForbidden.deontic = .duty f ∧ f s c :=
  ⟨_, rfl, fun hc => absurd (h.symm.trans hc.2) (by decide)⟩

/-- The reading not taken: čl. 6 ('prikupljanje ličnih podataka vrši se u skladu sa Zakonom o zaštiti ličnih podataka') as a proviso on the whole
record, so that the rulebook itself gives way to the law on personal data. -/
def recordIfLawAllows : Norm Situation Conduct :=
  { recordNationality with yields := fun src => src.act = "Zakon o zaštiti ličnih podataka" }

/-- Control: on that reading the pair is settled for the law. -/
theorem no_conflict_if_art6_covers_record : ¬ GenuineConflict recordIfLawAllows ethnicDataForbidden := by
  intro ⟨_, _, _, h⟩
  refine h ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by simp [SameRank, recordIfLawAllows, recordNationality, ethnicDataForbidden, rulebook, protectionLaw])
  | posterior => exact absurd hp.2.1 (by simp [SameRank, recordIfLawAllows, recordNationality, ethnicDataForbidden, rulebook, protectionLaw])
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3175CrossCheck
