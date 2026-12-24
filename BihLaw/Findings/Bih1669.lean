import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1669: separation allowance (and lodging) of a civil servant living more than 70 km away who owns a dwelling at the place of work: due on the distance (Zakon o plaćama i naknadama u organima vlasti čl. 36 st. 1, 2) vs only with a declaration of owning none there (Uredba o naknadama koje nemaju karakter plaće čl. 3 st. 3)

Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10, 111/12, 20/17) and
Uredba o naknadama koje nemaju karakter plaće (Službene novine Federacije BiH 29/25, 48/25). Formalized in MH-1238.

The texts.
* Law čl. 36 st. 1: 'Rukovodeći državni službenici čije je mjesto prebivališta udaljeno više od 70 km od mjesta organa državne službe u
  kojem vrše službenu dužnost imaju pravo na naknadu troškova za odvojeni život od porodice i naknadu troškova smještaja u mjestu rada
  čiju visinu će svojim aktom urediti Vlada Federacije.' St. 2 gives the lodging costs to the other civil servants and the employees.
* Decree čl. 3 st. 1 gives the managing civil servant the separation allowance (250 KM), st. 2 everyone the lodging (611 KM). St. 3: 'Za
  ostvarivanje prava iz st. (1) i (2) ovog člana, državni službenik i namještenik podnose zahtjev i daju izjavu da u mjestu rada nemaju u
  vlasništvu stambenu jedinicu (kuću ili stan).'

Readings the proof rests on.
* The declaration is a condition of the right, not a form: whoever owns a dwelling there cannot truthfully give it, so the request is refused.
* 'Odvojeni život od porodice' is written into the law's scope as a fact (the person lives apart from the family), as the name of the
  allowance asks; so are lodging costs for the lodging allowance. Owning a flat excludes neither.
* The main theorem is on the separation allowance, which does not depend on where the person lodges. For the lodging the condition may only
  test whether there are costs; `conflict_lodging` therefore has an owner who does have them (the flat is let to others).

What does not decide it. The law is above the decree. Čl. 36 leaves the Government the amount, čl. 43 the procedure and the amount, 'u skladu sa
tim zakonskim odredbama'; neither lets it add a condition, so neither is a clause by which the law gives way.

The income census of čl. 42 (a separate law that was not found) is an exception to the law's norms; the witnesses are not excluded by it.
-/

namespace BihLaw.Findings.Bih1669

open BihLaw

/-- A civil servant or employee of a federal body who asks for one of the two allowances. -/
structure Applicant where
  /-- 'rukovodeći državni službenik' -/
  managing : Bool
  /-- distance of the 'mjesto prebivališta' from the place of the body -/
  residenceKm : Nat
  /-- lives apart from the family -/
  livesApart : Bool
  /-- has lodging costs at the place of work -/
  lodgingCosts : Bool
  /-- owns a house or flat at the place of work (decree čl. 3 st. 3) -/
  ownsDwelling : Bool
  /-- the income census of law čl. 42 excludes the person -/
  aboveCensus : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article }

def decreeSrc : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o naknadama koje nemaju karakter plaće",
    gazette := "Službene novine Federacije BiH 29/25, 48/25", article := "čl. 3 st. 3" }

/-- Law čl. 42 st. 1: 'Za korisnike naknada po ovom zakonu, oporezive naknade, osim plaće, uvjetovane su prihodovnim cenzusom.' -/
def census : Exception Applicant := { source := lawSrc "čl. 42 st. 1", holds := fun a => a.aboveCensus = true }

/-- Law čl. 36 st. 1 (quoted above), the separation allowance. Conditions encoded: a managing civil servant; residence more than 70 km away;
living apart from the family. Exception: `census`. Compliant: the allowance is granted. -/
def separationDue : Norm Applicant Bool :=
  { source := lawSrc "čl. 36 st. 1", enacted := 20100730,
    scope := fun a => a.managing = true ∧ 70 < a.residenceKm ∧ a.livesApart = true,
    exceptions := [census],
    deontic := .duty fun _ granted => granted = true }

/-- Law čl. 36 st. 1 and 2, the lodging costs, for every civil servant and employee. Conditions encoded: residence more than 70 km away;
lodging costs at the place of work. Exception: `census`. Compliant: the allowance is granted. -/
def lodgingDue : Norm Applicant Bool :=
  { source := lawSrc "čl. 36 st. 1, 2", enacted := 20100730,
    scope := fun a => 70 < a.residenceKm ∧ a.lodgingCosts = true,
    exceptions := [census],
    deontic := .duty fun _ granted => granted = true }

/-- Decree čl. 3 st. 3 (quoted above) for the rights of st. 1 and 2. Conditions encoded: residence more than 70 km away (st. 1, 2); a
dwelling owned at the place of work, so that the declaration cannot be given. Compliant: the allowance is not granted. -/
def refusedToOwner : Norm Applicant Bool :=
  { source := decreeSrc, enacted := 20250419,
    scope := fun a => 70 < a.residenceKm ∧ a.ownsDwelling = true,
    deontic := .duty fun _ granted => granted = false }

/-- A managing civil servant whose family home is 100 km away, who lives apart from the family and owns a flat in the town of the office. -/
def owner : Applicant :=
  { managing := true, residenceKm := 100, livesApart := true, lodgingCosts := false, ownsDwelling := true, aboveCensus := false }

/-- An employee from 100 km away who owns a flat there, let to others, and pays for lodging. -/
def ownerLodging : Applicant :=
  { managing := false, residenceKm := 100, livesApart := false, lodgingCosts := true, ownsDwelling := true, aboveCensus := false }

theorem not_census {a : Applicant} (h : a.aboveCensus = false) : ∀ e ∈ [census], ¬ e.holds a := by
  intro e he
  rw [List.mem_singleton] at he
  subst he
  exact fun h' => Bool.noConfusion (h.symm.trans h')

/-- The witness in words: a managing civil servant has the family home 100 km from the office, lives apart from the family, and owns a flat in
the town of the office. The law gives the separation allowance on the distance; the decree asks for a declaration this person cannot
truthfully give, and the request is refused. A bylaw against its law, and no clause by which either gives way. -/
theorem conflict : GenuineConflict separationDue refusedToOwner :=
  ⟨owner,
    ⟨⟨⟨rfl, (by decide : 70 < 100), rfl⟩, not_census rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨(by decide : 70 < 100), rfl⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the lodging costs of an owner who has them. -/
theorem conflict_lodging : GenuineConflict lodgingDue refusedToOwner :=
  ⟨ownerLodging,
    ⟨⟨⟨(by decide : 70 < 100), rfl⟩, not_census rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨(by decide : 70 < 100), rfl⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for a person who owns no dwelling there the two never collide. -/
theorem no_collision_without_dwelling (a : Applicant) (h : a.ownsDwelling = false) :
    ¬ Collide separationDue refusedToOwner a ∧ ¬ Collide lodgingDue refusedToOwner a :=
  ⟨fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2), fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)⟩

end BihLaw.Findings.Bih1669
