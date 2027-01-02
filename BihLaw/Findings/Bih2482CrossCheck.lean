import BihLaw.Defeasible

/-!
# BIH-2482, cross-check (MH-2289)

Second formalization, made from the claim and the articles alone. When a civil service post in an
institution of BiH may be advertised again after its advertisement was annulled.
-/

namespace BihLaw.Findings.Bih2482CrossCheck

/-- A post of a civil servant in an institution. Days are numbered from a fixed day on. -/
structure Post where
  /-- 'upražnjeno mjesto' -/
  vacant : Bool
  /-- it can be filled by an internal or external transfer (čl. 19 st. 1, 2) -/
  transferPossible : Bool
  /-- an advertisement of this post was published and then annulled by the Agency (čl. 21a) -/
  annulled : Bool
  /-- the day that advertisement was published; without meaning when `annulled` is false -/
  published : Nat
  /-- the day it was annulled; likewise -/
  annulledOn : Nat

/-- What the responsible person of the institution does: has the post advertised on a day, or not. -/
inductive Step where
  | advertise (day : Nat)
  | wait

/-- 'jedna godina', in days; no result here turns on a leap year. -/
def year : Nat := 365

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24"
    article := article }

/-- Čl. 21a, second limb: 'pri čemu se ista radna mjesta ne mogu ponovo oglašavati u periodu od jedne
godine od dana objavljivanja oglasa'. -/
def openUnder21a (s : Post) (day : Nat) : Prop :=
  s.annulled = true → s.annulledOn ≤ day ∧ s.published + year ≤ day

/-- Čl. 19 st. 3: 'Ako ovakav eksterni premještaj nije moguć, upražnjeno mjesto oglašava se putem
javnog konkursa', within the only time limit čl. 21a sets. Conditions: a vacant post, no transfer. -/
def mayAdvertise : Norm Post Step :=
  { source := law "čl. 19 st. 3, čl. 21a"
    scope := fun s => s.vacant = true ∧ s.transferPossible = false
    deontic := .permission fun s c => ∃ d, c = .advertise d ∧ openUnder21a s d }

/-- Čl. 63a st. 9 tač. a: fined is the responsible person who 'pokuša isto radno mjesto ponovo
oglasiti prije isteka roka od jedne godine od dana poništenja (član 28. stav 8.)'. Condition: the
advertisement of the post was annulled. The article in brackets is today about the oath; čl. 21a
governs the annulment. -/
def noAdvertising : Norm Post Step :=
  { source := law "čl. 63a st. 9 tač. a"
    scope := fun s => s.annulled = true
    deontic := .duty fun s c => ∀ d, c = .advertise d → s.annulledOn + year ≤ d }

/-- Published on day 0, annulled on day 100; the post is still vacant and no transfer is possible. -/
def witness : Post :=
  { vacant := true, transferPossible := false, annulled := true, published := 0, annulledOn := 100 }

/-- On day 400 more than a year has passed since publication, 300 days since the annulment. Čl. 19
st. 3 with čl. 21a lets the post be advertised; čl. 63a st. 9 tač. a fines it. The conditions cross:
a post never advertised falls only under the first, an annulled one open to transfer only under the
second. -/
theorem conflict : GenuineConflict mayAdvertise noAdvertising := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl rfl
  · refine ⟨.advertise 400, ⟨400, rfl, fun _ => ⟨by decide, by decide⟩⟩, ?_⟩
    intro h
    exact absurd (h 400 rfl) (by decide)
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ => id) (fun _ => id)
      (fun _ => id) (fun _ => id)
    · exact not_moreSpecific_of (t := { witness with annulled := false }) ⟨rfl, rfl⟩
        (fun h => Bool.noConfusion h)
    · exact not_moreSpecific_of (t := { witness with transferPossible := true }) rfl
        (fun h => Bool.noConfusion h.2)

/-- The days on which the two differ: from a year after publication to a year after the annulment. -/
theorem gap_iff (s : Post) (h : s.annulled = true) (d : Nat) :
    (openUnder21a s d ∧ ¬ s.annulledOn + year ≤ d) ↔
      s.annulledOn ≤ d ∧ s.published + year ≤ d ∧ d < s.annulledOn + year := by
  unfold openUnder21a
  constructor
  · intro ⟨h1, h2⟩; have := h1 h; omega
  · intro h1; exact ⟨fun _ => by omega, by omega⟩

/-! ## Controls: readings not taken -/

/-- Čl. 21a alone, as the ban it is worded as ('ne mogu'). -/
def ban21a : Norm Post Step :=
  { source := law "čl. 21a"
    scope := fun s => s.annulled = true
    deontic := .duty fun s c => ∀ d, c = .advertise d → s.published + year ≤ d }

/-- Two bans with different ends are two floors: waiting keeps both. So the conflict rests on čl. 19
st. 3, or on reading čl. 21a as freeing the post when its year ends. -/
theorem no_conflict_between_the_bans : ¬ GenuineConflict ban21a noAdvertising := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h .wait ⟨fun _ e => Step.noConfusion e, fun _ e => Step.noConfusion e⟩

/-- If the time in čl. 63a is one more limit on the power of čl. 19 st. 3, an exception of it. -/
def mayAdvertiseWithin63a : Norm Post Step :=
  { mayAdvertise with
    deontic := .permission fun s c => ∃ d, c = .advertise d ∧ openUnder21a s d ∧
      (s.annulled = true → s.annulledOn + year ≤ d) }

theorem no_conflict_if_limit : ¬ GenuineConflict mayAdvertiseWithin63a noAdvertising := by
  intro ⟨_, ⟨_, hb, h⟩, _⟩
  obtain ⟨c, ⟨d, hc, _, hl⟩, hn⟩ := h
  apply hn
  intro d' hd'
  rw [hc] at hd'
  cases hd'
  exact hl hb.1

/-- If čl. 63a only punishes the breach of the ban in čl. 21a, whatever day it counts from. -/
def punishesBreachOf21a : Norm Post Step :=
  { noAdvertising with
    deontic := .duty fun s c => ∀ d, c = .advertise d → openUnder21a s d }

theorem no_conflict_if_penalty_only : ¬ GenuineConflict mayAdvertise punishesBreachOf21a := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  obtain ⟨c, ⟨d, hc, ho⟩, hn⟩ := h
  apply hn
  intro d' hd'
  rw [hc] at hd'
  cases hd'
  exact ho

end BihLaw.Findings.Bih2482CrossCheck
