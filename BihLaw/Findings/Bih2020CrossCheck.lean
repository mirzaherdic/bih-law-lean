import BihLaw.Defeasible

/-!
# BIH-2020, cross-check (MH-1785)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

An employer starts work in a newly built hall whose process makes noise or dust. The rulebook has the inspection for
harmful agents made after the start; the law lets the hall be used only with the record of that inspection.
Time is counted in hours.
-/

namespace BihLaw.Findings.Bih2020CrossCheck

/-- Effects that make a room subject to the inspection (rulebook čl. 16 tač. 1 to 5). -/
structure Effects where
  microclimate : Bool
  noiseVibrationRadiation : Bool
  lightingNeeded : Bool
  gasesDustFumes : Bool
  harmfulOrganisms : Bool

/-- A room, and the work process the employer starts in it. -/
structure Room where
  /-- 'radna' or 'pomoćna prostorija' of an 'objekat namijenjen za rad' -/
  workOrAuxiliary : Bool
  /-- 'novoizgrađena' -/
  newlyBuilt : Bool
  effects : Effects
  /-- the hour the work process starts ('početak radnog procesa') -/
  start : Nat
  /-- hours after the start until 'nastanu uvjeti zbog kojih je ispitivanje obavezno' -/
  conditionsAfter : Nat

/-- What the employer does: the hours at which the room is used for the process, and those at which an inspection for
harmful agents is made that ends in a favourable record. -/
structure Conduct where
  uses : Nat → Prop
  inspected : Nat → Prop

def lawArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
    gazette := "Službene novine Federacije BiH 79/20", article }

def rulebookArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu, postupku i rokovima vršenja periodičnih pregleda i ispitivanja iz oblasti zaštite na radu",
    gazette := "Službene novine Federacije BiH 23/21", article }

/-- Rulebook čl. 16: 'Periodičnim pregledima i ispitivanjima iz člana 14. ovog pravilnika podliježu radne i pomoćne
prostorije u kojima' one of the five effects occurs. -/
def Subject (s : Room) : Prop :=
  s.workOrAuxiliary = true ∧
    (s.effects.microclimate = true ∨ s.effects.noiseVibrationRadiation = true ∨ s.effects.lightingNeeded = true ∨
      s.effects.gasesDustFumes = true ∨ s.effects.harmfulOrganisms = true)

/-- Six months, at their longest (184 days). -/
def sixMonths : Nat := 184 * 24

/-- Rulebook čl. 17 st. 2: the inspections 'u novoizgrađenim radnim i pomoćnim prostorijama vrše se odmah nakon početka
radnog procesa i kada nastanu uvjeti zbog kojih je ispitivanje obavezno, a najdalje u roku od šest mjeseci od dana početka
radnog procesa'. The process runs from the start; an inspection is made within the time limit, and none before the
start or before the conditions exist. 'Odmah' is left out: it only makes the duty stricter. -/
def inspectAfterStart : Norm Room Conduct :=
  { source := rulebookArt "čl. 17 st. 2"
    enacted := 20210325
    scope := fun s => s.newlyBuilt = true ∧ Subject s
    deontic := .duty fun s c =>
      c.uses s.start ∧
      (∃ t, c.inspected t ∧ t ≤ s.start + sixMonths) ∧
      ∀ t, c.inspected t → s.start < t ∧ s.start + s.conditionsAfter ≤ t }

/-- Law čl. 14 st. 3: 'Sredstva za rad, koja podliježu obavezi periodičnih pregleda i ispitivanja iz oblasti zaštite na
radu, mogu se upotrebljavati samo ako posjeduju zapisnik, odnosno ispravu iz člana 67. stav (1) ovog zakona'.

Work rooms are 'sredstva za rad': 'objekti namijenjeni za rad sa pripadajućim prostorijama …, te pomoćnim prostorijama'
(čl. 3 st. 1 tač. e). The inspection for harmful agents is one of those of čl. 64 st. 1 (tač. a), all of which čl. 67 st. 1
means; its record says whether 'pregledana sredstva za rad' comply (čl. 67 st. 2), which for this inspection are the
rooms ('pregledane radne i pomoćne prostorije', rulebook čl. 23 st. 2 tač. 20, čl. 24). At every hour of use an earlier
inspection must have given the record. -/
def useOnlyWithRecord : Norm Room Conduct :=
  { source := lawArt "čl. 14 st. 3"
    enacted := 20201107
    scope := Subject
    deontic := .duty fun _ c => ∀ t, c.uses t → ∃ d, d < t ∧ c.inspected d }

/-- A new carpentry hall: machines make noise and dust from the first hour. -/
def carpentryHall : Room :=
  { workOrAuxiliary := true, newlyBuilt := true, effects := ⟨false, true, true, true, false⟩,
    start := 100, conditionsAfter := 0 }

/-- In every new room the two duties clash: at the start the law asks for a record that, under the rulebook, only an
inspection after the start can give. -/
theorem clash (s : Room) : Deontic.Clash inspectAfterStart.deontic useOnlyWithRecord.deontic s := by
  rintro c ⟨⟨hu, _, hafter⟩, hrec⟩
  obtain ⟨d, hd, hi⟩ := hrec _ hu
  exact Nat.lt_asymm hd (hafter d hi).1

/-- The hall falls under both articles; a bylaw against the law it executes is not settled. -/
theorem conflict : GenuineConflict inspectAfterStart useOnlyWithRecord := by
  have hs : Subject carpentryHall := ⟨rfl, .inr (.inl rfl)⟩
  exact ⟨carpentryHall, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, hs⟩, Norm.applies_of_no_exceptions rfl hs, clash _⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- An additional inspection before the start is no way out. Rulebook čl. 18 st. 1: the inspections are made 'u uvjetima
kada rade svi tehnološki kapaciteti'. If every inspection is made while the room is in use, the law never lets the first
use happen, whatever čl. 17 says. -/
theorem no_first_use (c : Conduct) (hrun : ∀ t, c.inspected t → c.uses t)
    (hlaw : ∀ t, c.uses t → ∃ d, d < t ∧ c.inspected d) : ∀ t, ¬ c.uses t := by
  intro t
  induction t using Nat.strongRecOn with
  | ind t ih =>
    intro hu
    obtain ⟨d, hd, hi⟩ := hlaw t hu
    exact ih d hd (hrun d hi)

/-- The narrower reading: the room becomes subject to the inspection only once the conditions of čl. 16 exist, so the law
asks for the record only after that hour. -/
def recordOnceConditionsExist (s : Room) (c : Conduct) : Prop :=
  ∀ t, s.start + s.conditionsAfter < t → c.uses t → ∃ d, d < t ∧ c.inspected d

/-- It leaves the clash for the hours between the conditions and the inspection, which the rulebook lets last up to six
months: work that goes on in an hour before the inspection breaks the law. -/
theorem clash_in_the_interval (s : Room) (c : Conduct) (t : Nat) (hafter : s.start + s.conditionsAfter < t)
    (hu : c.uses t) (hnone : ∀ d, c.inspected d → t ≤ d) : ¬ recordOnceConditionsExist s c := by
  intro h
  obtain ⟨d, hd, hi⟩ := h t hafter hu
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hd (hnone d hi))

/-- With an inspection before the start, as the rulebook orders for machines (čl. 7 st. 1, 'prije puštanja u rad'), the law
could be met. -/
theorem inspection_before_start_possible :
    ∃ c : Conduct, c.uses 100 ∧ ∀ t, c.uses t → ∃ d, d < t ∧ c.inspected d :=
  ⟨⟨fun t => 100 ≤ t, fun t => t = 90⟩, Nat.le_refl _, fun _ h => ⟨90, Nat.lt_of_lt_of_le (by decide) h, rfl⟩⟩

end BihLaw.Findings.Bih2020CrossCheck
