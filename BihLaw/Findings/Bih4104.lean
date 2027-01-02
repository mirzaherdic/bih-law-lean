import BihLaw.Defeasible

/-!
# BIH-4104: a new higher education institution in Kanton Sarajevo: institutional accreditation within one year (Zakon o visokom obrazovanju čl. 49 st. 3) vs the request for it no earlier than three years after the work permit (accreditation rulebook 48/23 čl. 10 st. 1)

Formalized in MH-3649. It also holds the sources, the calendar and one lemma that BIH-4105 and BIH-4106 use.

* Law čl. 49, headed 'Obaveze novoosnovanih visokoškolskih ustanova', st. 3: 'Visokoškolska ustanova je u roku od godinu dana dužna izvršiti institucionalnu akreditaciju.'
* Law čl. 78 st. 1: the procedure is to be over 'najkasnije četiri godine od dobivanja rješenja'.
* Rulebook čl. 10 st. 1: a new institution 'zahtjev za akreditaciju može podnijeti najranije tri godine, a najkasnije pet godina od dana dobijanja dozvole za rad'.

**From when each period runs.** The three, four and five years run from the day the institution gets the ruling on the conditions for work, which the founding rulebook (46/23
čl. 14 st. 2) calls the licence. The one year has no start of its own. Read here: the entry in the Register, the only starting day čl. 49 names (st. 1). This is an
inference. The entry follows from the ruling (law čl. 47 st. 1), and the collision is there whenever it comes less than two years after it (`collide_of_registered`).

**The readings not taken**, each a control: the year runs only from the day the request is possible (`no_collision_if_year_runs_from_third`); čl. 78 st. 1 alone sets the time
limit for the first accreditation (`no_collision_if_only_art78`); čl. 81 st. 2 ('u skladu s rokovima utvrđenim aktima koje donose Agencija i Ministarstvo') makes čl. 49
give way to the rulebook (`settled_if_law_yields`). The last is not taken because čl. 81 st. 2 speaks of the day of the request, and as a priority clause it would leave
čl. 49 st. 3 and čl. 78 st. 1 without effect.
-/

namespace BihLaw.Findings.Bih4104

open BihLaw

/-! ## Shared with BIH-4105 and BIH-4106 -/

/-- Months are numbered; every event is put on the first day of its month. -/
def ym (year month : Nat) : Nat := 12 * year + month

/-- The rulebook is in force from 17. 11. 2023; the first first-of-month after it. -/
def rulebookFrom : Nat := ym 2023 12

/-- Its text is known only up to the amendments in 21/25 (29. 5. 2025); the last first-of-month before them. -/
def knownUntil : Nat := ym 2025 5

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw, act := "Pravilnik o akreditaciji visokoškolskih ustanova i studijskih programa",
    gazette := "Službene novine Kantona Sarajevo 48/23", article }

/-- A law that gives way to a bylaw by its own clause is settled under it: the clause decides, and nothing points back. -/
theorem settled_of_law_yields {S C : Type} {bylaw law : Norm S C} (hb : bylaw.source.rank = .bylaw) (hl : law.source.rank = .law)
    (hy : law.yields bylaw.source) (hby : ¬ bylaw.yields law.source) : Settled bylaw law := by
  have hne : law.source.rank ≠ bylaw.source.rank := by rw [hb, hl]; exact fun h => Rank.noConfusion h
  refine ⟨⟨.express, rfl, Or.inl hy⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact hne hp.2.1
  | posterior => exact hne hp.2.1
  | superior => exact hp.2 hy
  | express => exact hp.elim hby fun h => hne h.2.2

/-! ## The finding -/

/-- A higher education institution with a ruling on the conditions for work. -/
structure Institution where
  /-- 'Prvi put osnovana', with the status of a legal person (rulebook čl. 10 st. 2; the law's heading 'novoosnovanih'). -/
  newlyFounded : Bool
  /-- The month of the ruling, the 'dozvola za rad'. -/
  permit : Nat
  /-- The month of the entry in the Register. -/
  registered : Nat
  /-- A procedure for its accreditation began before 17. 11. 2023 and goes on under the earlier rulebook (rulebook čl. 35 st. 1). -/
  underEarlierRulebook : Bool

/-- When the institution files its request and when the procedure ends with accreditation. -/
structure Course where
  requested : Nat
  accredited : Nat

/-- Law čl. 49 st. 3, quoted above. Conditions: a newly founded institution, entered in the Register while the law is in force (from 16. 9. 2022). Compliant: accredited within a
year of the entry, by a procedure that its own request opens (čl. 79 st. 1, 2). -/
def withinOneYear : Norm Institution Course :=
  { source := lawSource "čl. 49 st. 3"
    enacted := 20220916
    scope := fun s => s.newlyFounded = true ∧ ym 2022 10 ≤ s.registered
    deontic := .duty fun s c => c.requested ≤ c.accredited ∧ c.accredited ≤ s.registered + 12 }

/-- Rulebook čl. 10 st. 1, 'najranije tri godine … od dana dobijanja dozvole za rad'. Conditions: a newly founded institution, no procedure under the earlier rulebook, and the law's
year falls in the time for which the rulebook's text is known. Compliant: no request before three years have passed. -/
def notBeforeThreeYears : Norm Institution Course :=
  { source := rulebookSource "čl. 10 st. 1"
    enacted := 20231117
    scope := fun s => s.newlyFounded = true ∧ s.underEarlierRulebook = false ∧ rulebookFrom ≤ s.permit ∧ s.registered + 12 ≤ knownUntil
    deontic := .duty fun s c => s.permit + 36 ≤ c.requested }

/-- Wherever both apply and the entry came less than two years after the permit, nothing honours both. -/
theorem collide_of_registered {s : Institution} (ha : withinOneYear.applies s) (hb : notBeforeThreeYears.applies s)
    (h : s.registered < s.permit + 24) : Collide withinOneYear notBeforeThreeYears s := by
  refine ⟨ha, hb, ?_⟩
  rintro c ⟨⟨h1, h2⟩, h3⟩
  have h3' : s.permit + 36 ≤ c.requested := h3
  omega

/-- A college that gets its permit and is entered in the Register on 1. 12. 2023. -/
def college : Institution :=
  { newlyFounded := true, permit := ym 2023 12, registered := ym 2023 12, underEarlierRulebook := false }

theorem unsettled : ¬ Settled withinOneYear notBeforeThreeYears ∧ ¬ Settled notBeforeThreeYears withinOneYear :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id

/-- **Witness**: the college must be accredited by 1. 12. 2024 and may not ask for it before 1. 12. 2026. It is new, so both articles speak of it; on 1. 12. 2024 the rulebook
still had the text read here. -/
theorem conflict : GenuineConflict withinOneYear notBeforeThreeYears :=
  ⟨college, collide_of_registered (Norm.applies_of_no_exceptions rfl (by simp [withinOneYear, college, ym]))
    (Norm.applies_of_no_exceptions rfl (by simp [notBeforeThreeYears, college, ym, rulebookFrom, knownUntil])) (by decide), unsettled⟩

/-- The law is the higher norm and the one to apply; that does not remove the collision. -/
theorem law_superior : PrevailsBy .superior withinOneYear notBeforeThreeYears :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-! ## Controls: the readings not taken -/

/-- The year runs only from the day the request becomes possible. -/
def yearFromThird : Norm Institution Course :=
  { withinOneYear with deontic := .duty fun s c => c.requested ≤ c.accredited ∧ c.accredited ≤ s.permit + 36 + 12 }

theorem no_collision_if_year_runs_from_third (s : Institution) : ¬ Collide yearFromThird notBeforeThreeYears s :=
  fun h => h.2.2 ⟨s.permit + 36, s.permit + 48⟩ ⟨⟨by simp, Nat.le_refl _⟩, Nat.le_refl (s.permit + 36)⟩

/-- Čl. 78 st. 1 is the only time limit for the first accreditation: four years from the ruling. -/
def onlyArt78 : Norm Institution Course :=
  { withinOneYear with
    source := lawSource "čl. 78 st. 1"
    deontic := .duty fun s c => c.requested ≤ c.accredited ∧ c.accredited ≤ s.permit + 48 }

theorem no_collision_if_only_art78 (s : Institution) : ¬ Collide onlyArt78 notBeforeThreeYears s :=
  fun h => h.2.2 ⟨s.permit + 36, s.permit + 48⟩ ⟨⟨by simp, Nat.le_refl _⟩, Nat.le_refl (s.permit + 36)⟩

/-- Čl. 81 st. 2 read as a clause by which the law gives way to the Ministry's time limits. -/
def lawYields : Norm Institution Course :=
  { withinOneYear with yields := fun src => src.act = (rulebookSource "").act }

theorem settled_if_law_yields : Settled notBeforeThreeYears lawYields :=
  settled_of_law_yields rfl rfl rfl id

end BihLaw.Findings.Bih4104
