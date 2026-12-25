import BihLaw.Defeasible

/-!
# BIH-1669, cross-check (MH-1501)

FBiH Zakon o plaćama i naknadama u organima vlasti čl. 36 st. 1 and 2 (lodging costs, and for managing civil servants also
separation costs, when the residence is more than 70 km away) against the Uredba o naknadama koje nemaju karakter plaće
čl. 3 st. 3 (only with a declaration of owning no dwelling at the place of work). Written from the claim and the corpus
text, before the first module was opened.

**'Naknada troškova'.** The law reimburses costs, so they must exist. Somebody who lives in their own dwelling at the place
of work may have no lodging costs, and for that person the decree would take nothing away. Here the costs are a condition
of the law's norm, and the witness has them although owning a dwelling (it is let, or unfit to live in). The separation
costs of a managing civil servant do not depend on owning a dwelling at all.

**The Government's power.** Čl. 36 leaves it the amount ('čiju visinu će svojim aktom urediti'), čl. 43 'postupak ostvarivanja
prava na naknade i visinu tih naknada, u skladu sa tim zakonskim odredbama'. A request and a declaration are procedure;
that an owner cannot get the allowance is a further condition of the right, which neither article leaves to it.
-/

namespace BihLaw.Findings.Bih1669CrossCheck

open BihLaw

/-- One official of a federal civil service body, and the request for the allowances. -/
structure Request where
  /-- civil servant or employee of a federal ministry, administration or administrative organisation (law čl. 2 tač. 4;
  decree čl. 1) -/
  civilServantOrEmployee : Bool
  /-- 'rukovodeći državni službenik' -/
  managing : Bool
  /-- from the residence to the place of the body, in metres -/
  distanceM : Nat
  /-- lives apart from the family because of the service, with the costs of it -/
  separationCosts : Bool
  /-- has costs of lodging at the place of work -/
  lodgingCosts : Bool
  /-- submitted a request -/
  requested : Bool
  /-- owns a house or flat at the place of work -/
  ownsDwellingThere : Bool
  /-- gave the declaration of owning none -/
  declaredNoDwelling : Bool
  /-- the budget has funds (law čl. 3 tač. 3) -/
  fundsPlanned : Bool
  /-- the income census of the law's čl. 42 bars the allowances -/
  censusBars : Bool
  deriving DecidableEq, Repr

/-- What the head of the body grants. -/
structure Ruling where
  separation : Bool
  lodging : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17"
    article := article }

def decreeSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uredba o naknadama koje nemaju karakter plaće"
    gazette := "Službene novine Federacije BiH 29/25, 48/25"
    article := article }

/-- Čl. 42 st. 1: 'oporezive naknade, osim plaće, uvjetovane su prihodovnim cenzusom'. -/
def census : Exception Request :=
  { source := lawSrc "čl. 42 st. 1", holds := fun s => s.censusBars = true }

/-- Law čl. 36 st. 1: 'Rukovodeći državni službenici čije je mjesto prebivališta udaljeno više od 70 km od mjesta organa
državne službe u kojem vrše službenu dužnost imaju pravo na naknadu troškova za odvojeni život od porodice i naknadu
troškova smještaja u mjestu rada čiju visinu će svojim aktom urediti Vlada Federacije.' -/
def managingRight : Norm Request Ruling :=
  { source := lawSrc "čl. 36 st. 1"
    enacted := 20100730
    scope := fun s => s.civilServantOrEmployee = true ∧ s.managing = true ∧ 70000 < s.distanceM ∧
      s.separationCosts = true ∧ s.lodgingCosts = true ∧ s.requested = true ∧ s.fundsPlanned = true
    exceptions := [census]
    deontic := .duty fun _ c => c.separation = true ∧ c.lodging = true }

/-- Law čl. 36 st. 2: 'Državni službenici i namještenici čije je mjesto prebivališta udaljeno više od 70 km od mjesta
organa državne službe u kojem vrše službenu dužnost imaju pravo na naknadu troškova smještaja u mjestu rada …'. -/
def lodgingRight : Norm Request Ruling :=
  { source := lawSrc "čl. 36 st. 2"
    enacted := 20100730
    scope := fun s => s.civilServantOrEmployee = true ∧ 70000 < s.distanceM ∧ s.lodgingCosts = true ∧
      s.requested = true ∧ s.fundsPlanned = true
    exceptions := [census]
    deontic := .duty fun _ c => c.lodging = true }

/-- Decree čl. 3 st. 3: 'Za ostvarivanje prava iz st. (1) i (2) ovog člana, državni službenik i namještenik podnose zahtjev i
daju izjavu da u mjestu rada nemaju u vlasništvu stambenu jedinicu (kuću ili stan). O zahtjevu rješenjem odlučuje
rukovodilac organa državne službe.' St. 1 and 2 are the separation and the lodging allowance beyond 70 km. Without the
declaration neither right is exercised, so neither is granted. -/
def declarationNeeded : Norm Request Ruling :=
  { source := decreeSrc "čl. 3 st. 3"
    enacted := 20250419
    scope := fun s => s.civilServantOrEmployee = true ∧ 70000 < s.distanceM ∧ s.requested = true ∧
      s.declaredNoDwelling = false
    deontic := .duty fun _ c => c.separation = false ∧ c.lodging = false }

/-- A declaration, if given, is true: an owner cannot give it. -/
def Truthful (s : Request) : Prop := s.declaredNoDwelling = true → s.ownsDwellingThere = false

/-- A managing civil servant from 100 km away, who lives apart from the family, pays for lodging at the place of work and
owns a flat there that cannot be lived in. -/
def witness : Request := ⟨true, true, 100000, true, true, true, true, false, true, false⟩

/-- The same for a civil servant with no managing post. -/
def otherOfficial : Request := { witness with managing := false }

theorem witness_truthful : Truthful witness := fun h => Bool.noConfusion h

theorem not_barred {s : Request} (h : s.censusBars = false) : ∀ e ∈ [census], ¬ e.holds s := by
  intro e he hh
  simp only [List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (h.symm.trans hh)

/-- **The conflict (st. 1).** The managing civil servant of `witness` meets every condition of čl. 36 st. 1, so both
allowances are due. As the owner of a flat at the place of work, this person cannot declare that they own none, and
without the declaration the decree grants neither. A decree against its law is settled by no reconciling rule. -/
theorem conflict : GenuineConflict managingRight declarationNeeded :=
  ⟨witness,
    ⟨⟨by simp [managingRight, witness], not_barred rfl⟩,
      Norm.applies_of_no_exceptions rfl (by simp [declarationNeeded, witness]),
      fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- **The conflict (st. 2)**, for the lodging costs of any other civil servant or employee. -/
theorem conflict_lodging : GenuineConflict lodgingRight declarationNeeded :=
  ⟨otherOfficial,
    ⟨⟨by simp [lodgingRight, otherOfficial, witness], not_barred rfl⟩,
      Norm.applies_of_no_exceptions rfl (by simp [declarationNeeded, otherOfficial, witness]),
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Every owner who tells the truth and asks for the allowances of čl. 36 st. 1 is in the same position. -/
theorem collides_for_every_owner {s : Request} (h : managingRight.applies s) (ho : s.ownsDwellingThere = true)
    (ht : Truthful s) : Collide managingRight declarationNeeded s := by
  have hd : s.declaredNoDwelling = false := by
    cases hb : s.declaredNoDwelling with
    | false => rfl
    | true => exact Bool.noConfusion ((ht hb).symm.trans ho)
  exact ⟨h, Norm.applies_of_no_exceptions rfl ⟨h.1.1, h.1.2.2.1, h.1.2.2.2.2.2.1, hd⟩,
    fun _ hc => Bool.noConfusion (hc.1.2.symm.trans hc.2.2)⟩

/-- Control: with the declaration the two agree. -/
theorem no_collision_with_declaration {s : Request} (h : s.declaredNoDwelling = true) :
    ¬ Collide managingRight declarationNeeded s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2.2)

/-- Control: without lodging costs čl. 36 st. 2 gives nothing for the decree to take away. -/
theorem no_collision_without_costs {s : Request} (h : s.lodgingCosts = false) :
    ¬ Collide lodgingRight declarationNeeded s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2.1)

end BihLaw.Findings.Bih1669CrossCheck
