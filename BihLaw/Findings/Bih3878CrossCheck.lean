import BihLaw.Defeasible

/-!
# BIH-3878, cross-check (MH-2604)

Written from the claim and the corpus only. An unpaid fine for a misdemeanour laid down by a law of BiH, tried in
Republika Srpska: the RS law turns it into prison, one day for every 50 KM begun, up to 60 days; the state law lets
a court take the person's liberty for at most 15 days, and not at all if the person proves that they cannot pay.

**The reading the collision rests on.** Čl. 43 st. 3 of the state law speaks of deprivation of liberty 'po odredbama
ovog člana', and the RS prison is not ordered under that article. `StateReading.closed` reads čl. 18 with čl. 43 as the
state law's whole answer to an unpaid fine: čl. 18 st. 2 (chapter II) lists what may follow from liability, with
deprivation of liberty only 'radi naplate novčane kazne', st. 1 has no prison among the sanctions, and čl. 8 st. 2 leaves
to the entity law only questions that chapter II does not regulate. This is an inference. `ownDetentionOnly`
reads the limits as binding only the detention of čl. 43 itself; `no_collision_if_own_detention_only` is that control.
-/

namespace BihLaw.Findings.Bih3878CrossCheck

/-- Who laid the misdemeanour down. -/
inductive LaidDownBy where
  | bih | rs | localUnit
  deriving DecidableEq

/-- A fine that has become final. -/
structure UnpaidFine where
  laidDownBy : LaidDownBy
  committedInRS : Bool
  naturalPerson : Bool
  minor : Bool
  /-- A woman more than three months pregnant, or a mother in the time after the birth (RS čl. 42 st. 4). -/
  pregnantOrMother : Bool
  /-- Amount in KM, all of it unpaid. -/
  fine : Nat
  timeToPayExpired : Bool
  collectedByForce : Bool
  daysSinceFinal : Nat
  /-- The person can prove that they are not able to pay. -/
  provesInability : Bool

/-- What the court orders because the fine is unpaid: prison in place of the fine, or detention to compel payment. -/
inductive Measure where
  | prisonForFine | detentionToCompel
  deriving DecidableEq

structure Order where
  measure : Measure
  days : Nat

/-- RS čl. 235 st. 3: "za svakih početih 50 KM određuje jedan dan zatvora, s tim što u tom slučaju kazna zatvora ne može
biti kraća od jednog dana, ni duža od 60 dana". -/
def prisonDays (fine : Nat) : Nat := max 1 (min 60 ((fine + 49) / 50))

/-- RS čl. 235 st. 1: "Kažnjenom koji ne plati novčanu kaznu u utvrđenom roku, koja nije naplaćena prinudnim putem u smislu
člana 231. ovog zakona, ta novčana kazna se bez odgađanja, a po isteku roka od tri godine, računajući od dana kada su
prekršajni nalog ili rješenje o prekršaju postali konačni, odnosno pravosnažni, zamjenjuje kaznom zatvora."
Scope: čl. 7 st. 1, misdemeanours "propisani zakonima i drugim propisima Bosne i Hercegovine, Republike Srpske, gradova i
opština, a koji su i izvršeni na teritoriji Republike Srpske". Prison is served by a natural person, not by a minor
(čl. 42 st. 5); the fine must still be enforceable (čl. 100: five years).
Exception: čl. 42 st. 4, "niti se novčana kazna može zamijeniti kaznom zatvora". -/
def replaceByPrison : Norm UnpaidFine Order :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
                gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23",
                article := "čl. 235 st. 1, 3; čl. 7 st. 1" }
    enacted := 20140726
    scope := fun s => s.committedInRS = true ∧ s.naturalPerson = true ∧ s.minor = false ∧ 0 < s.fine ∧
      s.timeToPayExpired = true ∧ s.collectedByForce = false ∧
      3 * 365 < s.daysSinceFinal ∧ s.daysSinceFinal < 5 * 365
    exceptions := [
      { source := { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
                    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23",
                    article := "čl. 42 st. 4" }
        holds := fun s => s.pregnantOrMother = true }]
    deontic := .duty fun s c => c.measure = .prisonForFine ∧ c.days = prisonDays s.fine }

/-- What the limits of čl. 43 of the state law bind (see the head of the module). -/
inductive StateReading where
  | closed | ownDetentionOnly
  deriving DecidableEq

/-- State čl. 43 st. 2: "Sud može odrediti lišavanje slobode do 15 dana."; st. 3: "Lišavanje slobode po odredbama ovog
člana ne može biti određeno kažnjenom koji može dokazati da nije u mogućnosti platiti novčanu kaznu." With čl. 18 st. 2
tač. d (chapter II), "lišavanje slobode radi naplate novčane kazne", as the one deprivation of liberty that may follow
from liability, and čl. 8 st. 2.
Scope: misdemeanours laid down by laws and other rules of BiH (čl. 1, 4), before the courts of the entities too (čl. 1,
9), and a fine not paid in time (čl. 43 st. 1). A power with a limit: here only the limit, as a duty. That a court must
also find detention the only reasonable means (st. 1) narrows the power further and is not needed. -/
def limitOnDetention (r : StateReading) : Norm UnpaidFine Order :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20",
                article := "čl. 43 st. 2, 3; čl. 18 st. 2 tač. d; čl. 8 st. 2" }
    enacted := 20070612
    scope := fun s => s.laidDownBy = .bih ∧ 0 < s.fine ∧ s.timeToPayExpired = true
    deontic := .duty fun s c => (r = .closed ∨ c.measure = .detentionToCompel) →
      c.days ≤ 15 ∧ (s.provesInability = true → c.days = 0) }

/-- An adult fined 2.000 KM under a law of BiH for an act in Republika Srpska; the fine was not paid in time nor
collected by the Tax Administration, a little over three years have passed, and the person can prove that they cannot pay. -/
def witness : UnpaidFine :=
  { laidDownBy := .bih, committedInRS := true, naturalPerson := true, minor := false, pregnantOrMother := false,
    fine := 2000, timeToPayExpired := true, collectedByForce := false, daysSinceFinal := 1100, provesInability := true }

theorem rs_governs (s : UnpaidFine) (h : replaceByPrison.scope s) (hp : s.pregnantOrMother = false) :
    replaceByPrison.applies s := by
  refine ⟨h, ?_⟩
  intro e he hh
  simp only [replaceByPrison, List.mem_singleton] at he
  subst he
  simp [hp] at hh

theorem unsettled (r : StateReading) :
    ¬ Settled replaceByPrison (limitOnDetention r) ∧ ¬ Settled (limitOnDetention r) replaceByPrison :=
  unsettled_of_order_ne (by simp [replaceByPrison, limitOnDetention]) (fun h => h) (fun h => h)

/-- The witness: the RS law requires 40 days of prison; the state law allows at most 15 days, and none for a person who
proves that they cannot pay. The norms are of two legal orders and no clause orders them. -/
theorem conflict : GenuineConflict replaceByPrison (limitOnDetention .closed) := by
  refine ⟨witness, ⟨rs_governs _ (by simp [replaceByPrison, witness]) rfl,
    Norm.applies_of_no_exceptions rfl (by simp [limitOnDetention, witness]), ?_⟩, unsettled _⟩
  intro c ⟨⟨_, hd⟩, hs⟩
  have h15 := (hs (Or.inl rfl)).1
  have : prisonDays witness.fine = 40 := by decide
  omega

/-- The two limits collide each on its own: a person able to pay, by the length (over 750 KM). -/
theorem conflict_able_to_pay :
    GenuineConflictAt replaceByPrison (limitOnDetention .closed) { witness with provesInability := false } := by
  refine ⟨⟨rs_governs _ (by simp [replaceByPrison, witness]) rfl,
    Norm.applies_of_no_exceptions rfl (by simp [limitOnDetention, witness]), ?_⟩, unsettled _⟩
  intro c ⟨⟨_, hd⟩, hs⟩
  have h15 := (hs (Or.inl rfl)).1
  have : prisonDays 2000 = 40 := by decide
  simp only [witness] at hd
  omega

/-- A person who proves that they cannot pay: by any fine, also the least one (30 KM, one day). -/
theorem conflict_unable_small_fine :
    GenuineConflictAt replaceByPrison (limitOnDetention .closed) { witness with fine := 30 } := by
  refine ⟨⟨rs_governs _ (by simp [replaceByPrison, witness]) rfl,
    Norm.applies_of_no_exceptions rfl (by simp [limitOnDetention, witness]), ?_⟩, unsettled _⟩
  intro c ⟨⟨_, hd⟩, hs⟩
  have h0 := (hs (Or.inl rfl)).2 rfl
  have : prisonDays 30 = 1 := by decide
  simp only [witness] at hd
  omega

/-- Control: if the state limits bind only the detention of čl. 43 itself, the prison that replaces the fine is outside
them, and nothing collides in any case. -/
theorem no_collision_if_own_detention_only (s : UnpaidFine) :
    ¬ Collide replaceByPrison (limitOnDetention .ownDetentionOnly) s := by
  intro ⟨_, _, h⟩
  refine h ⟨.prisonForFine, prisonDays s.fine⟩ ⟨⟨rfl, rfl⟩, ?_⟩
  intro hr
  rcases hr with hr | hr <;> cases hr

/-- Control: a misdemeanour of the Republic itself is outside the state law. -/
theorem no_collision_for_rs_misdemeanour (r : StateReading) (s : UnpaidFine) (h : s.laidDownBy = .rs) :
    ¬ Collide replaceByPrison (limitOnDetention r) s := by
  intro ⟨_, hb, _⟩
  have := hb.1.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih3878CrossCheck
