import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2530: daily rest in the ŽZH interior ministry: may be shortened below 12 hours (collective agreement čl. 13 st. 3) vs at least 12 hours, which cannot be denied (ŽZH and FBiH Zakon o radu čl. 45 st. 1, 46 st. 3)

Formalized in MH-2669.

Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke (Narodne novine ŽZH 20/24; "KU"):
* čl. 13 st. 3: 'Između dva radna dana u pravilu, djelatnik ima pravo na dnevni odmor u trajanju od 12 sati neprekidno. Iznimno, ustrojbene jedinice ovo vrijeme
  mogu skratiti ako im to omogućuje bolju efikasnost u radu uz suglasnost Sindikata. Navedena promjena se mora odnositi na sve djelatnike koji rade u turnusu ili
  smjenama u toj ustrojbenoj jedinici.'
* čl. 1: it covers the ministry's police officers, civil servants and employees (namještenici).
* čl. 3 st. 3: 'Ugovorom ili drugim pojedinačnim aktima, primjenjuje se za uposlenika najpovoljnije pravo.'

Zakon o radu of the canton (Narodne novine ŽZH 11/17, 23/25; "ZR"):
* čl. 45 st. 1: 'Radnik ima pravo na odmor između dva uzastopna radna dana (dnevni odmor) u trajanju od najmanje 12 sati neprekidno.'
* čl. 45 st. 2: 'Za vrijeme rada na sezonskim poslovima, radnik ima pravo na dnevni odmor u trajanju od najmanje 10 sati neprekidno, a za maloljetne radnike u trajanju od
  najmanje 12 sati neprekidno.'
* čl. 46 st. 3: 'Radniku se ne može uskratiti pravo na odmor tijekom rada, dnevni odmor i tjedni odmor.'
* čl. 19 st. 1: 'Kolektivnim ugovorom, pravilnikom o radu ili ugovorom o radu ne mogu se utvrditi nepovoljnija prava od prava utvrđenih ovim Zakonom.'
* čl. 1: it applies 'ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno'.

FBiH Zakon o radu (Službene novine Federacije BiH 26/16 and later): čl. 45, 46 st. 3, 19 st. 1 and 1 say the same.

**How the canton's law reaches the ministry's staff.** Its čl. 6 defines the 'radnik' by an employment contract, which these persons do not have; the laws on their status send to it:
police officers (Zakon o policijskim službenicima čl. 97), civil servants (Zakon o državnim službenicima čl. 54: 'Na državnog službenika primjenjuju se Zakon o radu, ostali zakoni i
kolektivni ugovori …, osim ako ovim Zakonom nije drugačije utvrđeno'), employees (Zakon o namještenicima čl. 2: 'primjenjuju se županijski propisi o radu i kolektivni ugovori'). None
of the three laws has a rule on daily rest.

**The federal law** is reached through 'ostali zakoni' of the first two only; čl. 2 of the law on employees names the cantonal rules alone. So the witness is a civil servant, whom both reach.

**One open term**: 'bolju efikasnost u radu', which the unit and the union judge.

**Priority.** An agreement stands below the law (ZR čl. 140 st. 1: 'sukladno zakonu i drugim propisima'), so the law is applied (`law_prevails`), which does not settle the pair: the agreement's rule
is unlawful where it collides. Čl. 19 of the law forbids such a rule and names the better right as the one to apply; it is no permission for the agreement. The agreement's own clause on the most
favourable right stands in the lower act and does not settle a clash with a law (`docs/method/conflicts.md`, "A collective agreement against a law"); the other reading is
`settled_if_favourable_clause_yields`.
-/

namespace BihLaw.Findings.Bih2530

open BihLaw

/-- The three groups KU čl. 1 covers. -/
inductive Group where
  | policeOfficer
  | civilServant
  | employee
  deriving Repr, DecidableEq

/-- An organisational unit of the ministry sets the time between the end of work on one working day and its start on the next, for one member of its staff. The unit sets it: a worker's own wish to
start earlier is not modelled, since KU asks only for the union's consent. -/
structure Case where
  group : Group
  /-- the two working days follow one another ('dva uzastopna radna dana') -/
  consecutiveDays : Bool
  /-- 'rade u turnusu ili smjenama' -/
  turnsOrShifts : Bool
  /-- 'uz suglasnost Sindikata' -/
  unionConsent : Bool
  /-- 'na sezonskim poslovima' (čl. 45 st. 2 of both labour laws) -/
  seasonalWork : Bool
  /-- a police officer ordered to work 'po izvanrednom rasporedu' or otherwise in special conditions 'prijeko potrebni za izvršenje zadataka' (Zakon o policijskim službenicima čl. 99) -/
  specialConditions : Bool
  deriving Repr

/-- The rest the unit sets. -/
structure Rest where
  /-- minutes of uninterrupted rest -/
  minutes : Nat
  /-- the same change holds for all who work in turns or shifts in the unit -/
  sameForAll : Bool
  deriving Repr

/-- Twelve hours. -/
def twelveHours : Nat := 12 * 60

def agreementAct : String := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := agreementAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24", article }

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article := "čl. 45 st. 1, 46 st. 3" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24", article := "čl. 45 st. 1, 46 st. 3" }

/-- KU čl. 13 st. 3: 'ako im to omogućuje bolju efikasnost u radu'. -/
def betterEfficiency : OpenTerm Case :=
  { term := "ako im to omogućuje bolju efikasnost u radu"
    source := agreementSource "čl. 13 st. 3"
    decidedBy := "the ministry's organisational unit, with the union's consent"
    why := "the agreement gives no measure of better efficiency" }

/-- KU čl. 13 st. 3, second and third sentence (quoted above): the unit may set less than twelve hours.

Conditions: work in turns or shifts, the union's consent, better efficiency (open). The change must hold for all who work so in the unit: part of what is allowed. 'Između dva radna dana' takes in
consecutive and other days. -/
def agreement : Norm Case Rest :=
  { source := agreementSource "čl. 13 st. 3"
    enacted := 20240911
    scope := fun s => s.turnsOrShifts = true ∧ s.unionConsent = true ∧ betterEfficiency.Holds s
    deontic := .permission fun _ c => c.minutes < twelveHours ∧ c.sameForAll = true }

/-- ZR čl. 45 st. 1 with čl. 46 st. 3 (quoted above): at least twelve hours, which the employer cannot deny.

Conditions: two consecutive working days; not seasonal work, which has its own shorter rest (čl. 45 st. 2). Exception: a police officer in special conditions (Zakon o policijskim službenicima čl. 97,
99), read in favour of no conflict: čl. 99 does not say that it shortens the rest. `yields`: čl. 1, 'ako drugim zakonom … nije drukčije određeno'; an agreement is no law. -/
def cantonLaw : Norm Case Rest :=
  { source := cantonSource
    enacted := 20170811
    scope := fun s => s.consecutiveDays = true ∧ s.seasonalWork = false
    exceptions := [{ source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
                                 act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke",
                                 gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25",
                                 article := "čl. 97, 99" },
                     holds := fun s => s.group = .policeOfficer ∧ s.specialConditions = true }]
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun _ c => twelveHours ≤ c.minutes }

/-- FBiH Zakon o radu čl. 45 st. 1 with čl. 46 st. 3: the same rule, for the groups whose law sends to 'ostali zakoni' on employment (not the employees: see the header). -/
def federalLaw : Norm Case Rest :=
  { cantonLaw with
    source := federalSource
    enacted := 20160414
    scope := fun s => s.consecutiveDays = true ∧ s.seasonalWork = false ∧ s.group ≠ .employee }

/-- A civil servant of the ministry who works in shifts: the late shift ends at 22, the next one begins at 8 on the following day; the union has agreed. -/
def witness : Case :=
  { group := .civilServant, consecutiveDays := true, turnsOrShifts := true, unionConsent := true, seasonalWork := false, specialConditions := false }

/-- Ten hours, for all who work in shifts in the unit. -/
def tenHours : Rest := { minutes := 600, sameForAll := true }

/-- The two collide for every group, in every case of shift work on consecutive days under the agreement's conditions, seasonal work and a police officer's special conditions aside. -/
theorem collide_of_conditions (s : Case) (hd : s.consecutiveDays = true) (ht : s.turnsOrShifts = true) (hu : s.unionConsent = true)
    (hs : s.seasonalWork = false) (hp : ¬ (s.group = .policeOfficer ∧ s.specialConditions = true)) (he : Determined [betterEfficiency] s) :
    Collide agreement cantonLaw s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨ht, hu, he betterEfficiency (by simp)⟩, ⟨⟨hd, hs⟩, ?_⟩, tenHours, ⟨by decide, rfl⟩, ?_⟩
  · intro e he' hh
    have e' := List.mem_singleton.1 he'
    subst e'
    exact hp hh
  · show ¬ (12 * 60 ≤ 600)
    decide

theorem canton_unsettled : ¬ Settled agreement cantonLaw ∧ ¬ Settled cantonLaw agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => absurd h.1 (by decide))

/-- A civil servant of the ministry in shifts, with ten hours between the end of one shift and the start of the next: **if** the shorter rest makes work more efficient, the agreement allows the unit to
set it, and the canton's Zakon o radu demands twelve hours. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict (h : Determined [betterEfficiency] witness) : GenuineConflict agreement cantonLaw :=
  ⟨witness, collide_of_conditions witness rfl rfl rfl rfl (by decide) h, canton_unsettled⟩

/-- The same case against the federal law. -/
theorem conflict_federal (h : Determined [betterEfficiency] witness) : GenuineConflict agreement federalLaw := by
  have hc := collide_of_conditions witness rfl rfl rfl rfl (by decide) h
  exact ⟨witness, ⟨hc.1, ⟨⟨rfl, rfl, by decide⟩, hc.2.1.2⟩, hc.2.2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => absurd h.1 (by decide))⟩

/-- *Lex superior*: the norm to apply is the law's. -/
theorem law_prevails (h : Determined [betterEfficiency] witness) : Prevails cantonLaw agreement witness := by
  have hc := collide_of_conditions witness rfl rfl rfl rfl (by decide) h
  exact (superior_beats_posterior (a := cantonLaw) (b := agreement) rfl (by decide) (fun h => absurd h.1 (by decide)) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- In seasonal work čl. 45 st. 1 does not govern, and nothing collides with it. -/
theorem no_collision_in_seasonal_work (s : Case) (h : s.seasonalWork = true) : ¬ Collide agreement cantonLaw s := by
  intro hc
  have h' : s.seasonalWork = false := hc.2.1.1.2
  rw [h] at h'
  cases h'

/-- A police officer in special conditions, on the reading that čl. 99 of the police officials law shortens the rest. -/
theorem no_collision_in_special_conditions (s : Case) (h : s.group = .policeOfficer ∧ s.specialConditions = true) : ¬ Collide agreement cantonLaw s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Without better efficiency the agreement allows nothing. -/
theorem no_collision_without_efficiency (s : Case) (h : ¬ betterEfficiency.Holds s) : ¬ Collide agreement cantonLaw s :=
  fun hc => h hc.1.1.2.2

/-- The agreement read so that a rest longer than twelve hours may be shortened, down to twelve. The text does not say this: 'ovo vrijeme' is the 'dnevni odmor u trajanju od 12 sati'. -/
def agreementDownToTwelve : Norm Case Rest :=
  { agreement with deontic := .permission fun _ c => twelveHours ≤ c.minutes ∧ c.sameForAll = true }

/-- On that reading nothing collides. -/
theorem compatible_if_down_to_twelve (s : Case) : ¬ Collide agreementDownToTwelve cantonLaw s :=
  fun ⟨_, _, _, ha, hn⟩ => hn ha.1

/-- The agreement with its clause on the most favourable right (čl. 3 st. 3) read as giving way to a law that gives more. -/
def agreementYielding : Norm Case Rest :=
  { agreement with yields := fun src => src.rank = .law }

/-- On that reading the pair is settled for the law. Not taken: the clause stands in the lower act and speaks of contracts and individual acts. -/
theorem settled_if_favourable_clause_yields : Settled cantonLaw agreementYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  have hr : ¬ SameRank agreementYielding cantonLaw := show ¬ (Rank.bylaw = Rank.law) by decide
  intro β hp
  cases β with
  | specialis => exact hr hp.2.1
  | posterior => exact hr hp.2.1
  | express => exact hp.elim (fun h => absurd h.1 (by decide)) (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h

end BihLaw.Findings.Bih2530
