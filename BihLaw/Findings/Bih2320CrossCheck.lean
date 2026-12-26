import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2320, cross-check (MH-2153)

Second formalization, written without reading `BihLaw.Findings.Bih2320` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2153 and the whole text of the Zakon o državljanstvu Bosne i
Hercegovine (official consolidated text, Službeni glasnik BiH 22/16) in `corpus/`.

* Čl. 24 st. 1: "Državljanstvo BiH prestaje otpustom, odricanjem ili oduzimanjem, danom dostavljanja rješenja o prestanku
  državljanstva BiH licu na koje se ono odnosi." St. 2 puts the day of publication in its place where the person's place
  of residence is not known or cannot be confirmed (an `Exception`). Čl. 19 st. 3 adds, for renunciation only, the
  posting of the ruling by a mission abroad (an `Exception`).
* Čl. 31 st. 2: decisions under čl. 21 and 22 (release of an adult, of a child) are made by the authorities of the
  entities. Renunciation and withdrawal are decided by the Ministry (st. 1), so čl. 32 never reaches them.
* Čl. 32 st. 1: those decisions, except under čl. 6, 7, 8 and 42, must be sent to the Ministry within three weeks. St. 2:
  "Odluka kompetentne vlasti entiteta stupa na snagu dva mjeseca nakon slanja Ministarstvu, ukoliko Ministarstvo ne
  odredi da nisu ispunjeni uslovi iz čl. 9., 10., 11., 12., 13., 14., 21. i 22."

**The conduct** is the day from which the decision's effect on citizenship is counted. Čl. 24 fixes it at the day of
service. Čl. 32 is read at its weakest: a decision not in force has no effect, so the day may not be before the entry into
force (it need not be that very day). The day of service, a fact, is part of the situation.

**What was looked for and not found.** No article of the law forbids serving the decision before the two months are over,
or says that čl. 24 waits for čl. 32 or that service before entry into force has no effect. Čl. 26 only says that all
decisions on the end of citizenship are made in accordance with čl. 31 and 32: it sends to čl. 32 and orders neither
norm behind the other. If the authority serves only after the two months, nothing collides
(`collide_iff_served_before_entry`); the law does not tell it to.
-/

namespace BihLaw.Findings.Bih2320CrossCheck

open BihLaw

/-- What the decision is about. -/
inductive Kind where
  /-- naturalisation or regaining, čl. 9 to 14: an authority of the entity decides (čl. 31 st. 2) -/
  | naturalizacija
  /-- release of an adult, čl. 21: an authority of the entity decides -/
  | otpust
  /-- release of a child, čl. 22: an authority of the entity decides -/
  | otpustDjeteta
  /-- renunciation, čl. 19: the Ministry decides (čl. 31 st. 1) -/
  | odricanje
  /-- withdrawal, čl. 23 and 44: the Ministry decides -/
  | oduzimanje
  /-- origin, birth in BiH, adoption (čl. 6 to 8), special benefit (čl. 15), transitional cases (čl. 42) -/
  | drugo
  deriving DecidableEq, Repr

structure Situation where
  kind : Kind
  /-- the day the decision was sent to the Ministry (čl. 32 st. 1) -/
  sent : Date
  /-- the day the ruling was served on the person it concerns -/
  served : Date
  /-- the person's place of residence is not known or cannot be confirmed (čl. 24 st. 2) -/
  residenceUnknown : Bool
  /-- a mission abroad sent the ruling by post (čl. 19 st. 3) -/
  postedByMission : Bool
  /-- the Ministry determined that the conditions of čl. 9 to 14, 21 or 22 are not met (čl. 32 st. 2) -/
  ministryObjects : Bool

/-- 'dva mjeseca nakon': the same day two months later, or that month's last day if it is shorter. -/
def twoMonthsAfter (d : Date) : Date :=
  let y := if d.month ≤ 10 then d.year else d.year + 1
  let m := if d.month ≤ 10 then d.month + 2 else d.month - 10
  ⟨y, m, min d.day (Date.daysIn y m)⟩

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

/-- Čl. 24 st. 2: place of residence not known or not confirmed. -/
def published : Exception Situation := ⟨src "čl. 24 st. 2", fun s => s.residenceUnknown = true⟩

/-- Čl. 19 st. 3: renunciation, the ruling posted by the mission. -/
def posted : Exception Situation :=
  ⟨src "čl. 19 st. 3", fun s => s.kind = .odricanje ∧ s.postedByMission = true⟩

/-- Čl. 32 st. 2: 'ukoliko Ministarstvo ne odredi da nisu ispunjeni uslovi'. -/
def objection : Exception Situation := ⟨src "čl. 32 st. 2", fun s => s.ministryObjects = true⟩

/-- Čl. 24 st. 1. Conditions: citizenship ends by release, renunciation or withdrawal. The day it ends is the day the
ruling is served on the person. -/
def endsOnService : Norm Situation Date where
  source := src "čl. 24 st. 1"
  scope s := s.kind = .otpust ∨ s.kind = .otpustDjeteta ∨ s.kind = .odricanje ∨ s.kind = .oduzimanje
  exceptions := [published, posted]
  deontic := .duty fun s day => day = s.served

/-- Čl. 32 st. 2 with čl. 31 st. 2 and čl. 32 st. 1. Conditions: a decision of an entity's authority under čl. 9 to 14, 21
or 22, sent to the Ministry. It has no effect before two months after it was sent. -/
def inForceAfterTwoMonths : Norm Situation Date where
  source := src "čl. 32 st. 2"
  scope s := s.kind = .naturalizacija ∨ s.kind = .otpust ∨ s.kind = .otpustDjeteta
  exceptions := [objection]
  deontic := .duty fun s day => (twoMonthsAfter s.sent).key ≤ day.key

/-- An adult is released by an entity's authority. The ruling is sent to the Ministry on 1. 3. 2024 and served on the
person, whose address is known, on 5. 3. 2024. The Ministry objects to nothing. -/
def witness : Situation := ⟨.otpust, ⟨2024, 3, 1⟩, ⟨2024, 3, 5⟩, false, false, false⟩

/-- In a release both norms govern, unless the address is unknown or the Ministry objects. -/
theorem both_apply {s : Situation} (hk : s.kind = .otpust ∨ s.kind = .otpustDjeteta)
    (hr : s.residenceUnknown = false) (hm : s.ministryObjects = false) :
    endsOnService.applies s ∧ inForceAfterTwoMonths.applies s := by
  refine ⟨⟨hk.elim Or.inl (fun h => Or.inr (Or.inl h)), ?_⟩, ⟨Or.inr hk, ?_⟩⟩
  · intro e he
    simp only [endsOnService, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [published, hr]
    · rcases hk with h | h <;> simp [posted, h]
  · intro e he
    simp only [inForceAfterTwoMonths, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [objection, hm]

/-- The norms collide exactly where the ruling is served before the decision enters into force. -/
theorem collide_iff_served_before_entry {s : Situation} (hk : s.kind = .otpust ∨ s.kind = .otpustDjeteta)
    (hr : s.residenceUnknown = false) (hm : s.ministryObjects = false) :
    Collide endsOnService inForceAfterTwoMonths s ↔ s.served.key < (twoMonthsAfter s.sent).key := by
  constructor
  · intro h
    exact Nat.lt_of_not_le fun hle => h.2.2 s.served ⟨rfl, hle⟩
  · intro h
    refine ⟨(both_apply hk hr hm).1, (both_apply hk hr hm).2, ?_⟩
    intro day ⟨h1, h2⟩
    have h1 : day = s.served := h1
    subst h1
    exact Nat.not_le_of_lt h h2

/-- One act, conditions that cross: čl. 24 also covers renunciation and withdrawal, čl. 32 also naturalisation; and no
clause on priority. -/
theorem unsettled : ¬ Settled endsOnService inForceAfterTwoMonths ∧ ¬ Settled inForceAfterTwoMonths endsOnService :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with kind := .odricanje })
      (by simp [endsOnService]) (by simp [inForceAfterTwoMonths]))
    (not_moreSpecific_of (t := { witness with kind := .naturalizacija })
      (by simp [inForceAfterTwoMonths]) (by simp [endsOnService]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The ruling of release of `witness` is served four days after it was sent to the Ministry. Čl. 24 st. 1 ends the
citizenship of BiH on that day, 5. 3. 2024; under čl. 32 st. 2 the decision is in force only from 1. 5. 2024 and can end
nothing before. No day satisfies both. -/
theorem conflict : GenuineConflict endsOnService inForceAfterTwoMonths :=
  ⟨witness, (collide_iff_served_before_entry (Or.inl rfl) rfl rfl).2 (by decide), unsettled⟩

/-! ### Added after the comparison with the first module: release compared alone

`inForceAfterTwoMonths` also covers naturalisation. These show what hangs on that. -/

/-- Čl. 32 st. 2, only its part on release. -/
def releasePart : Norm Situation Date :=
  { inForceAfterTwoMonths with scope := fun s => s.kind = .otpust ∨ s.kind = .otpustDjeteta }

/-- Čl. 24 st. 1, only 'otpustom'. -/
def endsOnServiceRelease : Norm Situation Date :=
  { endsOnService with scope := fun s => s.kind = .otpust ∨ s.kind = .otpustDjeteta }

/-- Release against release: čl. 24 names it, and only the entities decide on it, so the conditions are equal and nothing
orders the two. The conflict stands. -/
theorem conflict_release : GenuineConflict endsOnServiceRelease releasePart := by
  have h := both_apply (s := witness) (Or.inl rfl) rfl rfl
  refine ⟨witness, ⟨⟨Or.inl rfl, h.1.2⟩, ⟨Or.inl rfl, h.2.2⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  exact ((collide_iff_served_before_entry (s := witness) (Or.inl rfl) rfl rfl).2 (by decide)).2.2

/-- The reading not taken: the whole of čl. 24 st. 1 against the part of čl. 32 on release, among rulings that are served.
Čl. 32 is then the narrower rule and would prevail. -/
theorem settled_if_release_is_carved_out : Settled releasePart endsOnService :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.elim Or.inl (fun h => Or.inr (Or.inl h)),
      { witness with kind := .odricanje }, Or.inr (Or.inr (Or.inl rfl)), by simp [releasePart]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2320CrossCheck
