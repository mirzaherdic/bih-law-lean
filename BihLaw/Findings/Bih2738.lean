import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2738 (rejected): outdoor event louder than the permitted level at a place and time fixed by the authority (čl. 17 st. 2) vs exceeding the level only after disasters and on building sites (čl. 19)

Decided in MH-1974: no genuine conflict. FBiH Zakon o zaštiti od buke (Službene novine Federacije BiH 110/12).

**The reading taken.** Čl. 17 st. 2 has the authority fix the place and time of outdoor events 'i kada postoji mogućnost prekoračenja dozvoljenog nivoa
buke'. If that lets the event be held above the level, the paragraph names the very thing čl. 19 bans, and a permission that names the ban is its exception
(`docs/method/conflicts.md`, 'A ban on using a power the same act gives'): otherwise these words would allow nothing (`excess_words_empty_otherwise`).
So nothing collides (`not_genuine`). If čl. 17 st. 2 only steers the place and time so that the level is kept, nothing collides either
(`no_collision_if_only_steers`). Both are inferences: čl. 19 says 'samo' and names čl. 12 st. 2, not čl. 17 st. 2.

**The reading not taken.** With the two articles side by side and čl. 17 st. 2 compared whole, also with events that keep the level, the conditions cross
and the conflict is genuine (`conflict_if_side_by_side`). Compared on the events above the level alone, čl. 17 st. 2 is the narrower rule and prevails
(`settled_if_excess_alone`).
-/

namespace BihLaw.Findings.Bih2738

/-- Use of a source of noise. -/
structure Case where
  /-- A public gathering, entertainment, sports or other event in the open (čl. 17 st. 2). -/
  outdoorEvent : Bool
  /-- It is held at the place and in the time the authority fixed by its decision. -/
  withinDecision : Bool
  /-- The source exceeds the highest permitted level. -/
  aboveLevel : Bool
  /-- 'otklanjanja posljedica elementarnih nepogoda i stanja koja bi mogla izazvati veće materijalne štete ili ugroziti zdravlje' (čl. 19). -/
  disasterWork : Bool
  /-- A case of čl. 12 st. 2 (building site). -/
  siteWork : Bool
  deriving Repr

inductive Act where
  | use
  | refrain
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti od buke"
    gazette := "Službene novine Federacije BiH 110/12", article }

/-- čl. 17 st. 2: 'Radi zadovoljavanja potreba za održavanjem javnih skupova i organiziranja zabavnih i sportskih priredbi te drugih aktivnosti na otvorenom
prostoru i kada postoji mogućnost prekoračenja dozvoljenog nivoa buke, nadležni organ svojom odlukom odredit će mjesto održavanja i vrijeme trajanja
navedenih aktivnosti.' Read at its widest: an event that keeps to the decision may be held, also above the level. -/
def event : Norm Case Act :=
  { source := src "čl. 17 st. 2"
    scope := fun s => s.outdoorEvent = true ∧ s.withinDecision = true
    deontic := .permission fun _ a => a = .use }

/-- čl. 19 alone: 'Izvori buke mogu se koristiti i kada prelaze najviši dozvoljeni nivo buke samo u slučaju otklanjanja posljedica elementarnih nepogoda i
stanja koja bi mogla izazvati veće materijalne štete ili ugroziti zdravlje ljudi i njihove okoline, te u slučajevima iz člana 12. stav 2. ovog zakona.' -/
def onlyListed : Norm Case Act :=
  { source := src "čl. 19"
    scope := fun s => s.aboveLevel = true ∧ s.disasterWork = false ∧ s.siteWork = false
    deontic := .duty fun _ a => a = .refrain }

/-- Čl. 17 st. 2 as an exception of čl. 19: it names events that may exceed the level. -/
def eventException : Exception Case :=
  { source := src "čl. 17 st. 2", holds := event.scope }

/-- Čl. 19 read with čl. 17 st. 2. -/
def onlyListedRead : Norm Case Act := { onlyListed with exceptions := [eventException] }

theorem not_genuine : ¬ GenuineConflict event onlyListedRead :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨eventException, List.Mem.head _, h.1.1.1⟩) h

/-- Čl. 19 keeps its use: any other source above the level stays banned. -/
theorem ban_keeps_cases (s : Case) (h : onlyListed.scope s) (he : s.outdoorEvent = false) : onlyListedRead.applies s := by
  refine ⟨h, ?_⟩
  intro e hmem hh
  cases hmem with
  | head => have h1 := hh.1; rw [he] at h1; exact Bool.noConfusion h1
  | tail _ h => cases h

/-- Were čl. 19 to hold for these events too, no event above the level could ever be held (disaster and site work aside): the words 'i kada postoji mogućnost
prekoračenja' would allow nothing. -/
theorem excess_words_empty_otherwise (s : Case) (ha : s.aboveLevel = true) (hd : s.disasterWork = false) (hs : s.siteWork = false) :
    onlyListed.applies s ∧ Deontic.Clash event.deontic onlyListed.deontic s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨ha, hd, hs⟩, .use, rfl, fun h => Act.noConfusion h⟩

/-- Čl. 17 st. 2 as a rule on place and time only, the level being kept. -/
def eventWithinLevel : Norm Case Act :=
  { event with deontic := .permission fun s a => a = .use ∧ s.aboveLevel = false }

theorem no_collision_if_only_steers (s : Case) : ¬ Collide eventWithinLevel onlyListed s := by
  intro ⟨_, hb, _, ha, _⟩
  have h := hb.1.1
  rw [ha.2] at h
  exact Bool.noConfusion h

/-! ## Controls: the articles side by side -/

/-- A concert in a square fixed by the town, within the hours fixed, louder than the level for the zone. -/
def witness : Case :=
  { outdoorEvent := true, withinDecision := true, aboveLevel := true, disasterWork := false, siteWork := false }

theorem collide_side_by_side : Collide event onlyListed witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .use, rfl,
    fun h => Act.noConfusion h⟩

theorem conflict_if_side_by_side : GenuineConflict event onlyListed :=
  ⟨witness, collide_side_by_side,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with aboveLevel := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with outdoorEvent := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 17 st. 2 for the events čl. 19 would ban. -/
def eventAbove : Norm Case Act := { event with scope := fun s => event.scope s ∧ onlyListed.scope s }

theorem settled_if_excess_alone : Settled eventAbove onlyListed :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with outdoorEvent := false }, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2738
