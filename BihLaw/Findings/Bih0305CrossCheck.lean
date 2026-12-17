import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0305, cross-check (MH-492)

Second formalization, written without reading `BihLaw.Findings.Bih0305` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23, 59/26
applied by hand; none of the amending acts touches čl. 97) and
`corpus/rs/pravilnik-o-upisu-i-nacinu-polaganja-ispita-vanrednih-ucenika/` (98/19, unamended).

**The law.** Zakon o srednjem obrazovanju i vaspitanju, čl. 97 (part-time education):

* st. 1: "Vanredni učenik je učenik koji savladava nastavni plan i program, odnosno stiče srednje
  obrazovanje bez redovnog pohađanja nastave, putem polaganja ispita."
* st. 3 tač. 1: "Izuzetno, osim lica iz stava 2. ovog člana, pravo na vanredno obrazovanje mogu steći i
  sljedeća lica: 1) redovan učenik koji u toku školske godine odluči da pređe na vanredno obrazovanje".
* st. 12: "Učenik iz stava 3. tačka 1) ovog člana ne može nastaviti redovno obrazovanje."

**The bylaw.** Правилник о упису и начину полагања испита ванредних ученика (98/19), adopted under
čl. 98 st. 5 of the law:

* čl. 1: it governs "упис и начин полагања испита ванредних ученика у средњој школи".
* čl. 2 st. 3 tač. 1 repeats the law's st. 3 tač. 1 word for word: "редован ученик који у току школске
  године одлучи да пређе на ванредно образовање".
* čl. 2 st. 4: "Ученик може у току једне школске године једном промијенити статус ученика."

**The collision.** A regular pupil who moved to part-time education during school year N (st. 3
tač. 1) and in school year N + 1 has not changed status yet. For a part-time pupil the only change of
status there is is back to regular education. The bylaw allows that one change in N + 1; čl. 97 st. 12
forbids the pupil to continue regular education, without limit of time. A law and a bylaw of one legal
order, the bylaw names no clause it yields to and the law none either: `superior` tells which to
apply (the law) but no reconciling rule settles it (`unsettled_of_rank_ne`).

**Readings.**

* "promijeniti status učenika" covers both directions (regular → part-time and part-time → regular):
  the bylaw speaks of the pupil's status without a direction, and its čl. 2 st. 2 and st. 3 define
  part-time status as the other status a pupil may have. Read as a limit only ("at most once a year",
  no permission of its own), the bylaw would allow nothing the law forbids and there would be no
  conflict; the claim's kind (permission conflict) takes the permissive reading, as do we.
* Within school year N itself the pupil has already changed status once, so the bylaw allows no second
  change then; the witness is therefore placed in the following school year. The law's "ne može
  nastaviti redovno obrazovanje" has no time limit, so it still governs then.
* The conduct type has only the return to regular education; the move from regular to part-time is
  not modelled. The bylaw's scope is therefore written for part-time pupils only (the only ones whose
  change of status is that return), a restriction of the model that matters for no priority rule here
  (specialis does not reach across ranks).
* Nothing else in the law or the bylaw limits the return (čl. 97, 98 and 100 of the law and the bylaw's
  čl. 1–15 read); the age limit of čl. 97 st. 2 concerns who becomes a part-time pupil, not who returns.
-/

namespace BihLaw.Findings.Bih0305CrossCheck

open BihLaw

/-- A secondary-school pupil at the start of a school year. -/
structure Situation where
  /-- the pupil was a regular pupil who, during a school year, decided to move to part-time
  education (law čl. 97 st. 3 tač. 1; bylaw čl. 2 st. 3 tač. 1) -/
  movedDuringYear : Bool
  /-- the pupil now has the status of a part-time pupil (law čl. 97 st. 1; bylaw čl. 2 st. 1) -/
  partTime : Bool
  /-- changes of status the pupil has already made in the current school year (bylaw čl. 2 st. 4) -/
  changesThisYear : Nat
  deriving Repr, DecidableEq

/-- What the pupil does: return to (continue) regular education, or not. -/
structure Conduct where
  returnsToRegular : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def bylawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о упису и начину полагања испита ванредних ученика",
    gazette := "Službeni glasnik Republike Srpske 98/19", article }

/-- Law čl. 97 st. 12: "Učenik iz stava 3. tačka 1) ovog člana ne može nastaviti redovno
obrazovanje." Condition: the pupil is one of st. 3 tač. 1 ("redovan učenik koji u toku školske godine
odluči da pređe na vanredno obrazovanje"). Duty (a prohibition): no return to regular education. -/
def noReturn : Norm Situation Conduct :=
  { source := lawSrc "čl. 97 st. 12",
    scope := fun s => s.movedDuringYear = true,
    deontic := .duty fun _ c => c.returnsToRegular = false }

/-- Bylaw čl. 2 st. 4: "Ученик може у току једне школске године једном промијенити статус ученика."
Condition: a pupil who has not yet changed status in the current school year; for the conduct modelled,
a part-time pupil (whose change of status is the return to regular education). Permission: the change,
i.e. the return. -/
def oneChange : Norm Situation Conduct :=
  { source := bylawSrc "čl. 2 st. 4",
    scope := fun s => s.partTime = true ∧ s.changesThisYear = 0,
    deontic := .permission fun _ c => c.returnsToRegular = true }

/-- The witness: a pupil who moved from regular to part-time education during the previous school
year and has made no change of status in the current one. -/
def witness : Situation :=
  { movedDuringYear := true, partTime := true, changesThisYear := 0 }

theorem collide : Collide oneChange noReturn witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  exact ⟨⟨true⟩, rfl, by decide⟩

/-- A regular pupil who moved to part-time education during school year N, in school year N + 1 before
any change of status: the bylaw (čl. 2 st. 4) allows the one change of status of that year, the return
to regular education; the law (čl. 97 st. 12) forbids the pupil to continue regular education. A bylaw
against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict oneChange noReturn :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- `superior` names the law as the norm to apply: the bylaw's permission is unlawful where they
collide. -/
theorem law_prevails : Prevails noReturn oneChange witness :=
  (superior_beats_posterior (a := noReturn) (b := oneChange) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

end BihLaw.Findings.Bih0305CrossCheck
