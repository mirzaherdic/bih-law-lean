import BihLaw.Defeasible

/-!
# BIH-3559, second formalization (cross-check, MH-2533)

State Krivični zakon čl. 50 st. 1 tač. d) and e): two different lower limits of mitigation for one and the same
lowest measure of the penalty laid down, prison of one year. Written from the articles alone.
-/

namespace BihLaw.Findings.Bih3559CrossCheck

def kz (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article := article }

/-- A sentencing decision on one offence of an adult natural person. Prison is counted in days. -/
structure Case where
  /-- The lowest measure of prison laid down for the offence, in months (`none`: no lowest measure named, tač. f). -/
  lowestPrisonMonths : Option Nat
  /-- Čl. 49 tač. a): 'kad zakon propisuje da se učinilac može blaže kazniti' (e.g. an attempt, čl. 26 st. 2). -/
  lawAllowsMilder : Bool
  /-- Čl. 49 tač. b): 'kad sud utvrdi da postoje osobito olakšavajuće okolnosti …': the court has so found. -/
  courtFoundSpecialMitigation : Bool
  /-- Čl. 51 st. 2: the court is authorised to remit the penalty of this offender. -/
  mayRemit : Bool

/-- Čl. 50 st. 1, opening words: 'Kad postoje uvjeti za ublažavanje kazne iz člana 49. … ovog zakona'. -/
def mitigation (s : Case) : Prop :=
  s.lawAllowsMilder = true ∨ s.courtFoundSpecialMitigation = true

/-- Čl. 51 st. 2: 'Kad je sud ovlašten učinioca krivičnog djela osloboditi od kazne, može mu kaznu ublažiti bez
ograničenja propisanih za ublažavanje kazne'. -/
def remission : Exception Case :=
  { source := kz "čl. 51 st. 2", holds := fun s => s.mayRemit = true }

/-- Čl. 50 st. 1 tač. d): 'sud će ublažiti kaznu u ovim granicama: … ako je za krivično djelo kao najmanja mjera kazne
propisana kazna zatvora od jedne godine, kazna se može ublažiti do tri mjeseca zatvora'. The points are the limits
('granice') of mitigation, so a sentence under three months is forbidden. Three months are at least 89 days. -/
def threeMonths : Norm Case Nat :=
  { source := kz "čl. 50 st. 1 tač. d"
    scope := fun s => mitigation s ∧ s.lowestPrisonMonths = some 12
    exceptions := [remission]
    deontic := .duty fun _ days => 89 ≤ days }

/-- Čl. 50 st. 1 tač. e): 'ako je za krivično djelo kao najmanja mjera kazne propisana kazna zatvora od jedne godine, kazna
se može ublažiti do trideset dana zatvora'. The court may go down to thirty days (also the least prison of čl. 42 st. 1). -/
def thirtyDays : Norm Case Nat :=
  { source := kz "čl. 50 st. 1 tač. e"
    scope := fun s => mitigation s ∧ s.lowestPrisonMonths = some 12
    exceptions := [remission]
    deontic := .permission fun _ days => 30 ≤ days }

/-- An attempt (čl. 26 st. 2, 'može se i blaže kazniti') of an offence with prison of one to ten years; no remission. -/
def witness : Case :=
  { lowestPrisonMonths := some 12, lawAllowsMilder := true, courtFoundSpecialMitigation := false, mayRemit := false }

/-- The court wants to sentence the witness's offender to 45 days of prison: tač. e) allows it, tač. d) forbids it.
Both points have the same condition word for word and stand in one act, so no priority rule orders them. -/
theorem conflict : GenuineConflict thirtyDays threeMonths := by
  refine ⟨witness, ⟨?_, ?_, 45, ?_, ?_⟩, ?_⟩
  · exact ⟨⟨Or.inl rfl, rfl⟩, by simp [thirtyDays, remission, witness]⟩
  · exact ⟨⟨Or.inl rfl, rfl⟩, by simp [threeMonths, remission, witness]⟩
  · show 30 ≤ 45
    decide
  · show ¬ 89 ≤ 45
    decide
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: tač. e) with a lowest measure *below* one year ('do jedne godine'). -/
def thirtyDaysBelowOneYear : Norm Case Nat :=
  { thirtyDays with scope := fun s => mitigation s ∧ ∃ m, s.lowestPrisonMonths = some m ∧ m < 12 }

/-- On that wording the two points share no case and nothing collides: the finding rests on the words 'od jedne godine'
of tač. e). -/
theorem no_conflict_if_below_one_year : ¬ GenuineConflict thirtyDaysBelowOneYear threeMonths := by
  intro ⟨s, ⟨⟨⟨_, m, hm, hlt⟩, _⟩, ⟨⟨_, h12⟩, _⟩, _⟩, _⟩
  rw [hm] at h12
  cases h12
  exact Nat.lt_irrefl _ hlt

end BihLaw.Findings.Bih3559CrossCheck
