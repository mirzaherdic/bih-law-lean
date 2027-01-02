import BihLaw.Patterns.Numeric

/-!
# BIH-4297: veteran in Unsko-sanski kanton with exactly 18 months of war service: 1 more day of annual leave (čl. 41 st. 2 tač. a) vs 2 more days (tač. b)

Zakon o dopunskim pravima branilaca i članova njihovih porodica (31/20 to 13/26, consolidated by the project). Formalized in MH-3738, on the readings of BIH-2816 (the same bands in the FBiH law on demobilised veterans, čl. 31).

* Čl. 41 st. 1: 'Lice iz člana 2. ovog Zakona koje je u radnom odnosu može ostvariti pravo na uvećanje godišnjeg odmora po osnovu učešća u Oružanim snagama.'
* St. 2: 'Uvećanje godišnjeg odmora za lice iz stava (1) ovog člana se određuje na sljedeći način: a) učešće u odbrambeno-oslobodilačkom ratu 12-18 mjeseci – iznosi 1 dan, b) … 18-30 mjeseci – iznosi 2 dana, c) … više od 30 mjeseci – iznosi 3 dana,
  d) ratni vojni invalidi i dobitnici ratnih priznanja i odlikovanja imaju pravo na 3 dana godišnjeg odmora bez obzira na period proveden u odbrambeno - oslobodilačkom ratu.'
* St. 3: '… propisano uvećanje godišnjeg odmora ne može prelaziti propisani maksimum trajanja godišnjeg odmora.'

Readings.
* **Both ends belong to a band.** Item c begins above 30, so exactly 30 months have an increase only if '18-30' includes 30; '12-18', written the same way, then includes 18. With the first band ending below 18 nothing collides (`apart_if_exclusive`).
* **'Iznosi' fixes the number.** If the days were least amounts, 2 days would meet both (`no_clash_if_minimum`).
* **Item d** ('bez obzira na period') is an exception of items a and b (`none_for_invalid`).
* **St. 3** limits what the employer can grant: with one day or none left below the maximum nothing collides (`same_if_no_room`).

No rule on priority: items of one paragraph, bands that cross, no clause. Conduct: the working days added for the service.
-/

namespace BihLaw.Findings.Bih4297

open BihLaw BihLaw.Patterns

/-- A person whose annual leave an employer fixes. -/
structure Worker where
  /-- a person of čl. 2 -/
  veteran : Bool
  /-- 'u radnom odnosu' -/
  employed : Bool
  /-- a disabled war veteran or holder of a war honour (čl. 2 st. 6, 7; item d) -/
  invalidOrHonoured : Bool
  /-- 'učešće u odbrambeno-oslobodilačkom ratu' -/
  service : Qty .month
  /-- working days between the leave without this increase and the prescribed maximum (st. 3) -/
  room : Nat
  deriving Repr

def src (item : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica"
    gazette := "Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26", article := "čl. 41 st. 2 tač. " ++ item }

def months (n : Nat) : Qty .month := ⟨n⟩

/-- The increase an item gives, within the maximum of st. 3. -/
def increase (n : Nat) (s : Worker) : Qty .workingDay := workingDays (min n s.room)

/-- Item d: three days whatever the period. -/
def itemD : Exception Worker := ⟨src "d", fun s => s.invalidOrHonoured = true⟩

/-- Items a and b: an employed person of čl. 2 whose service is in the band has exactly `n` more days, within st. 3; item d excepted. -/
def item (name : String) (b : Band .month) (n : Nat) : Norm Worker (Qty .workingDay) :=
  { source := src name
    scope := fun s => s.veteran = true ∧ s.employed = true ∧ b.Contains s.service
    exceptions := [itemD]
    deontic := exactly (increase n) }

def bandA : Band .month := ⟨.atLeast (months 12), .atMost (months 18)⟩
def bandB : Band .month := ⟨.atLeast (months 18), .atMost (months 30)⟩

/-- Tač. a: '12-18 mjeseci – iznosi 1 dan'. -/
def itemA : Norm Worker (Qty .workingDay) := item "a" bandA 1

/-- Tač. b: '18-30 mjeseci – iznosi 2 dana'. -/
def itemB : Norm Worker (Qty .workingDay) := item "b" bandB 2

/-- An employed veteran, not disabled and without honours, with exactly 18 months, whose leave is five days below the maximum. -/
def witness : Worker := { veteran := true, employed := true, invalidOrHonoured := false, service := months 18, room := 5 }

theorem not_d : ∀ e ∈ [itemD], ¬ e.holds witness := by
  intro e he h
  rw [List.mem_singleton] at he
  subst he
  exact Bool.noConfusion h

theorem collide : Collide itemA itemB witness :=
  ⟨⟨⟨rfl, rfl, by decide, by decide⟩, not_d⟩, ⟨⟨rfl, rfl, by decide, by decide⟩, not_d⟩,
    clash_exactly (v := increase 1) (w := increase 2) (by decide)⟩

/-- The witness in words: an employed veteran with exactly 18 months of war service and room below the maximum leave. 18 months are in '12-18' (1 day) and in '18-30' (2 days), and no number of days is both. One paragraph, bands that cross (12 months
only in the first, 24 only in the second), no clause on priority: the conflict is genuine. -/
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

/-- Item d: nothing collides for disabled veterans and holders of honours. -/
theorem none_for_invalid (s : Worker) (h : s.invalidOrHonoured = true) : ¬ Collide itemA itemB s :=
  not_collide_of_defeated_left ⟨itemD, List.Mem.head _, h⟩

/-- Control, st. 3: with at most one day left below the maximum, both items give the same increase. -/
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

end BihLaw.Findings.Bih4297
