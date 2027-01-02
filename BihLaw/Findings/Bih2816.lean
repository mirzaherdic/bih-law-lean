import BihLaw.Patterns.Numeric

/-!
# BIH-2816: demobilised veteran with exactly 18 months of war service: 1 more day of annual leave (čl. 31 st. 2 tač. a) vs 2 more days (tač. b)

FBiH Zakon o pravima demobiliziranih branilaca i članova njihovih porodica (54/19 to 59/26, consolidated by the project). Formalized in MH-3081.

* Čl. 31 st. 1: 'Demobilizirani branilac koji je u radnom odnosu može ostvariti pravo na uvećanje godišnjeg odmora po osnovu učešća u Oružanim snagama.'
* St. 2: 'Uvećanje godišnjeg odmora za lice iz stava (1) ovog člana se određuje na slijedeći način: a) učešće u odbrambeno-oslobodilačkom/domovinskom ratu 12-18 mjeseci – iznosi 1 dan
  b) … 18-30 mjeseci – iznosi 2 dana c) … više od 30 mjeseci – iznosi 3 dana.'
* St. 4 (29/22): 'Propisano uvećanje godišnjeg odmora ne može prelaziti propisani maksimum trajanja godišnjeg odmora.'
* Čl. 2 st. 1: a demobilised veteran took part 'minimalno godinu dana'; st. 2 adds volunteers who were minors.

Readings.
* **Both ends belong to a band.** Item c begins above 30, so a veteran with exactly 30 months has an increase only if '18-30' includes 30; '12-18', written the same way, then includes 18. With the first band read as
  ending below 18 nothing collides (`apart_if_exclusive`): the finding's main doubt.
* **'Iznosi' fixes the number.** If the days were least amounts, 2 days would meet both (`no_clash_if_minimum`).
* **St. 4** limits the increase to what is left below the maximum leave. It is in what complying means: where one day or none is left, both items give the same and nothing collides (`same_if_no_room`).

No rule on priority: items of one paragraph, neither band narrower, no clause. The labour law's rule on the most favourable right (Zakon o radu čl. 19) chooses between the law, a collective agreement, a rulebook
and a contract, not between two items of another law (the reading of BIH-0759).

Service is in months; the witness has exactly 18 months and no day more. Conduct: the working days added for the service.
-/

namespace BihLaw.Findings.Bih2816

open BihLaw BihLaw.Patterns

/-- A person whose annual leave an employer fixes. -/
structure Worker where
  /-- demobilised veteran (čl. 2) -/
  veteran : Bool
  /-- 'u radnom odnosu' -/
  employed : Bool
  /-- 'učešće u odbrambeno-oslobodilačkom/domovinskom ratu' -/
  service : Qty .month
  /-- working days between the leave without this increase and the prescribed maximum (st. 4) -/
  room : Nat
  deriving Repr

def src (item : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26", article := "čl. 31 st. 2 tač. " ++ item }

def months (n : Nat) : Qty .month := ⟨n⟩

/-- The increase an item gives, within the maximum of st. 4. -/
def increase (n : Nat) (s : Worker) : Qty .workingDay := workingDays (min n s.room)

/-- An item of čl. 31 st. 2: an employed demobilised veteran whose service is in the band has exactly `n` more days, within st. 4. -/
def item (name : String) (b : Band .month) (n : Nat) : Norm Worker (Qty .workingDay) :=
  { source := src name
    scope := fun s => s.veteran = true ∧ s.employed = true ∧ b.Contains s.service
    deontic := exactly (increase n) }

def bandA : Band .month := ⟨.atLeast (months 12), .atMost (months 18)⟩
def bandB : Band .month := ⟨.atLeast (months 18), .atMost (months 30)⟩

/-- Tač. a: '12-18 mjeseci – iznosi 1 dan'. -/
def itemA : Norm Worker (Qty .workingDay) := item "a" bandA 1

/-- Tač. b: '18-30 mjeseci – iznosi 2 dana'. -/
def itemB : Norm Worker (Qty .workingDay) := item "b" bandB 2

/-- An employed veteran with exactly 18 months, whose leave is five days below the maximum. -/
def witness : Worker := { veteran := true, employed := true, service := months 18, room := 5 }

theorem collide : Collide itemA itemB witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
    clash_exactly (v := increase 1) (w := increase 2) (by decide)⟩

/-- The witness in words: an employed demobilised veteran with exactly 18 months of war service, with room below the maximum leave. 18 months are in '12-18' (1 day) and in '18-30' (2 days), and no number of days
is both. One paragraph, bands that cross (12 months only in the first, 24 only in the second), no clause on priority: the conflict is genuine. -/
theorem conflict : GenuineConflict itemA itemB :=
  genuine_of_one_act collide rfl (t₁ := { witness with service := months 12 }) (t₂ := { witness with service := months 24 })
    ⟨rfl, rfl, by decide, by decide⟩ (fun h => absurd h.2.2.1 (by decide))
    ⟨rfl, rfl, by decide, by decide⟩ (fun h => absurd h.2.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two bands share 18 months and nothing else. -/
theorem only_at_18 (s : Worker) (ha : itemA.scope s) (hb : itemB.scope s) : s.service = months 18 := by
  have h₁ : s.service.val ≤ 18 := ha.2.2.2
  have h₂ : 18 ≤ s.service.val := hb.2.2.1
  rw [Qty.ext_iff']
  show s.service.val = 18
  omega

/-- Control, st. 4: with at most one day left below the maximum, both items give the same increase. -/
theorem same_if_no_room (s : Worker) (h : s.room ≤ 1) : ¬ Collide itemA itemB s := by
  intro hc
  refine hc.2.2 (increase 1 s) ⟨rfl, ?_⟩
  show workingDays (min 1 s.room) = workingDays (min 2 s.room)
  congr 1
  omega

/-- Control, the other reading of the bands: '12-18' as below 18 months. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast (months 12), .below (months 18)⟩ : Band .month) bandB :=
  Band.halfOpen_disjoint _ _ _

/-- Control, the other reading of 'iznosi': the days as least amounts never clash. -/
theorem no_clash_if_minimum (s : Worker) : ¬ Deontic.Clash (atLeast (increase 1)) (atLeast (increase 2)) s :=
  not_clash_atLeast_atLeast _ _ s

end BihLaw.Findings.Bih2816
