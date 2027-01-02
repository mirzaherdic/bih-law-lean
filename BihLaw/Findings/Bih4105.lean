import BihLaw.Findings.Bih4104

/-!
# BIH-4105: accreditation of a new higher education institution in Kanton Sarajevo: over at the latest four years after the work ruling (Zakon o visokom obrazovanju čl. 78 st. 1) vs the request may be filed up to five years after the permit (accreditation rulebook 48/23 čl. 10 st. 1)

Formalized in MH-3649.

* Law čl. 78 st. 1: 'Visokoškolska ustanova kojoj je izdato rješenje o ispunjavanju uvjeta za rad dužna je okončati postupak institucionalne akreditacije najkasnije četiri
  godine od dobivanja rješenja.'
* Rulebook čl. 10 st. 1: a new institution 'zahtjev za akreditaciju može podnijeti najranije tri godine, a najkasnije pet godina od dana dobijanja dozvole za rad.'

Both periods run from one day: the founding rulebook (46/23 čl. 14 st. 2) has the minister make the ruling 'odnosno' issue the licence. The conduct compared is only the day of the
request, so that an institution that files in time and lets the procedure drag on is no part of the collision.

**The reading taken.** The rulebook says the institution may file within these limits ('može podnijeti'), and its čl. 34 withdraws the permit only when the request is not filed 'u
propisanom roku'. So filing in the fifth year is allowed. Čl. 78 st. 1 covers an institution whose ruling is older than the law: it speaks of every institution 'kojoj je
izdato rješenje', and its čl. 173 to 178 make no exception (čl. 174 keeps the earlier rules for founding procedures already begun, not for accreditation). Both are inferences.

**The readings not taken**, each a control: the five years are an outer limit that allows nothing (`no_collision_if_only_a_limit`); čl. 78 reaches only rulings made under the
law of 2022, and then no case falls in the time for which the rulebook's text is known (`no_collision_if_only_new_rulings`); čl. 81 st. 2 makes the law give way
(`settled_if_law_yields`).
-/

namespace BihLaw.Findings.Bih4105

open BihLaw Bih4104

/-- A higher education institution with a ruling on the conditions for work, not yet accredited. -/
structure Institution where
  /-- Rulebook čl. 10 st. 2. -/
  newlyFounded : Bool
  /-- The month of the ruling, the 'dozvola za rad'. -/
  ruling : Nat
  /-- A procedure began before 17. 11. 2023 and goes on under the earlier rulebook (rulebook čl. 35 st. 1). -/
  underEarlierRulebook : Bool

/-- Law čl. 78 st. 1, quoted above. Condition: the ruling was given, and the four years end while the law is in force. The conduct is the month of the request. Compliant: not
after the end of the four years, since a procedure the request opens (čl. 79) cannot be over before it. This asks less than the article does. -/
def overInFourYears : Norm Institution Nat :=
  { source := lawSource "čl. 78 st. 1"
    enacted := 20220916
    scope := fun s => ym 2022 10 ≤ s.ruling + 48
    deontic := .duty fun s requested => requested ≤ s.ruling + 48 }

/-- Rulebook čl. 10 st. 1, quoted above. Conditions: a newly founded institution, no procedure under the earlier rulebook. Allowed: a request from the end of the third to the end of
the fifth year, on a day for which the rulebook's text is known. -/
def upToFiveYears : Norm Institution Nat :=
  { source := rulebookSource "čl. 10 st. 1"
    enacted := 20231117
    scope := fun s => s.newlyFounded = true ∧ s.underEarlierRulebook = false
    deontic := .permission fun s requested =>
      s.ruling + 36 ≤ requested ∧ requested ≤ s.ruling + 60 ∧ rulebookFrom ≤ requested ∧ requested ≤ knownUntil }

/-- A college with a ruling of 1. 6. 2020. -/
def college : Institution := { newlyFounded := true, ruling := ym 2020 6, underEarlierRulebook := false }

/-- **Witness**: the college files its first request on 1. 9. 2024, four years and three months after the ruling. The rulebook allows it until 1. 6. 2025; under the law the whole
procedure had to be over by 1. 6. 2024. -/
theorem conflict : GenuineConflict upToFiveYears overInFourYears :=
  ⟨college, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (by simp [overInFourYears, college, ym]), ym 2024 9,
      by simp [upToFiveYears, college, ym, rulebookFrom, knownUntil], by simp [overInFourYears, college, ym]⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- The law is the higher norm and the one to apply; that does not remove the collision. -/
theorem law_superior : PrevailsBy .superior overInFourYears upToFiveYears :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-! ## Controls -/

/-- The rulebook's sentence as two limits and no permission. -/
def onlyALimit : Norm Institution Nat :=
  { upToFiveYears with deontic := .duty fun s requested => s.ruling + 36 ≤ requested ∧ requested ≤ s.ruling + 60 }

/-- Then a request at the end of the third year honours both. -/
theorem no_collision_if_only_a_limit (s : Institution) : ¬ Collide onlyALimit overInFourYears s :=
  fun h => h.2.2 (s.ruling + 36) ⟨⟨Nat.le_refl _, by omega⟩, by show s.ruling + 36 ≤ s.ruling + 48; omega⟩

/-- Čl. 78 st. 1 only for rulings made while the law of 2022 is in force. -/
def onlyNewRulings : Norm Institution Nat :=
  { overInFourYears with scope := fun s => ym 2022 10 ≤ s.ruling }

/-- Then the four years never end before the amendments in 21/25, and nothing is shown. -/
theorem no_collision_if_only_new_rulings (s : Institution) : ¬ Collide upToFiveYears onlyNewRulings s := by
  rintro ⟨_, ⟨hs, _⟩, c, ⟨_, _, _, h4⟩, hn⟩
  have hs' : ym 2022 10 ≤ s.ruling := hs
  have hn' : ¬ c ≤ s.ruling + 48 := hn
  simp only [knownUntil, ym] at h4 hs'
  omega

/-- Čl. 81 st. 2 read as a clause by which the law gives way to the Ministry's time limits. -/
def lawYields : Norm Institution Nat :=
  { overInFourYears with yields := fun src => src.act = (rulebookSource "").act }

theorem settled_if_law_yields : Settled upToFiveYears lawYields :=
  settled_of_law_yields rfl rfl rfl id

end BihLaw.Findings.Bih4105
