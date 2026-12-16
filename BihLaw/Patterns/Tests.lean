import BihLaw.Patterns.Numeric

/-!
# BihLaw.Patterns.Tests: controls for the numerical templates (MH-350)

**FICTIONAL.** Every act here is invented ("FIXTURE …"); nothing here is a finding or says anything
about a BiH law. Each section pairs a defect the template proves with a repaired or legally settled
version it must **not** prove a genuine conflict:

1. closed split (both classes take the threshold): genuine conflict; half-open repair: none, no hole;
2. strict split (neither takes it): no conflict, a hole;
3. whole-KM figures read in fening: "do 1.000,00" / "od 1.001,00" leave a hole of 99 fening;
4. an exception that removes the threshold case: no genuine conflict there;
5. *lex specialis* inside one act: the collision is settled, not genuine;
6. a floor above a ceiling: genuine; the floor at or below the ceiling: none;
7. two maximum deadlines: never a conflict between duties;
8. a permitted period longer than a bylaw's required one: genuine (ranks differ); repaired: none;
9. ranges: overlapping fines do not clash, disjoint ones do.

That a working-day period cannot be compared with a calendar-day one is shown by a fixture that must
fail to compile (`scripts/audit/fixtures/PatternUnitMismatch.lean`, `scripts/audit/test_patterns.py`).
-/

namespace BihLaw.Patterns.Tests

open BihLaw BihLaw.Patterns

/-- A fictional fee case: the value the fee is computed on, in fening; whether it is known. -/
structure Case where
  value : Qty .fening
  known : Bool := true
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "FIXTURE Zakon o taksama", gazette := "fictional", article }

def unknown : Exception Case := { source := src "čl. 1 st. 3", holds := fun c => c.known = false }

theorem no_exception_of_known {c : Case} (h : c.known = true) : ∀ e ∈ [unknown], ¬ e.holds c := by
  intro e he
  simp only [List.mem_singleton] at he
  subst he
  simp [unknown, h]

/-! ### 1. Closed split -/

/-- "10,00 KM za vrijednost do 1.000,00 KM" ("do" read inclusive). -/
def low : ClassRule Case .fening .fening :=
  { source := src "čl. 1 st. 1 tač. a", measure := Case.value,
    band := { upper := .atMost (km 1000) }, exceptions := [unknown], outcome := km 10 }

/-- "20,00 KM kada je vrijednost jednaka ili veća od 1.000,00 KM". -/
def high : ClassRule Case .fening .fening :=
  { source := src "čl. 1 st. 1 tač. b", measure := Case.value,
    band := { lower := .atLeast (km 1000) }, exceptions := [unknown], outcome := km 20 }

def atThreshold : Case := { value := km 1000 }

theorem closed_collide : Collide low.toNorm high.toNorm atThreshold :=
  ClassRule.collide
    (ClassRule.applies_of trivial (Band.closed_split_overlap .none .none (km 1000) trivial trivial).1
      (no_exception_of_known rfl))
    (ClassRule.applies_of trivial (Band.closed_split_overlap .none .none (km 1000) trivial trivial).2
      (no_exception_of_known rfl))
    (by decide)

theorem closed_conflict : GenuineConflict low.toNorm high.toNorm :=
  Patterns.genuine_of_one_act closed_collide rfl
    (t₁ := { value := km 10 }) (t₂ := { value := km 5000 })
    ⟨trivial, by decide⟩ (fun h => absurd h.2 (by decide))
    ⟨trivial, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Repaired: "manja od 1.000,00 KM" / "jednaka ili veća od 1.000,00 KM". -/
def lowFixed : ClassRule Case .fening .fening := { low with band := { upper := .below (km 1000) } }

theorem halfOpen_no_conflict : ¬ GenuineConflict lowFixed.toNorm high.toNorm :=
  not_genuine_of_no_collide
    (ClassRule.not_collide_of_disjoint (fun _ => rfl) (Band.halfOpen_disjoint .none .none (km 1000)))

/-- … and every value is in one of the two classes. -/
theorem halfOpen_no_hole (c : Case) : lowFixed.band.Contains c.value ∨ high.band.Contains c.value := by
  rcases Band.halfOpen_cover (km 1000) c.value with h | h
  · exact Or.inl ⟨trivial, h⟩
  · exact Or.inr ⟨h, trivial⟩

/-! ### 2. Strict split: no conflict, a hole -/

def lowStrict : ClassRule Case .fening .fening := { low with band := { upper := .below (km 1000) } }
def highStrict : ClassRule Case .fening .fening := { high with band := { lower := .above (km 1000) } }

theorem strict_no_conflict : ¬ GenuineConflict lowStrict.toNorm highStrict.toNorm :=
  not_genuine_of_no_collide fun s h => by
    have a : (s.value).val < (km 1000).val := h.1.1.2.2
    have b : (km 1000).val < (s.value).val := h.2.1.1.2.1
    omega

theorem strict_hole :
    ¬ lowStrict.band.Contains (km 1000) ∧ ¬ highStrict.band.Contains (km 1000) :=
  Band.strict_split_gap .none .none (km 1000)

/-! ### 3. Units: whole-KM classes read in fening -/

/-- "od 1.001,00 KM": adjacent to "do 1.000,00 KM" in whole KM, but in fening 1 000,50 KM is in
neither class. Whether the measure can take fening is a reading of the article, not a fact the
template decides. -/
def highWhole : ClassRule Case .fening .fening := { high with band := { lower := .atLeast (km 1001) } }

theorem fening_hole : ¬ low.band.Contains (km 1000 50) ∧ ¬ highWhole.band.Contains (km 1000 50) :=
  Band.gap_between .none .none (by decide) (by decide)

/-- On values in whole KM the same two classes leave no hole. -/
theorem whole_km_no_hole (c : Case) (h : c.value.val % 100 = 0) :
    low.band.Contains c.value ∨ highWhole.band.Contains c.value := by
  by_cases hc : c.value.val ≤ (km 1000).val
  · exact Or.inl ⟨trivial, hc⟩
  · refine Or.inr ⟨?_, trivial⟩
    show (km 1001).val ≤ c.value.val
    simp only [km] at hc ⊢
    omega

/-! ### 4. An exception removes the threshold case -/

theorem exception_not_genuine :
    ¬ GenuineConflictAt low.toNorm high.toNorm { value := km 1000, known := false } :=
  not_genuine_of_defeated (Or.inl ⟨unknown, List.Mem.head _, rfl⟩)

/-! ### 5. *Lex specialis* inside one act -/

/-- "Taksa iznosi 20,00 KM." (every value) -/
def general : ClassRule Case .fening .fening :=
  { source := src "čl. 2 st. 1", measure := Case.value, band := {}, outcome := km 20 }

/-- "Za vrijednost do 1.000,00 KM taksa iznosi 10,00 KM." -/
def special : ClassRule Case .fening .fening :=
  { source := src "čl. 2 st. 2", measure := Case.value, band := { upper := .atMost (km 1000) },
    outcome := km 10 }

theorem special_settled : Settled special.toNorm general.toNorm :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨trivial, trivial, trivial⟩,
      ⟨{ value := km 5000 }, ⟨trivial, trivial, trivial⟩, fun h => absurd h.2.2 (by decide)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- They collide at 500 KM, yet nowhere genuinely. -/
theorem special_collide : Collide special.toNorm general.toNorm { value := km 500 } :=
  ClassRule.collide (ClassRule.applies_of trivial ⟨trivial, by decide⟩ (fun _ h => nomatch h))
    (ClassRule.applies_of trivial ⟨trivial, trivial⟩ (fun _ h => nomatch h)) (by decide)

theorem special_not_genuine : ¬ GenuineConflict special.toNorm general.toNorm :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl special_settled) h

/-! ### 6. A floor above a ceiling -/

/-- A fictional severance case: completed years and the floor per year, in fening. -/
structure Severance where
  years : Nat
  perYear : Qty .fening

def sevSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "FIXTURE Zakon o radu", gazette := "fictional", article }

def floorOf (s : Severance) : Qty .fening := ⟨s.years * s.perYear.val⟩

/-- "najmanje … za svaku navršenu godinu rada" -/
def floorNorm : Norm Severance (Qty .fening) :=
  { source := sevSrc "čl. 5 st. 1", scope := fun _ => True, deontic := atLeast floorOf }

/-- "ne može biti veća od 6.000,00 KM" -/
def capNorm : Norm Severance (Qty .fening) :=
  { source := sevSrc "čl. 5 st. 2", scope := fun _ => True, deontic := atMost fun _ => km 6000 }

def longService : Severance := { years := 40, perYear := km 200 }

theorem floor_cap_conflict : GenuineConflict floorNorm capNorm :=
  genuine_of_one_act_same_scope (s := longService)
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      clash_atLeast_atMost (by decide)⟩
    rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Repaired: the cap applies only "osim ako je iznos iz stava 1. veći", i.e. it never goes below
the floor; written as a ceiling of max(floor, 6 000 KM). No genuine conflict. -/
def capFixed : Norm Severance (Qty .fening) :=
  { capNorm with deontic := atMost fun s => ⟨max (floorOf s).val (km 6000).val⟩ }

theorem floor_capFixed_no_conflict : ¬ GenuineConflict floorNorm capFixed :=
  not_genuine_of_no_clash fun s => not_clash_atLeast_atMost (show (floorOf s).val ≤ max _ _ from
    Nat.le_max_left _ _)

/-! ### 7. Two maximum deadlines -/

structure Notice where
  event : Bool

/-- "najkasnije u roku od 15 dana" (law) -/
def notice15 : Norm Notice (Qty .calendarDay) :=
  { source := src "čl. 7", scope := fun n => n.event = true, deontic := atMost fun _ => days 15 }

/-- "odmah, a najkasnije u roku od sedam dana" (bylaw) -/
def notice7 : Norm Notice (Qty .calendarDay) :=
  { source := { src "čl. 3" with rank := .bylaw, act := "FIXTURE Odluka" }, scope := fun n => n.event = true,
    deontic := atMost fun _ => days 7 }

/-- Notifying on day 7 meets both: no conflict, whatever the ranks. -/
theorem two_ceilings_no_conflict : ¬ GenuineConflict notice15 notice7 :=
  not_genuine_of_no_clash fun s => not_clash_atMost_atMost _ _ s

/-! ### 8. A permitted period against a required one -/

structure Appeal where
  firstInstance : Bool

/-- "Žalba se može izjaviti u roku od 15 dana" (law) -/
def appealLaw : Norm Appeal (Qty .calendarDay) :=
  { source := src "čl. 9", scope := fun a => a.firstInstance = true, deontic := mayUpTo fun _ => days 15 }

/-- "Žalba se izjavljuje u roku od osam dana" (bylaw) -/
def appealBylaw : Norm Appeal (Qty .calendarDay) :=
  { source := { src "čl. 4" with rank := .bylaw, act := "FIXTURE Pravilnik" },
    scope := fun a => a.firstInstance = true, deontic := atMost fun _ => days 8 }

theorem permission_conflict : GenuineConflict appealLaw appealBylaw :=
  ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      clash_mayUpTo_atMost (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Repaired: the bylaw gives 15 days too. -/
def appealBylawFixed : Norm Appeal (Qty .calendarDay) :=
  { appealBylaw with deontic := atMost fun _ => days 15 }

theorem permission_fixed_no_conflict : ¬ GenuineConflict appealLaw appealBylawFixed :=
  not_genuine_of_no_clash fun _ => not_clash_mayUpTo_atMost (by decide)

/-! ### 9. Ranges -/

/-- Fines of 2.000–8.000 KM and 1.500–6.000 KM overlap: imposing 2.000–6.000 KM meets both. -/
example : ¬ Deontic.Clash (S := Unit) (within (fun _ => km 2000) (fun _ => km 8000))
    (within (fun _ => km 1500) (fun _ => km 6000)) () := by
  rw [clash_within_iff]; decide

/-- Fines of 300–1.200 KM and 2.000–10.000 KM for the same act: no fine meets both. -/
example : Deontic.Clash (S := Unit) (within (fun _ => km 300) (fun _ => km 1200))
    (within (fun _ => km 2000) (fun _ => km 10000)) () := by
  rw [clash_within_iff]; decide

/-- Two exact figures: the same figure never clashes, different ones do. -/
example : Deontic.Clash (S := Unit) (exactly fun _ => km 11250) (exactly fun _ => km 15000) () :=
  clash_exactly (by decide)

example : ¬ Deontic.Clash (S := Unit) (exactly fun _ => days 8) (exactly fun _ => days 8) () :=
  fun h => h (days 8) ⟨rfl, rfl⟩

/-- Clashes are symmetric, so a permission may be written on either side. -/
example : Deontic.Clash (S := Unit) (atMost fun _ => days 8) (mayUpTo fun _ => days 15) () :=
  (clash_comm _ _ _).1 (clash_mayUpTo_atMost (by decide))

end BihLaw.Patterns.Tests
