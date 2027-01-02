import BihLaw.Defeasible

/-!
# BIH-4427, cross-check (MH-3956)

Second formalization, written without reading `BihLaw.Findings.Bih4427` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3956 and the texts in `corpus/`.

**Kanton 10, čl. 32.** St. 1: "Pravo na novčanu naknadu stječe neuposlena osoba ako se prijavi i podnese zahtjev u roku od
30 dana od dana prestanka radnog odnosa, odnosno dana odjave obrta ili djelatnosti." St. 2: who misses the time "iz
opravdanih razloga" may claim within 30 days of the end of the reason. St. 3: the only such reason is "privremena
spriječenost za rad". St. 4: "Novčana naknada pripada neuposlenoj osobi od prvog dana po prestanku radnog odnosa, ako
podnese zahtjev za novčanu naknadu u roku iz st. 1. i 2. ovog članka." Nothing follows on a later claim.

**FBiH, čl. 33.** St. 1 to 4 say the same. St. 5: "Ako nezaposlena osoba podnese zahtjev nakon roka iz st. 1. i 2. ovog
člana novčana naknada joj pripada od dana podnošenja zahtjeva pa do isteka vremena za koje bi joj pripadalo pravo na novčanu
naknadu." St. 6: nothing is due on a claim after that time has run out.

**One body.** The canton's employment service decides on the benefit under both laws (K10 čl. 8 st. 1 f, čl. 34 st. 1;
FBiH čl. 8 st. 4 f, čl. 35 st. 1), and there is one benefit for one loss of work.

**Reading.** Čl. 32 st. 1 of the canton makes the timely claim a condition of gaining the right ("stječe … ako"); st. 2 opens
one way out, and st. 4 ties payment to these two times. A claim outside both gains nothing. The federal st. 1 has the same
words beside st. 5, so the words could be read as leaving late claims open: that reading is a control.
-/

namespace BihLaw.Findings.Bih4427CrossCheck

open BihLaw

/-- A claim for the unemployment benefit at the service in Kanton 10. Days are counted from the end of the employment
relationship (or the signing off of the craft business or activity): day 1 is the first day after it. -/
structure Situation where
  /-- an unemployed person under čl. 3 of both laws, living in Kanton 10 (K10 čl. 31, FBiH čl. 32) -/
  unemployed : Bool
  /-- "najmanje osam mjeseci rada" when the employment ended (K10 čl. 27 st. 1, FBiH čl. 29 st. 1) -/
  eightMonthsWorked : Bool
  /-- contributed knowingly to the end of the employment, or left without a justified reason (K10 čl. 35, FBiH čl. 36) -/
  excluded : Bool
  /-- the day of registering and filing the claim -/
  claimDay : Nat
  /-- "privremena spriječenost za rad" made the person miss the 30 days (st. 2 and 3 of both articles) -/
  prevented : Bool
  /-- the day that reason ended -/
  preventedUntil : Nat
  /-- days for which the benefit would be due on a claim in time (K10 čl. 29, FBiH čl. 30 st. 2) -/
  fullDays : Nat

/-- "u roku iz st. 1. i 2.": within 30 days, or, after a justified reason, within 30 days of its end. -/
def InTime (s : Situation) : Prop :=
  s.claimDay ≤ 30 ∨ (s.prevented = true ∧ s.claimDay ≤ s.preventedUntil + 30)

/-- The other conditions of the benefit, the same in both laws. -/
def Otherwise (s : Situation) : Prop :=
  s.unemployed = true ∧ s.eightMonthsWorked = true ∧ s.excluded = false

/-- K10 čl. 32 st. 1, with st. 2 to 4: on a claim outside both times the right is not gained and nothing is due. The
conduct is the number of days for which the service grants the benefit (0: it refuses). -/
def cantonRefuses : Norm Situation Nat :=
  { source :=
      { jurisdiction := .canton "10", rank := .law,
        act := "Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije",
        gazette := "Narodne novine Hercegbosanske županije 1/13", article := "čl. 32 st. 1, 4" },
    scope := fun s => Otherwise s ∧ ¬ InTime s,
    deontic := .duty fun _ d => d = 0 }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba",
    gazette := "Službene novine Federacije BiH 41/01, 22/05, 9/08", article := article }

/-- FBiH čl. 33 st. 5: on a claim outside both times the benefit is due from the day of the claim to the end of the time for
which it would have been due. St. 6 is the exception. -/
def federalGrants : Norm Situation Nat :=
  { source := federalSource "čl. 33 st. 5",
    scope := fun s => Otherwise s ∧ ¬ InTime s,
    exceptions := [{ source := federalSource "čl. 33 st. 6", holds := fun s => s.fullDays < s.claimDay }],
    deontic := .duty fun s d => d = s.fullDays + 1 - s.claimDay }

theorem federal_applies {s : Situation} (h : Otherwise s) (hl : ¬ InTime s) (ht : s.claimDay ≤ s.fullDays) :
    federalGrants.applies s := by
  refine ⟨⟨h, hl⟩, ?_⟩
  intro e he
  have h' := List.mem_singleton.mp he
  subst h'
  exact Nat.not_lt.mpr ht

/-- Every late claim without a justified reason, made before the time of the benefit has run out, meets both. -/
theorem collide_of_late {s : Situation} (h : Otherwise s) (hl : ¬ InTime s) (ht : s.claimDay ≤ s.fullDays) :
    Collide cantonRefuses federalGrants s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h, hl⟩, federal_applies h hl ht, ?_⟩
  intro d ⟨h1, h2⟩
  have h1' : d = 0 := h1
  have h2' : d = s.fullDays + 1 - s.claimDay := h2
  omega

/-- A worker with seven years at work was laid off, has the benefit for six months (180 days here) and claims it on day 45
without having been ill. -/
def witness : Situation :=
  { unemployed := true, eightMonthsWorked := true, excluded := false, claimDay := 45,
    prevented := false, preventedUntil := 0, fullDays := 180 }

theorem witness_late : ¬ InTime witness := by unfold InTime witness; decide

/-- The worker claims on day 45, with no illness that excuses the delay. Under the canton's law the right is not gained and
the service must refuse; under the federal law the same service owes the benefit from day 45 to day 180. Neither law gives
way to the other, and they belong to different legal orders. -/
theorem conflict : GenuineConflict cantonRefuses federalGrants :=
  ⟨witness, collide_of_late ⟨rfl, rfl, rfl⟩ witness_late (by decide),
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- No collision on a claim in time, also after a justified reason. -/
theorem none_in_time (s : Situation) (h : InTime s) : ¬ GenuineConflictAt cantonRefuses federalGrants s :=
  fun hg => hg.1.1.1.2 h

/-- None once the time of the benefit has run out (FBiH čl. 33 st. 6): both laws give nothing. -/
theorem none_after_expiry (s : Situation) (h : s.fullDays < s.claimDay) :
    ¬ GenuineConflictAt cantonRefuses federalGrants s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, h⟩)

/-- A reading not taken: the canton's article only says what a claim in time brings and is silent on a later one, so that
čl. 33 st. 5 fills the gap. Then the canton's norm governs claims in time only and nothing collides. Against it: st. 1
answers the question itself, for it makes the claim in time a condition of gaining the right. The federal st. 5 departs from
the same st. 1, and the canton's article has no such departure; it repeats st. 1 to 4 of the federal one and leaves out st. 5
and 6. St. 2 decides less: on this reading it would still bring the benefit from the first day (st. 4). (This comment was
corrected after the comparison; the norms and theorems were not changed.) -/
theorem none_if_silent_on_late_claims :
    ¬ GenuineConflict { cantonRefuses with
      scope := fun s => Otherwise s ∧ InTime s, deontic := .duty fun s d => d = s.fullDays } federalGrants :=
  fun ⟨_, hg⟩ => hg.1.2.1.1.2 hg.1.1.1.2

/-- K10 čl. 54 ends on the canton's territory the application of the old law of 11/99 "te drugih propisa i odluka iz oblasti
upošljavanja". Even read as a clause against the federal law it settles nothing: a canton's law has no such power over another
legal order. -/
theorem genuine_with_clause_of_cl54 :
    GenuineConflict { cantonRefuses with overrides := fun _ => True } federalGrants :=
  ⟨witness, collide_of_late ⟨rfl, rfl, rfl⟩ witness_late (by decide),
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4427CrossCheck
