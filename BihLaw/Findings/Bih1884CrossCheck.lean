import BihLaw.Defeasible

/-!
# BIH-1884, second formalization (MH-1713): biometric data within 36 months of an earlier application

Written without sight of the first module. Texts read in `corpus/`: Zakon o putnim ispravama BiH čl. 8a, 16–19c, 29;
Uputstvo 83/13 (whole); Zakon o Agenciji čl. 8, 9, 23.

* **Law**, čl. 19c st. 1: "Uz zahtjev za izdavanje elektronske putne isprave podnosilac zahtjeva … dužno je dati lične biometrijske
  podatke (slika, otisak dva prsta i potpis) radi autentifikacije …"
* **Instruction**, čl. 2 st. 2: "Ukoliko je podnosilac zahtjeva za putnu ispravu u proteklih 36 mjeseci od dana podnošenja istog
  podnio zahtjev za putnu ispravu ili ličnu kartu Bosne i Hercegovine ne treba ponovo akvizirati biometrijske podatke, već se koriste
  postojeći."

**The duty goes with each application.** 'Uz zahtjev' ties the data to the application being made, as čl. 19 st. 1 ties the other
enclosures. The law's exceptions are the child, the medical reasons and the signature that cannot be given; an earlier
application is not among them. Čl. 19c st. 5 leaves the Agency 'detaljnije načine uzimanja', not whether data are given.

**The reading not adopted** is that data given with an earlier application, still held, are data 'given'. There the two texts
agree: `no_collision_if_earlier_data_count`.
-/

namespace BihLaw.Findings.Bih1884CrossCheck

/-- An application for a travel document. -/
structure Application where
  /-- the document is electronic -/
  electronic : Bool
  age : Nat
  /-- months since the last application for a travel document or an identity card of BiH, if there was one -/
  monthsSinceLast : Option Nat
  /-- the clerk saw a significant or lasting change and sent the applicant to have the data taken again (instruction čl. 2 st. 3) -/
  sentForRetaking : Bool
  /-- no medical reason prevents taking prints (law čl. 19c st. 2, 29 st. 4) -/
  printsPossible : Bool
  /-- literate, and nothing else prevents signing (law čl. 19c st. 3) -/
  canSign : Bool

/-- What the applicant gives with this application. -/
structure Giving where
  photograph : Bool
  twoFingerprints : Bool
  signature : Bool

def lawSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o putnim ispravama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13"
    article := "čl. 19c st. 1" }

def instruction (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Uputstvo o načinu uzimanja biometrijskih podataka u postupku izdavanja putnih isprava"
    gazette := "Službeni glasnik BiH 83/13"
    article := article }

/-- What čl. 19c asks for: always the photograph; prints from twelve years on (st. 4) where medicine allows (st. 2); a signature from
twelve years on where it can be given (st. 3). -/
def Complete (s : Application) (c : Giving) : Prop :=
  c.photograph = true ∧ (12 ≤ s.age → s.printsPossible = true → c.twoFingerprints = true) ∧
    (12 ≤ s.age → s.canSign = true → c.signature = true)

/-- Čl. 19c st. 1. Condition: an application for an electronic travel document. St. 2 to 4 take single items out, not the duty. -/
def giveWithApplication : Norm Application Giving :=
  { source := lawSource
    scope := fun s => s.electronic = true
    deontic := .duty Complete }

/-- Čl. 2 st. 2. Condition: an application for a travel document or an identity card in the last 36 months. Exception: st. 3.
It allows applying without giving any of the data ('ne treba ponovo akvizirati'). -/
def notAgain : Norm Application Giving :=
  { source := instruction "čl. 2 st. 2"
    enacted := 20131105
    scope := fun s => ∃ m, s.monthsSinceLast = some m ∧ m ≤ 36
    exceptions := [{ source := instruction "čl. 2 st. 3", holds := fun s => s.sentForRetaking = true }]
    deontic := .permission fun _ c => c = ⟨false, false, false⟩ }

/-- A bylaw against its law, and neither text gives way. -/
theorem unsettled : ¬ Settled notAgain giveWithApplication ∧ ¬ Settled giveWithApplication notAgain :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- They collide wherever both apply, for a child too: the photograph is always due. -/
theorem conflict_everywhere (s : Application) (ha : notAgain.applies s) (hb : giveWithApplication.applies s) :
    GenuineConflictAt notAgain giveWithApplication s :=
  ⟨⟨ha, hb, ⟨false, false, false⟩, rfl, fun h => by cases h.1⟩, unsettled⟩

/-- An adult who applied for an identity card a year ago and now applies for a passport. -/
def witness : Application :=
  { electronic := true, age := 35, monthsSinceLast := some 12, sentForRetaking := false, printsPossible := true, canSign := true }

/-- **Čl. 2 st. 2 of the instruction against čl. 19c st. 1 of the law.** The witness applies for an electronic passport, so the law
has them give photograph, two prints and signature with the application. They applied for an identity card twelve months ago, so the
instruction lets them give none. -/
theorem conflict : GenuineConflict notAgain giveWithApplication := by
  refine ⟨witness, conflict_everywhere witness ⟨⟨12, rfl, by decide⟩, ?_⟩ (Norm.applies_of_no_exceptions rfl rfl)⟩
  simp [notAgain, witness]

/-! ## Controls -/

/-- After 36 months the instruction exempts nobody. -/
theorem no_collision_after_36_months (s : Application) (h : ∀ m, s.monthsSinceLast = some m → 36 < m) :
    ¬ Collide notAgain giveWithApplication s := by
  intro hc
  obtain ⟨m, hm, hle⟩ := hc.1.1
  exact absurd hle (Nat.not_le.2 (h m hm))

/-- The reading not adopted: data of an application in the last 36 months count as given. -/
theorem no_collision_if_earlier_data_count (s : Application) :
    ¬ Collide notAgain
      { giveWithApplication with
        deontic := .duty fun s c => (∃ m, s.monthsSinceLast = some m ∧ m ≤ 36) ∨ Complete s c } s := by
  intro ⟨ha, _, _, _, hn⟩
  exact hn (Or.inl ha.1)

end BihLaw.Findings.Bih1884CrossCheck
