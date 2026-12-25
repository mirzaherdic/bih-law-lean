import BihLaw.Defeasible

/-!
# BIH-1885, second formalization (MH-1713): identity card biometrics used for a passport applied for at a consulate

Written without sight of the first module. Texts read in `corpus/`: Zakon o ličnoj karti čl. 1–11, 18, 22–27, 40; Zakon o putnim
ispravama čl. 13–15, 19, 19c, 26–28; Zakon o Agenciji čl. 2, 8, 9, 11, 20, 21; Uputstvo 83/13 (whole); Zakon o upravnom postupku
čl. 126–128; Zakon o zaštiti ličnih podataka (12/25) čl. 7, 8, 11, 57a; Pravilnik o sadržaju i načinu vođenja evidencija čl. 14–25.

* **Law**, čl. 25 st. 1 of the identity card law: "Organi ovlašteni za vođenje i održavanje centralne, entitetskih i mjesnih evidencija
  u članu 22. mogu prikupljati, obrađivati, pohranjivati i koristiti lične podatke iz evidencije jedino u svrhu provođenja ovog zakona,
  ako zakonom nije drugačije propisano." The records hold photograph, signature and prints (čl. 23 st. 1 tač. a, 6 st. 1).
* **Instruction**, čl. 2 st. 2: where the applicant applied for a travel document 'ili ličnu kartu' in the last 36 months, "ne treba
  ponovo akvizirati biometrijske podatke, već se koriste postojeći".

**Does a law prescribe otherwise?** Čl. 9 st. 3 of the Agency law allows a transfer from the records to:
* a) the source body of the data. For identity cards these are the entity and District police bodies (identity card law čl. 7 st. 1),
  which also issue passports, so the finding leaves them out. A consulate is not one.
* b) a receiving body 'koji je izričito zakonski ovlašten' to have such data. None of the laws read authorises a consulate or
  the Ministry of Foreign Affairs to have identity card biometrics.
* c) a receiving body that cannot do its legal duty without them. A consulate takes the data itself (travel documents law čl. 19c).

Others looked at: ZUP čl. 127 st. 3 has the official obtain 'podatke o činjenicama' kept in official records; a photograph, print or
signature is no fact to be proved but what the document is made of, and čl. 19c says where it comes from. The data protection law
lets the applicant consent (čl. 8 st. 1 tač. a, 11 st. 2 tač. a) and otherwise asks for a law (čl. 57a st. 1). Čl. 9 st. 1 of the Agency
law is general, and st. 3 gives its rules.

**The clause yields to laws only.** 'Zakonom' is not the Agency's instruction, so čl. 25 does not give way to it.
-/

namespace BihLaw.Findings.Bih1885CrossCheck

/-- Where the travel document is applied for. -/
inductive Office where
  /-- an entity or Brčko District body, itself a source body of identity card data -/
  | domesticBody
  /-- a diplomatic or consular mission (travel documents law čl. 15) -/
  | consulate
  deriving DecidableEq

/-- An application for a travel document. -/
structure Application where
  office : Office
  /-- months since the last application for an identity card -/
  monthsSinceIdCard : Option Nat
  /-- months since the last application for a travel document -/
  monthsSinceTravelDocument : Option Nat
  /-- sent to have the data taken again (instruction čl. 2 st. 3) -/
  sentForRetaking : Bool
  /-- a law expressly authorises the office to have identity card biometrics (Agency law čl. 9 st. 3 tač. b) -/
  expresslyAuthorised : Bool
  /-- the office can take the data itself, so it can do its duty without the records (the converse of tač. c) -/
  canTakeData : Bool
  /-- the applicant expressly consented to this use (data protection law) -/
  consented : Bool

/-- Whose biometric data the document is made with. -/
structure Making where
  usesIdCardData : Bool
  usesTravelDocumentData : Bool
  takesNewData : Bool

def idCardLaw : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o ličnoj karti državljana Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12"
    article := "čl. 25 st. 1" }

def agencyLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 56/08"
    article := article }

def instruction (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Uputstvo o načinu uzimanja biometrijskih podataka u postupku izdavanja putnih isprava"
    gazette := "Službeni glasnik BiH 83/13"
    article := article }

def Within36 (m : Option Nat) : Prop := ∃ n, m = some n ∧ n ≤ 36

/-- Čl. 25 st. 1. It binds the bodies that keep the identity card records, the Agency among them (čl. 22 st. 1), in every use for a
purpose outside the identity card law, and making a travel document is one. Exceptions: the laws that prescribe otherwise. The
clause yields to state laws. -/
def onlyForIdCards : Norm Application Making :=
  { source := idCardLaw
    scope := fun _ => True
    exceptions :=
      [{ source := agencyLaw "čl. 9 st. 3 tač. a", holds := fun s => s.office = .domesticBody },
       { source := agencyLaw "čl. 9 st. 3 tač. b", holds := fun s => s.expresslyAuthorised = true },
       { source := agencyLaw "čl. 9 st. 3 tač. c", holds := fun s => s.canTakeData = false },
       { source :=
          { jurisdiction := .state, rank := .law
            act := "Zakon o zaštiti ličnih podataka"
            gazette := "Službeni glasnik BiH 12/25"
            article := "čl. 11 st. 2 tač. a" }
         holds := fun s => s.consented = true }]
    yields := fun src => src.jurisdiction = .state ∧ src.rank = .law
    deontic := .duty fun _ c => c.usesIdCardData = false }

/-- Čl. 2 st. 2. Condition: an application for either document in the last 36 months. Exception: st. 3. Content: the existing data
are used, those of whichever application falls in the period. -/
def useExisting : Norm Application Making :=
  { source := instruction "čl. 2 st. 2"
    enacted := 20131105
    scope := fun s => Within36 s.monthsSinceIdCard ∨ Within36 s.monthsSinceTravelDocument
    exceptions := [{ source := instruction "čl. 2 st. 3", holds := fun s => s.sentForRetaking = true }]
    deontic := .duty fun s c =>
      (Within36 s.monthsSinceIdCard ∧ c.usesIdCardData = true) ∨
        (Within36 s.monthsSinceTravelDocument ∧ c.usesTravelDocumentData = true) }

/-- The clause of čl. 25 yields to laws, not to a bylaw; the instruction yields to nothing. -/
theorem unsettled : ¬ Settled onlyForIdCards useExisting ∧ ¬ Settled useExisting onlyForIdCards :=
  unsettled_of_rank_ne (by decide) (fun h => absurd h.2 (by decide)) (fun h => h)

/-- They collide wherever both apply and the identity card application is the only one in the period. -/
theorem conflict_with_id_card_only (s : Application) (ha : onlyForIdCards.applies s) (hb : useExisting.applies s)
    (hn : ¬ Within36 s.monthsSinceTravelDocument) : GenuineConflictAt onlyForIdCards useExisting s := by
  refine ⟨⟨ha, hb, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  cases h2 with
  | inl h => exact absurd (Eq.trans (Eq.symm h1) h.2) (by decide)
  | inr h => exact hn h.1

/-- A citizen who applied for an identity card a year ago, whose passport ran out abroad, applies at a consulate able to take
biometric data (travel documents law čl. 15 st. 2). -/
def witness : Application :=
  { office := .consulate, monthsSinceIdCard := some 12, monthsSinceTravelDocument := some 110, sentForRetaking := false
    expresslyAuthorised := false, canTakeData := true, consented := false }

/-- **Čl. 2 st. 2 of the instruction against čl. 25 st. 1 of the identity card law.** In the witness the only data of the last 36
months are those of the identity card. The instruction has the passport made with them; the law keeps them for identity cards, and no
law read opens them to a consulate. -/
theorem conflict : GenuineConflict onlyForIdCards useExisting := by
  refine ⟨witness, conflict_with_id_card_only witness ⟨trivial, ?_⟩ ⟨Or.inl ⟨12, rfl, by decide⟩, ?_⟩ ?_⟩
  · simp [onlyForIdCards, witness]
  · simp [useExisting, witness]
  · intro ⟨n, hn, hle⟩
    cases hn
    exact absurd hle (by decide)

/-! ## Controls -/

/-- Where a travel document was also applied for in the period, its data can be used and both rules kept. -/
theorem no_collision_with_travel_document_data (s : Application) (h : Within36 s.monthsSinceTravelDocument) :
    ¬ Collide onlyForIdCards useExisting s :=
  fun hc => hc.2.2 ⟨false, true, false⟩ ⟨rfl, Or.inr ⟨h, rfl⟩⟩

/-- At an entity or District body the Agency law lets the source body have its own data: outside the finding. -/
theorem no_collision_at_source_body (s : Application) (h : s.office = .domesticBody) :
    ¬ Collide onlyForIdCards useExisting s :=
  not_collide_of_defeated_left ⟨_, .head _, h⟩

end BihLaw.Findings.Bih1885CrossCheck
