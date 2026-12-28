import BihLaw.Defeasible

/-!
# BIH-3033, blind cross-check (MH-2766)

Independent second formalization, from the claim and the corpus text only. The rulebook has each record of the register of driving
licences hold the holder's fingerprints. The state data protection law forbids processing biometric data to identify a person uniquely
(čl. 11 st. 1), and allows any processing of biometric data only where a law prescribes it or it is necessary for listed aims (čl. 57a st. 1).

No provision read on driving licences names fingerprints (Zakon o osnovama sigurnosti saobraćaja čl. 10, 187, 244, 252a), unlike the law
on identity cards čl. 6. The law on the Agency čl. 21 tač. b and g leaves the content of the register and 'posebne procedure razmjene
i zaštite biometrijskih … podataka' to the Council of Ministers. Whether that is the law the exceptions ask for is `lawWithSafeguards`
and `prescribedByLaw`: open, and both results are proved.
-/

namespace BihLaw.Findings.Bih3033CrossCheck

/-- The rulebook on the content and keeping of the registers, at the article given. -/
def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o sadržaju i načinu vođenja evidencija"
    gazette := "Službeni glasnik BiH 55/15"
    article }

/-- The state Zakon o zaštiti ličnih podataka, at the article given. -/
def data (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25"
    article }

/-- One holder's record in the register of driving licences. -/
structure Situation where
  /-- a record of the register of driving licences the Agency keeps (rulebook čl. 26, 27) -/
  licenceRecord : Bool
  /-- the prints serve to tell the holder from everyone else (data law čl. 11 st. 1, 'u svrhu jedinstvene identifikacije lica'); the
  rulebook's purposes include stopping double licences (čl. 26 tač. c) -/
  uniqueIdentification : Bool
  /-- data law čl. 11 st. 2 tač. a: explicit consent -/
  explicitConsent : Bool
  /-- data law čl. 11 st. 2 tač. b: labour and social security law -/
  labourOrSocial : Bool
  /-- data law čl. 11 st. 2 tač. c: vital interests of a person who cannot consent -/
  vitalInterest : Bool
  /-- data law čl. 11 st. 2 tač. d: a non-profit body and its members -/
  nonProfit : Bool
  /-- data law čl. 11 st. 2 tač. e: the holder has made them public -/
  madePublic : Bool
  /-- data law čl. 11 st. 2 tač. f: legal claims, courts -/
  legalClaim : Bool
  /-- data law čl. 11 st. 2 tač. h, i, j: medicine, public health, archives and research -/
  healthOrResearch : Bool
  /-- data law čl. 5 st. 3: a competent authority processes for the purposes of crime and public security -/
  crimePurpose : Bool
  /-- data law čl. 116 st. 2 -/
  begunBefore : Bool
  /-- day of the entry, `YYYYMMDD` -/
  date : Nat

/-- What the Agency does. -/
structure Conduct where
  recordsPrints : Bool

/-- Rulebook čl. 27 tač. d: 'Evidencija vozačkih dozvola sadrži sljedeće podatke u svakom pojedinačnom zapisu: … podaci o otiscima prstiju
(jpg, wsq, do 200Kb)'. No exception for a holder who refuses. In force 21 July 2015. -/
def printsEntry : Norm Situation Conduct where
  source := rulebook "čl. 27 tač. d"
  enacted := 20150721
  scope s := s.licenceRecord = true ∧ 20150721 ≤ s.date
  deontic := .duty fun _ c => c.recordsPrints = true

/-- Data law čl. 11 st. 2 tač. g. -/
def lawWithSafeguards : OpenTerm Situation :=
  { term := "neophodna za potrebe značajnog javnog interesa, na osnovu zakona koji je proporcionalan legitimnom cilju i kojim se poštuje suština prava na zaštitu ličnih podataka i osiguravaju primjerene i posebne mjere za zaštitu osnovnih prava i interesa nosioca podataka"
    source := data "čl. 11 st. 2 tač. g"
    decidedBy := "the controller, then the Agency for the protection of personal data and the courts"
    why := "whether the law on the Agency čl. 21, which leaves the content and the safeguards to the Council of Ministers, is such a law, and whether prints are necessary for driving licences, are judgments" }

/-- Data law čl. 57a st. 1, first ground. -/
def prescribedByLaw : OpenTerm Situation :=
  { term := "propisana zakonom"
    source := data "čl. 57a st. 1"
    decidedBy := "the controller, then the Agency for the protection of personal data and the courts"
    why := "the law on the Agency čl. 21 tač. b and g names biometric data but leaves the content of each register to the Council of Ministers" }

/-- Data law čl. 57a st. 1, the other grounds, with the weighing of its last clause. -/
def necessary : OpenTerm Situation :=
  { term := "nužna za zaštitu lica, imovine, klasificiranih podataka, poslovnih tajni ili za pojedinačnu i sigurnu identifikaciju korisnika usluga, uzimajući u obzir da ne prevladavaju interesi nosioca podataka"
    source := data "čl. 57a st. 1"
    decidedBy := "the controller, then the Agency for the protection of personal data and the courts"
    why := "necessity and the weighing of interests are judgments" }

/-- Data law čl. 5 st. 3 and čl. 116 st. 2, which reach both norms below. -/
def general : List (Exception Situation) :=
  [ { source := data "čl. 5 st. 3", holds := fun s => s.crimePurpose = true }
  , { source := data "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.date ≤ 20270308 } ]

/-- Data law čl. 11 st. 1: 'obrada … biometrijskih podataka u svrhu jedinstvene identifikacije lica … je zabranjena', with the exceptions of
st. 2. Fingerprints are biometric data (čl. 4 tač. r, 'daktiloskopski podaci'); recording and storing are processing (tač. c). The ban
binds whoever processes, controller or processor. Čl. 57a adds conditions and lifts no ban. Applied from 5 October 2025 (čl. 120). -/
def ban : Norm Situation Conduct where
  source := data "čl. 11 st. 1"
  enacted := 20250308
  scope s := s.licenceRecord = true ∧ s.uniqueIdentification = true ∧ 20251005 ≤ s.date
  exceptions :=
    { source := data "čl. 11 st. 2 tač. g", holds := lawWithSafeguards.Holds } ::
    { source := data "čl. 11 st. 2 tač. a", holds := fun s => s.explicitConsent = true } ::
    { source := data "čl. 11 st. 2 tač. b, c, d, e, f, h, i, j"
      holds := fun s => s.labourOrSocial = true ∨ s.vitalInterest = true ∨ s.nonProfit = true ∨ s.madePublic = true ∨
        s.legalClaim = true ∨ s.healthOrResearch = true } :: general
  deontic := .duty fun _ c => c.recordsPrints = false

/-- Data law čl. 57a st. 1: 'može se provoditi samo ako je propisana zakonom ili ako je nužna za …'. It reaches prints kept for any purpose. -/
def onlyIf : Norm Situation Conduct where
  source := data "čl. 57a st. 1"
  enacted := 20250308
  scope s := s.licenceRecord = true ∧ 20251005 ≤ s.date
  exceptions :=
    { source := data "čl. 57a st. 1", holds := prescribedByLaw.Holds } ::
    { source := data "čl. 57a st. 1", holds := necessary.Holds } :: general
  deontic := .duty fun _ c => c.recordsPrints = false

/-- In November 2026 a new driver gets a first licence. The Agency enters the record, prints included, so that nobody gets a second licence
under another name. The driver has not consented. -/
def witness : Situation :=
  { licenceRecord := true, uniqueIdentification := true, explicitConsent := false, labourOrSocial := false, vitalInterest := false
    nonProfit := false, madePublic := false, legalClaim := false, healthOrResearch := false, crimePurpose := false
    begunBefore := false, date := 20261116 }

theorem printsEntry_applies : printsEntry.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [printsEntry, witness])

theorem clash (s : Situation) : Deontic.Clash printsEntry.deontic ban.deontic s := by
  intro c ⟨h1, h2⟩
  exact absurd (h1.symm.trans h2) (by decide)

/-- The witness falls under both: the rulebook has the prints recorded, the law forbids it. It rests on one determination: no law of the
kind čl. 11 st. 2 tač. g asks for stands behind the entry. -/
theorem conflict (hg : ¬ lawWithSafeguards.Holds witness) : GenuineConflict printsEntry ban := by
  refine ⟨witness, ⟨printsEntry_applies, ⟨by simp [ban, witness], ?_⟩, clash _⟩,
    unsettled_of_rank_ne (by simp [printsEntry, ban, rulebook, data]) (fun h => h) (fun h => h)⟩
  intro e h
  simp only [ban, general, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl
  · exact hg
  all_goals simp [witness]

/-- The same record against čl. 57a st. 1, also where the prints were not kept to identify the holder. -/
theorem conflict_57a (hl : ¬ prescribedByLaw.Holds witness) (hn : ¬ necessary.Holds witness) :
    GenuineConflict printsEntry onlyIf := by
  refine ⟨witness, ⟨printsEntry_applies, ⟨by simp [onlyIf, witness], ?_⟩, clash _⟩,
    unsettled_of_rank_ne (by simp [printsEntry, onlyIf, rulebook, data]) (fun h => h) (fun h => h)⟩
  intro e h
  simp only [onlyIf, general, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl
  · exact hl
  · exact hn
  all_goals simp [witness]

/-- Control: if the law on the Agency is the law of čl. 11 st. 2 tač. g, nothing collides with the ban. -/
theorem no_collision_if_law (s : Situation) (h : lawWithSafeguards.Holds s) : ¬ Collide printsEntry ban s :=
  not_collide_of_defeated_right ⟨{ source := data "čl. 11 st. 2 tač. g", holds := lawWithSafeguards.Holds }, by simp [ban], h⟩

/-- Control: a holder who has explicitly consented is outside the ban. -/
theorem no_collision_if_consent (s : Situation) (h : s.explicitConsent = true) : ¬ Collide printsEntry ban s :=
  not_collide_of_defeated_right
    ⟨{ source := data "čl. 11 st. 2 tač. a", holds := fun s => s.explicitConsent = true }, by simp [ban], h⟩

/-- Control: prints kept for no unique identification are outside čl. 11 st. 1. -/
theorem no_collision_without_identification (s : Situation) (h : s.uniqueIdentification = false) : ¬ Collide printsEntry ban s := by
  intro hc
  have := hc.2.1.1.2.1
  simp [h] at this

end BihLaw.Findings.Bih3033CrossCheck
