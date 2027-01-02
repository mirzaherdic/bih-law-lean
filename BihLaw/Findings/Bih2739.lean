import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2739: outdoor event with music after 22 h within the time fixed by the authority (čl. 17 st. 2) vs the ban on activities that disturb the night's rest by noise from 22 to 06 (čl. 20 st. 1)

Formalized in MH-1974. FBiH Zakon o zaštiti od buke (Službene novine Federacije BiH 110/12).

Modelling choices.
* Situation: an activity in a settlement, its hour, its noise, and the authority's decision. Conduct: to carry it on or not.
* **Čl. 17 st. 2 is read as a permission** to hold the event at the place and in the time the decision fixes. The paragraph orders the authority to fix
  them 'i kada postoji mogućnost prekoračenja dozvoljenog nivoa buke'; that the event may then be held is inferred. It names no last hour.
* **Čl. 20 st. 1** covers 'radove, odnosno djelatnosti … uključujući i reprodukciju muzike'. An event with amplified music is read as such an activity.
  Čl. 28 writes 'djelatnosti i ostalih aktivnosti', and čl. 17 st. 2 'aktivnosti': the reading that an event is no 'djelatnost' is a control.
* Its exceptions (st. 2 and 3) are `Exception`s. Neither names events.
* **Priority.** One act, no clause on priority. Čl. 17 st. 2 also covers events by day, čl. 20 st. 1 also works and other music: the conditions cross.
  Čl. 17 st. 2 names the level of noise but neither the night nor its rest, so it is not read as an exception of čl. 20 by its words (unlike of čl. 19,
  BIH-2738).
* Left open by the text, as controls: the decision bound by the night's rest, the night events compared alone.
-/

namespace BihLaw.Findings.Bih2739

/-- An activity in a settlement ('u naseljenim mjestima'). -/
structure Case where
  /-- A public gathering, entertainment, sports or other event in the open (čl. 17 st. 2), here with reproduced music. -/
  outdoorEvent : Bool
  /-- It keeps to the place and time the authority fixed by its decision. -/
  withinDecision : Bool
  /-- From 22 to 06 h. -/
  night : Bool
  /-- 'zbog prekomjerne buke … ometaju noćni mir i odmor': the noise is excessive and disturbs the rest. -/
  disturbs : Bool
  /-- Work of čl. 20 st. 2 (disasters and dangers). -/
  disasterWork : Bool
  /-- A process of čl. 20 st. 3 that must run without a break or only at night, its noise not preventable. -/
  continuousProcess : Bool
  deriving Repr

inductive Act where
  | carryOn
  | refrain
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti od buke"
    gazette := "Službene novine Federacije BiH 110/12", article }

/-- čl. 17 st. 2: 'Radi zadovoljavanja potreba za održavanjem javnih skupova i organiziranja zabavnih i sportskih priredbi te drugih aktivnosti na otvorenom
prostoru i kada postoji mogućnost prekoračenja dozvoljenog nivoa buke, nadležni organ svojom odlukom odredit će mjesto održavanja i vrijeme trajanja
navedenih aktivnosti.'

Conditions encoded: an event in the open, held within the decision. Allowed: to hold it. -/
def event : Norm Case Act :=
  { source := src "čl. 17 st. 2"
    scope := fun s => s.outdoorEvent = true ∧ s.withinDecision = true
    deontic := .permission fun _ a => a = .carryOn }

/-- čl. 20 st. 2: 'Zabrana iz stava 1. ovog člana ne odnosi se na obavljanje radova na uklanjanju posljedica elementarnih nepogoda i stanja …' -/
def disasterException : Exception Case :=
  { source := src "čl. 20 st. 2", holds := fun s => s.disasterWork = true }

/-- čl. 20 st. 3: 'Zabrana iz stava 1. ovog člana ne odnosi se i na radove i djelatnosti koje se po prirodi svog tehnološkog procesa moraju obavljati
neprekidno …' -/
def processException : Exception Case :=
  { source := src "čl. 20 st. 3", holds := fun s => s.continuousProcess = true }

/-- čl. 20 st. 1: 'Zabranjeno je obavljati radove, odnosno djelatnosti koje zbog prekomjerne buke, uključujući i reprodukciju muzike, ometaju noćni mir i
odmor u naseljenim mjestima u vremenu od 22 do 06 sati idućeg dana.'

Conditions encoded: night, and noise that disturbs its rest, in a settlement (the situation type). -/
def nightBan : Norm Case Act :=
  { source := src "čl. 20 st. 1"
    scope := fun s => s.night = true ∧ s.disturbs = true
    exceptions := [disasterException, processException]
    deontic := .duty fun _ a => a = .refrain }

/-- A municipality fixes 20 to 01 h for a summer festival in the town centre. At midnight its amplified music, louder than the night level, keeps the
neighbours awake. -/
def witness : Case :=
  { outdoorEvent := true, withinDecision := true, night := true, disturbs := true, disasterWork := false, continuousProcess := false }

theorem witness_banned : nightBan.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e hmem h
  cases hmem with
  | head => exact Bool.noConfusion h
  | tail _ hmem =>
    cases hmem with
    | head => exact Bool.noConfusion h
    | tail _ h => cases h

theorem collide : Collide event nightBan witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, witness_banned, .carryOn, rfl, fun h => Act.noConfusion h⟩

/-- The witness in words: a festival runs until 01 h as the authority decided, and its music keeps the neighbours awake. Čl. 17 st. 2 has it held, čl. 20
st. 1 forbids it. One act, crossing conditions (a day event; loud works at night), no clause on priority. -/
theorem conflict : GenuineConflict event nightBan :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with night := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with outdoorEvent := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The authority's power bound by čl. 20: its decision lets nobody disturb the night's rest. -/
def eventBound : Norm Case Act :=
  { event with deontic := .permission fun s a => a = .carryOn ∧ ¬ nightBan.applies s }

/-- Reading not taken (main objection): nothing collides. -/
theorem no_collision_if_decision_bound (s : Case) : ¬ Collide eventBound nightBan s :=
  fun ⟨_, hb, _, ha, _⟩ => ha.2 hb

/-- The night events of čl. 17 st. 2 that disturb the rest, taken alone. -/
def eventAtNight : Norm Case Act := { event with scope := fun s => event.scope s ∧ nightBan.scope s }

/-- Reading not taken: then čl. 17 st. 2 is the special rule and the event may go on. -/
theorem settled_if_night_events_alone : Settled eventAtNight nightBan :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with outdoorEvent := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 20 st. 1 if an event were no 'djelatnost'. -/
def nightBanWorks : Norm Case Act := { nightBan with scope := fun s => nightBan.scope s ∧ s.outdoorEvent = false }

theorem no_collision_if_event_is_no_activity (s : Case) : ¬ Collide event nightBanWorks s := by
  intro ⟨ha, hb, _⟩
  have h := ha.1.1
  rw [hb.1.2] at h
  exact Bool.noConfusion h

end BihLaw.Findings.Bih2739
