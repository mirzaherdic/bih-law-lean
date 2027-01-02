import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3093: separation allowance of a managing civil servant who owns a dwelling at the place of work or has no accommodation contract: due on the distance (SBK law on pay and fees čl. 33 st. 1) vs refused (SBK decree on allowances čl. 3 st. 3)

Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 12/25) and Uredba o
naknadama koje nemaju karakter plate i dodatku na platu (2/26). Formalized in MH-2131. The federal pair of the same model text is BIH-1669.

The texts.
* Law čl. 33 st. 1: 'Rukovodeći državni službenik čije je mjesto prebivališta udaljeno više od 70 km od mjesta organa državne službe u kojem
  obavlja službenu dužnost ima pravo na naknadu troškova za odvojeni život od porodice i naknadu troškova smještaja u mjestu rada, čiji iznos
  i način ostvarivanja propisuje, uredbom, Vlada Kantona.'
* Decree čl. 3 st. 1 gives the separation allowance (250 KM a month), st. 2 the accommodation allowance. St. 3: 'Pravo na naknadu za odvojeni
  život od porodice i smještaj u mjestu rada iz stavova (1) i (2) ovog člana ostvaruje se na osnovu pisanog zahtjeva, uz koji se prilaže dokaz
  o prebivalištu i ugovor o korištenju smještaja, i izjave da u mjestu rada nema u vlasništvu stambenu jedinicu (kuću ili stan).'

Readings the proof rests on.
* The statement is a condition of the right, not a form: an owner cannot truthfully give it. So is the contract for whoever has none.
* St. 3 asks both papers for both allowances: it names both rights and st. 1 and 2. An inference; control: `no_collision_if_only_for_accommodation`.
* 'Način ostvarivanja' does not cover conditions of the right: the law names the two apart (čl. 15, 38 st. 2, 41). An inference; control:
  `no_collision_if_conditions_left_to_decree`.
* 'Odvojeni život od porodice' is written into the law's scope as a fact, as the name of the allowance asks.

Left out: the accommodation allowance, where both papers may only test whether there are costs.

What does not decide it. The law is above the decree, and no clause has the law give way.
-/

namespace BihLaw.Findings.Bih3093

open BihLaw

/-- A civil servant of a cantonal body who asks for the separation allowance. -/
structure Applicant where
  /-- 'rukovodeći državni službenik' -/
  managing : Bool
  /-- distance of the 'mjesto prebivališta' from the place of the body -/
  residenceKm : Nat
  /-- lives apart from the family -/
  livesApart : Bool
  /-- a written request with proof of residence -/
  requested : Bool
  /-- owns a house or flat at the place of work -/
  ownsDwelling : Bool
  /-- has a contract on the use of accommodation -/
  contract : Bool
  /-- the budget of the canton has funds planned for it (law čl. 3 tač. c) -/
  funds : Bool
  deriving DecidableEq, Repr

def lawSrc : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 12/25", article := "čl. 33 st. 1" }

def decreeSrc : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Uredba o naknadama koje nemaju karakter plate i dodatku na platu",
    gazette := "Službene novine Srednjobosanskog kantona 2/26", article := "čl. 3 st. 3" }

/-- Law čl. 33 st. 1 (quoted above), the separation allowance. Conditions encoded: a managing civil servant; residence more than 70 km away;
living apart from the family; a request with proof of residence, which is its 'način ostvarivanja'; funds in the budget (čl. 3 tač. c).
Compliant: the allowance is granted. -/
def separationDue : Norm Applicant Bool :=
  { source := lawSrc, enacted := 20251204,
    scope := fun a => a.managing = true ∧ 70 < a.residenceKm ∧ a.livesApart = true ∧ a.requested = true ∧ a.funds = true,
    deontic := .duty fun _ granted => granted = true }

/-- Decree čl. 3 st. 3 with st. 1 (quoted above), for the separation allowance. Conditions encoded: a managing civil servant; residence more than
70 km away; a dwelling owned at the place of work, so that the statement cannot be given, or no contract on accommodation. Compliant: the
allowance is not granted. -/
def refusedWithoutPapers : Norm Applicant Bool :=
  { source := decreeSrc, enacted := 20260119,
    scope := fun a => a.managing = true ∧ 70 < a.residenceKm ∧ (a.ownsDwelling = true ∨ a.contract = false),
    deontic := .duty fun _ granted => granted = false }

/-- A managing civil servant whose family home is 90 km away lives during the week in a flat of his or her own at the place of work. -/
def owner : Applicant :=
  { managing := true, residenceKm := 90, livesApart := true, requested := true, ownsDwelling := true, contract := false, funds := true }

/-- A managing civil servant from 90 km away who owns nothing at the place of work and stays with a friend, without a contract. -/
def guest : Applicant := { owner with ownsDwelling := false }

theorem collide_of {a : Applicant} (hl : separationDue.scope a) (h : a.ownsDwelling = true ∨ a.contract = false) :
    Collide separationDue refusedWithoutPapers a :=
  ⟨Norm.applies_of_no_exceptions rfl hl, Norm.applies_of_no_exceptions rfl ⟨hl.1, hl.2.1, h⟩,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩

/-- The witness in words: a managing civil servant has the family home 90 km from the office and during the week lives in a flat of his or her own
there. The law gives the separation allowance on the distance; the decree asks for a statement this person cannot truthfully give and for a
contract this person does not have, so the request is refused. A bylaw against its law, and no clause by which either gives way. -/
theorem conflict : GenuineConflict separationDue refusedWithoutPapers :=
  ⟨owner, collide_of ⟨rfl, (by decide : 70 < 90), rfl, rfl, rfl⟩ (Or.inl rfl),
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a person who owns no dwelling there and has no contract. -/
theorem collide_without_contract : Collide separationDue refusedWithoutPapers guest :=
  collide_of ⟨rfl, (by decide : 70 < 90), rfl, rfl, rfl⟩ (Or.inr rfl)

/-! ## Controls -/

/-- Decree čl. 3 st. 3 with the contract and the statement read as asked only for the accommodation allowance: nothing is asked here. -/
def refusedForAccommodationOnly : Norm Applicant Bool :=
  { refusedWithoutPapers with exceptions := [{ source := decreeSrc, holds := fun _ => True }] }

theorem no_collision_if_only_for_accommodation (a : Applicant) : ¬ Collide separationDue refusedForAccommodationOnly a :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) trivial

/-- Čl. 33 st. 1 read as leaving conditions of the right to the decree. -/
def leftToDecree : Exception Applicant :=
  { source := lawSrc, holds := refusedWithoutPapers.scope }

theorem no_collision_if_conditions_left_to_decree (a : Applicant) :
    ¬ Collide { separationDue with exceptions := [leftToDecree] } refusedWithoutPapers a :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- For a person who owns no dwelling there and has a contract the two never collide. -/
theorem no_collision_with_papers (a : Applicant) (ho : a.ownsDwelling = false) (hc : a.contract = true) :
    ¬ Collide separationDue refusedWithoutPapers a := by
  intro h
  rcases h.2.1.1.2.2 with h | h
  · exact Bool.noConfusion (ho.symm.trans h)
  · exact Bool.noConfusion (hc.symm.trans h)

end BihLaw.Findings.Bih3093
