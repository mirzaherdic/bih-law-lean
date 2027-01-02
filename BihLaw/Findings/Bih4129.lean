import BihLaw.Findings.Bih2507

/-!
# BIH-4129: a municipal social protection service that denies a parent caregiver their rights: the 'nadležni prvostepeni organ' is fined 10.000 to 15.000 KM (FBiH Zakon o roditeljima njegovateljima čl. 28 st. 1) vs a municipality cannot be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-3660; twin of BIH-2507, whose module holds the situation type, the two rules of the misdemeanour law ("ZP") with the clause of čl. 113 st. 2, and
the grounds for who bears the fine. Zakon o roditeljima njegovateljima u Federaciji Bosne i Hercegovine ("the Law"): Službene novine Federacije BiH 75/21
(22. 9. 2021), in force on the eighth day, 30. 9. 2021, applied from three months later (čl. 30).

* Law čl. 28, title: 'Prekršajne odredbe za prekršaj nadležnog prvostepenog organa'. St. 1: 'Novčanom kaznom od 10.000,00 do 15.000,00 KM kaznit će se
  nadležni prvostepeni organ ako: … b) korisniku, suprotno odredbama ovog zakona, uskrati ili ograniči prava koja mu pripadaju'. St. 2 fines the
  responsible person in that body apart; it is not affected.
* Law čl. 15 st. 1: 'u prvom stepenu rješava centar za socijalni rad, odnosno općinska služba za socijalnu zaštitu'.
* ZP čl. 10, čl. 2 st. 6, čl. 113 st. 2: quoted in `BihLaw.Findings.Bih2507`.

The words are those of BIH-2507 on every point that decided it: the body is fined, not a 'pravno lice'; the article on competence names the municipal service as
one of the bodies; and no word limits the fine to bodies with legal personality. The title of čl. 28 goes further and calls the act the misdemeanour of that body.
So the same answer: the fine falls on the municipality, which ZP čl. 10 excludes (`conflict`), or on the service itself, which ZP čl. 2 st. 6 excludes
(`conflict_service_itself`). Reading not taken: only bodies that are legal persons (`no_collision_if_only_persons`).

**Priority.** The Law is later and has no clause on other laws (čl. 1; čl. 14 is on administrative procedure only); the clause of ZP čl. 113 st. 2 points to the ZP.
The rules point opposite ways (`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113": a federal law later than 63/14). Neither norm is the narrower.
Without that clause, or if it did not reach later laws, the Law would prevail (`settled_without_clause`).
-/

namespace BihLaw.Findings.Bih4129

open BihLaw.Findings.Bih2507 (Body Bearer Case Decision excluded notLiable noPerson witness)

/-- Law čl. 28 st. 1 tač. b with čl. 15 st. 1 (quoted above). Conditions: a first-instance body, a right that belongs to the beneficiary, culpably denied
or limited contrary to the Law. Compliant: a fine of 10.000 to 15.000 KM. -/
def fineOwed : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o roditeljima njegovateljima u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 75/21", article := "čl. 28 st. 1 tač. b, čl. 15 st. 1" }
    enacted := 20210930
    scope := fun c => c.body ≠ none ∧ c.rightExists = true ∧ c.denied = true
    deontic := .duty fun _ d => ∃ x, d = .fined x ∧ 10000 ≤ x ∧ x ≤ 15000 }

theorem later (b : Bearer) (art : String) : PrevailsBy .posterior fineOwed (excluded b art) :=
  ⟨rfl, rfl, (by decide : "Zakon o roditeljima njegovateljima u Federaciji Bosne i Hercegovine" ≠ "Zakon o prekršajima"),
    (by decide : 0 < 20140814), (by decide : 20140814 < 20210930)⟩

theorem unsettled (b : Bearer) (art : String) :
    ¬ Settled fineOwed (excluded b art) ∧ ¬ Settled (excluded b art) fineOwed :=
  ⟨fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩), fun h => h.2 .posterior (later b art)⟩

theorem conflict_of (b : Bearer) (art : String) : GenuineConflict fineOwed (excluded b art) :=
  ⟨witness b,
    ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Option.noConfusion h, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩,
    unsettled b art⟩

/-- The witness in words: a municipal service refuses the status of parent caregiver, and with it the monthly allowance, to a parent who meets the conditions,
so čl. 28 st. 1 has the first-instance body fined. The legal person is the municipality, which ZP čl. 10 says cannot be liable. -/
theorem conflict : GenuineConflict fineOwed notLiable := conflict_of _ _

/-- The same if the fine is taken to fall on the service itself: ZP čl. 2 st. 6 knows no such offender. -/
theorem conflict_service_itself : GenuineConflict fineOwed noPerson := conflict_of _ _

/-- Control: a centre for social work with its own legal personality can be fined. -/
theorem no_collision_institution (c : Case) (h : c.bearer = .institution) :
    ¬ Collide fineOwed notLiable c ∧ ¬ Collide fineOwed noPerson c :=
  ⟨fun ⟨_, h2, _⟩ => Bearer.noConfusion (h.symm.trans h2.1), fun ⟨_, h2, _⟩ => Bearer.noConfusion (h.symm.trans h2.1)⟩

/-- The reading not taken: čl. 28 st. 1 reaches only first-instance bodies that are legal persons of their own. -/
def fineOwedOnlyPersons : Norm Case Decision :=
  { fineOwed with scope := fun c => fineOwed.scope c ∧ c.bearer = .institution }

theorem no_collision_if_only_persons (c : Case) :
    ¬ Collide fineOwedOnlyPersons notLiable c ∧ ¬ Collide fineOwedOnlyPersons noPerson c :=
  ⟨fun ⟨h1, h2, _⟩ => Bearer.noConfusion (h1.1.2.symm.trans h2.1), fun ⟨h1, h2, _⟩ => Bearer.noConfusion (h1.1.2.symm.trans h2.1)⟩

/-- Neither norm is the narrower: a centre's misdemeanour, and a municipality's outside the Law. -/
theorem not_special : ¬ MoreSpecific fineOwed notLiable ∧ ¬ MoreSpecific notLiable fineOwed :=
  ⟨not_moreSpecific_of (t := ⟨some .centre, .institution, true, true⟩) ⟨fun h => Option.noConfusion h, rfl, rfl⟩
      (fun h => Bearer.noConfusion h),
    not_moreSpecific_of (t := ⟨none, .municipality, true, true⟩) rfl (fun h => h.1 rfl)⟩

/-- Control: without the clause of ZP čl. 113 st. 2 the later Law would prevail and the pair would be settled. -/
theorem settled_without_clause : Settled fineOwed { notLiable with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, later .municipality "čl. 10"⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special.2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide : ¬ (20210930 < 20140814))
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide : ¬ Rank.Above .law .law)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4129
