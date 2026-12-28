import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2358, cross-check (MH-2703)

Second formalization, written without reading `BihLaw.Findings.Bih2358` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law.** Zakon o državljanstvu Bosne i Hercegovine (Službeni glasnik BiH 22/16, official consolidated text):

* čl. 19 st. 3: "U slučajevima iz st. (1) i (2) ovog člana, državljanstvo BiH prestaje licu kada nadležni organ utvrdi
  da su ispunjeni potrebni uslovi iz st. (1) i (2) ovog člana i stranci uruči rješenje o prestanku državljanstva BiH,
  ili kad joj ga nadležno diplomatsko-konzularno predstavništvo Bosne i Hercegovine u inostranstvu uputi poštom."
* čl. 24 st. 1: "Državljanstvo BiH prestaje otpustom, odricanjem ili oduzimanjem, danom dostavljanja rješenja o
  prestanku državljanstva BiH licu na koje se ono odnosi."; st. 2: where the residence is not known, "danom
  objavljivanja rješenja u 'Službenom glasniku BiH'".
* čl. 35 st. 1 tač. b, čl. 37: the Ministry keeps the record of citizenship ended by renunciation and withdrawal; the
  Minister prescribes its content.

**Bylaw.** Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva Bosne i Hercegovine (Službeni glasnik
BiH 7/14) čl. 8: "Evidencija prestanka državljanstva BiH iz člana 3. sadrži sljedeće podatke: … datum prestanka
državljanstva (datum dostave rješenja, datum objave rješenja u 'Službenom glasniku BiH'), …"

*Readings.*

* The conduct is the day the Ministry records as the day citizenship ended. The law, which says when it ends, asks
  for that day; the rulebook says which day is to be entered under that name.
* "Dostava" is the handing over of the document (Zakon o upravnom postupku, Službeni glasnik BiH 29/02, 12/04, 88/07,
  93/09, 41/13, 53/16, čl. 73 st. 1: "vrši se, po pravilu, tako što se pismeno predaje osobi kojoj je namijenjeno"),
  so the day of posting is not the day of "dostava". `no_collision_if_posting_is_service` is the other reading.
* Čl. 24 st. 1 of the law itself says for every renunciation what the rulebook says. Čl. 19 st. 3 covers fewer cases
  and names the posting, so it prevails within the law (`posting_rule_prevails_in_the_law`), and the rulebook cannot
  rest on čl. 24. `no_collision_with_general_rule` shows the result if čl. 24 st. 1 governed instead.
-/

namespace BihLaw.Findings.Bih2358CrossCheck

open BihLaw

/-- How citizenship ended (čl. 18). -/
inductive Ground where
  | renunciation
  | release
  | withdrawal
  | treaty
  deriving Repr, DecidableEq

/-- A person whose citizenship of BiH has been ended by a ruling. Days are counted from a common day. -/
structure Situation where
  ground : Ground
  age : Nat
  livesAbroad : Bool
  hasOtherCitizenship : Bool
  otherCitizenshipGuaranteed : Bool
  /-- for a child: requested in one of the ways čl. 19 st. 2 lists (both parents, one parent, adopter) -/
  requestedForChild : Bool
  /-- the child's own consent -/
  childConsents : Bool
  /-- the competent authority has established that the conditions of čl. 19 st. 1 or 2 are met -/
  conditionsEstablished : Bool
  /-- the person would be left without any citizenship (čl. 17) -/
  wouldBeStateless : Bool
  /-- the residence is not known or cannot be confirmed (čl. 24 st. 2) -/
  residenceUnknown : Bool
  /-- the day the ruling was handed to the person -/
  served : Option Nat
  /-- the day the diplomatic or consular mission sent the ruling by post -/
  postedByMission : Option Nat
  /-- the day the ruling was published in the Službeni glasnik BiH -/
  published : Option Nat
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article }

def pravilnik : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 7/14", article := "čl. 8" }

/-- Čl. 19 st. 1 (18 or older) or st. 2 (a child, over 14 only with its consent); both: "živi u inostranstvu i ima
državljanstvo druge države" or is guaranteed it. -/
def RenunciationCase (s : Situation) : Prop :=
  s.ground = .renunciation ∧ s.livesAbroad = true ∧
    (s.hasOtherCitizenship = true ∨ s.otherCitizenshipGuaranteed = true) ∧
    (18 ≤ s.age ∨ (s.age < 18 ∧ s.requestedForChild = true ∧ (14 < s.age → s.childConsents = true)))

/-- The first of the two events of čl. 19 st. 3: handing over, or posting by the mission. -/
def firstEvent (s : Situation) : Option Nat :=
  match s.served, s.postedByMission with
  | some a, some b => some (min a b)
  | some a, none => some a
  | none, p => p

/-- Čl. 19 st. 3, with čl. 17 as its exception: citizenship ends, and so is recorded as ended, on the day the ruling
is handed over or the mission posts it. -/
def endsOnPosting : Norm Situation Nat :=
  { source := zakon "čl. 19 st. 3",
    scope := fun s => RenunciationCase s ∧ s.conditionsEstablished = true ∧ firstEvent s ≠ none,
    exceptions := [{ source := zakon "čl. 17", holds := fun s => s.wouldBeStateless = true }],
    deontic := .duty fun s day => firstEvent s = some day }

/-- Čl. 8 with čl. 3: in the record of citizenship ended by renunciation or withdrawal the day it ended is the day the
ruling was served or the day it was published. Either is accepted, the weakest demand the words allow. The rule needs
a ruling that has been served or published. -/
def recordsService : Norm Situation Nat :=
  { source := pravilnik,
    scope := fun s => (s.ground = .renunciation ∨ s.ground = .withdrawal) ∧
      (s.served ≠ none ∨ s.published ≠ none),
    deontic := .duty fun s day => s.served = some day ∨ s.published = some day }

/-- An adult living abroad with another citizenship; the mission posts the ruling on day 10 and the person receives it
on day 17. -/
def witness : Situation :=
  { ground := .renunciation, age := 40, livesAbroad := true, hasOtherCitizenship := true,
    otherCitizenshipGuaranteed := false, requestedForChild := false, childConsents := false,
    conditionsEstablished := true, wouldBeStateless := false, residenceUnknown := false,
    served := some 17, postedByMission := some 10, published := none }

theorem collide : Collide recordsService endsOnPosting witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inl (by decide)⟩, ⟨⟨⟨rfl, rfl, Or.inl rfl, Or.inl (by decide)⟩, rfl, by decide⟩, ?_⟩, ?_⟩
  · intro e he
    simp [endsOnPosting] at he
    subst he
    simp [witness]
  · intro day h
    have h1 : some 17 = some day ∨ (none : Option Nat) = some day := h.1
    have h2 : some 10 = some day := h.2
    simp at h1 h2
    omega

/-- The witness: a citizen of 40 lives abroad, has another citizenship and renounces that of BiH. The authority finds
the conditions met; the mission posts the ruling on day 10, and it is handed over on day 17. By čl. 19 st. 3 of the
law citizenship ended on day 10; by čl. 8 of the rulebook the record gives day 17. A bylaw against the law it
executes: neither yields, so nothing reconciles them. -/
theorem conflict : GenuineConflict recordsService endsOnPosting :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law's rule is the one to apply. -/
theorem law_prevails : Prevails endsOnPosting recordsService witness :=
  (superior_beats_posterior (a := endsOnPosting) (b := recordsService) rfl (by decide) (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- Čl. 24 st. 1, with st. 2 as its exception: the day of service, for release, renunciation and withdrawal. -/
def endsOnService : Norm Situation Nat :=
  { source := zakon "čl. 24 st. 1",
    scope := fun s => s.ground = .release ∨ s.ground = .renunciation ∨ s.ground = .withdrawal,
    exceptions := [{ source := zakon "čl. 24 st. 2", holds := fun s => s.residenceUnknown = true }],
    deontic := .duty fun s day => s.served = some day }

/-- Within the law the narrower čl. 19 st. 3 prevails over the general čl. 24 st. 1. -/
theorem posting_rule_prevails_in_the_law : Settled endsOnPosting endsOnService :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr (Or.inl h.1.1), { witness with ground := .release }, Or.inl rfl,
      fun h => Ground.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: if čl. 24 st. 1 governed the renunciation, the rulebook would collide with nothing once the ruling was
served. -/
theorem no_collision_with_general_rule (s : Situation) (day : Nat) (h : s.served = some day) :
    ¬ Collide recordsService endsOnService s :=
  fun hc => hc.2.2 day ⟨Or.inl h, h⟩

/-- Čl. 8 read so that posting by the mission is a form of "dostava". -/
def recordsPostingToo : Norm Situation Nat :=
  { recordsService with
    deontic := .duty fun s day =>
      s.served = some day ∨ s.postedByMission = some day ∨ s.published = some day }

/-- Control: if posting by the mission counted as "dostava", nothing would collide. -/
theorem no_collision_if_posting_is_service (s : Situation) :
    ¬ Collide recordsPostingToo endsOnPosting s := by
  intro hc
  have hne := hc.2.1.1.2.2
  cases he : firstEvent s with
  | none => exact hne he
  | some day =>
    refine hc.2.2 day ⟨?_, he⟩
    show s.served = some day ∨ s.postedByMission = some day ∨ s.published = some day
    unfold firstEvent at he
    split at he
    · rename_i a b ha hb
      rw [ha, hb]
      simp at he ⊢
      omega
    · rename_i a ha hb
      exact Or.inl (ha.trans he)
    · exact Or.inr (Or.inl he)

/-- Control: a ruling handed over that no mission posted collides with nothing. -/
theorem no_collision_if_handed_over (s : Situation) (day : Nat) (h : s.served = some day)
    (hp : s.postedByMission = none) : ¬ Collide recordsService endsOnPosting s :=
  fun hc => hc.2.2 day ⟨Or.inl h, by show firstEvent s = some day; simp [firstEvent, h, hp]⟩

end BihLaw.Findings.Bih2358CrossCheck
