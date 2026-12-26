import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2317: stateless persons, refugees and returned emigrants: no guarantee of citizenship (state guarantee rulebook 7/14 čl. 5 st. 1) vs a valid guarantee among the conditions the law does not free them from (Zakon o državljanstvu BiH čl. 9 st. 1 tač. l with čl. 12 and 13)

Formalized in MH-1757. Zakon o državljanstvu Bosne i Hercegovine (official consolidated text 22/16); Pravilnik o izdavanju garancije u postupku
sticanja državljanstva Bosne i Hercegovine (7/14).

* Law čl. 9 st. 1: 'Stranac … može steći državljanstvo naturalizacijom ako ispunjava slijedeće uslove: … l) da ima važeću garanciju o
  sticanju državljanstva BiH.'
* Law čl. 12 st. 1: 'Lice bez državljanstva i lice koje ima status izbjeglice može steći državljanstvo BiH, bez ispunjavanja uslova iz člana 9.
  stav (1) tač. b), c), f), i) i j), samo ako …'; st. 2 (a minor child of such a person): without a, b, c, f, i, j. Čl. 13 st. 1 (returned
  emigrants and two generations of descendants): without b and f; st. 2 (their spouse): without b. Čl. 14 (citizenship again): 'ako ispunjava
  uslove iz člana 9., osim uslova iz stava (1) tač. a) i b)'. Čl. 15 (special benefit): without a, b and f. None of the lists names l.
* Rulebook čl. 5 st. 1: 'Stranac iz zemlje sa kojom BiH ima zaključen Ugovor o dvojnom državljanstvu i stranac koji je podnio zahtjev za
  sticanje državljanstva BiH u smislu odredaba čl. 11a., 12. stav 1. i 13. Zakona, ne pribavlja garanciju, a što se za lica iz čl. 11a. i 12.
  stav 1. konstatira u obrazloženju rješenja o sticanju državljanstva BiH.' It cites the law by the numbers before 22/16: 11a, 12 and 13 are
  now čl. 12, 13 and 15.

**The conditions a list leaves out stay.** 'Bez ispunjavanja uslova iz …' with named points frees from those points only. The evidence rulebook
(7/14) reads it so: its čl. 7 st. 1 has refugees and stateless persons prove points e and g, which čl. 12 does not list either.

**Priority.** A bylaw against the law it executes: ranks differ and neither gives way in its text. Čl. 49 of the law has the Ministry adopt
'podzakonske akte kojim će se precizirati izdavanje garancije': to specify how the guarantee is issued, not to change who needs one.

**The other reading.** The guarantee 'služi za dobijanje otpusta, odnosno odricanja od stranog državljanstva' (rulebook čl. 4 st. 1), so l may
be read as following f: who need not give up a citizenship needs no guarantee. Then nothing collides (`no_collision_if_l_follows_f`). The
words of the lists are against it.

Modelling choices.
* Conduct: whether the body decides without holding the lack of a guarantee against the applicant. The other conditions of čl. 9, some of them
  open terms, are the same under both norms and are left out of both.
* Applicants under čl. 10 and 11 are outside: those articles do not rely on čl. 9 st. 1.
-/

namespace BihLaw.Findings.Bih2317

open BihLaw

/-- The article of the law the applicant relies on. -/
inductive Ground where
  /-- čl. 9: general naturalisation -/
  | general
  /-- čl. 10: spouse of a citizen -/
  | spouse
  /-- čl. 11: child of a person who acquired citizenship -/
  | child
  /-- čl. 12 st. 1: stateless person or refugee -/
  | statelessOrRefugee
  /-- čl. 12 st. 2: minor child of such a person -/
  | refugeeChild
  /-- čl. 13 st. 1: returned emigrant or descendant -/
  | emigrant
  /-- čl. 13 st. 2: spouse of a returned emigrant -/
  | emigrantSpouse
  /-- čl. 14: citizenship again -/
  | again
  /-- čl. 15: special benefit -/
  | specialBenefit
  deriving DecidableEq, Repr

structure Applicant where
  ground : Ground
  /-- citizen of a state with a treaty on dual citizenship -/
  treatyState : Bool
  /-- holds a valid guarantee -/
  hasGuarantee : Bool
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 7/14", article }

/-- The grounds that rely on the conditions of čl. 9 st. 1: čl. 9 itself, and čl. 12 to 15, which free from named points only. -/
def UnderArticle9 (s : Applicant) : Prop := s.ground ≠ .spouse ∧ s.ground ≠ .child

/-- The applicants the law frees from point f (loss of the earlier citizenship): čl. 12, 13 st. 1, 15, and those of a treaty state (f itself). -/
def FreedFromF (s : Applicant) : Prop :=
  s.treatyState = true ∨ s.ground = .statelessOrRefugee ∨ s.ground = .refugeeChild ∨ s.ground = .emigrant ∨ s.ground = .specialBenefit

/-- Čl. 9 st. 1 tač. l with čl. 12 to 15 (quoted above). Conditions encoded: a ground that relies on čl. 9 st. 1; no valid guarantee.
Compliant: the lack of it is not passed over. -/
def needsGuarantee : Norm Applicant Bool :=
  { source := law "čl. 9 st. 1 tač. l"
    scope := fun s => UnderArticle9 s ∧ s.hasGuarantee = false
    deontic := .duty fun _ passesOver => passesOver = false }

/-- Rulebook čl. 5 st. 1 (quoted above). Conditions encoded: a treaty state, or an application under čl. 12 (the old 11a, whole), 13 st. 1 or
15 of the law; no guarantee. Allowed: the decision without one. -/
def freed : Norm Applicant Bool :=
  { source := rulebook "čl. 5 st. 1"
    scope := fun s => (s.treatyState = true ∨ s.ground = .statelessOrRefugee ∨ s.ground = .refugeeChild ∨ s.ground = .emigrant ∨
      s.ground = .specialBenefit) ∧ s.hasGuarantee = false
    deontic := .permission fun _ passesOver => passesOver = true }

theorem unsettled : ¬ Settled freed needsGuarantee ∧ ¬ Settled needsGuarantee freed :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A situation both govern is one of collision. -/
theorem genuine_of {s : Applicant} (hr : freed.scope s) (hl : needsGuarantee.scope s) : GenuineConflict freed needsGuarantee :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl hr, Norm.applies_of_no_exceptions rfl hl, true, rfl, fun h => Bool.noConfusion h⟩, unsettled⟩

/-- Witness: a recognised refugee, six years in Sarajevo, applies under čl. 12 without a guarantee. The rulebook has the ruling made without
one; the law keeps the guarantee among the conditions. -/
theorem conflict : GenuineConflict freed needsGuarantee :=
  genuine_of (s := ⟨.statelessOrRefugee, false, false⟩) ⟨Or.inr (Or.inl rfl), rfl⟩ ⟨⟨by decide, by decide⟩, rfl⟩

/-- The same for a returned emigrant (čl. 13 st. 1). -/
theorem conflict_emigrant : GenuineConflict freed needsGuarantee :=
  genuine_of (s := ⟨.emigrant, false, false⟩) ⟨Or.inr (Or.inr (Or.inr (Or.inl rfl))), rfl⟩ ⟨⟨by decide, by decide⟩, rfl⟩

/-- The same for a person of special benefit (čl. 15). -/
theorem conflict_special_benefit : GenuineConflict freed needsGuarantee :=
  genuine_of (s := ⟨.specialBenefit, false, false⟩) ⟨Or.inr (Or.inr (Or.inr (Or.inr rfl))), rfl⟩ ⟨⟨by decide, by decide⟩, rfl⟩

/-- The same for a citizen of a treaty state under čl. 9: point f names the treaty, point l does not. -/
theorem conflict_treaty_state : GenuineConflict freed needsGuarantee :=
  genuine_of (s := ⟨.general, true, false⟩) ⟨Or.inl rfl, rfl⟩ ⟨⟨by decide, by decide⟩, rfl⟩

/-- The rule of the law with point l read as following point f. -/
def followsF : Norm Applicant Bool :=
  { needsGuarantee with scope := fun s => needsGuarantee.scope s ∧ ¬ FreedFromF s }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_l_follows_f (s : Applicant) : ¬ Collide freed followsF s := by
  intro ⟨⟨⟨hr, _⟩, _⟩, ⟨⟨_, hf⟩, _⟩, _⟩
  exact hf hr

end BihLaw.Findings.Bih2317
