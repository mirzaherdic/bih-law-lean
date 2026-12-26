import BihLaw.Defeasible

/-!
# BIH-3145: stateless persons and refugees: no guarantee of citizenship (RS evidence rulebook 86/14 čl. 11 st. 1) vs a valid guarantee among the conditions the law does not free them from (Zakon o državljanstvu RS čl. 11 st. 1 tač. k with čl. 16 st. 1)

Formalized in MH-2174. Zakon o državljanstvu Republike Srpske (59/14); Правилник о начину прибављања доказа … (86/14).

* Law čl. 11 st. 1: 'Strani državljanin … može steći državljanstvo prirođenjem ako ispunjava sljedeće uslove: … k) da ima važeću garanciju o sticanju
  državljanstva Bosne i Hercegovine i Republike Srpske.'
* Law čl. 16 st. 1: 'Lice bez državljanstva i lice koje ima status izbjeglice može steći državljanstvo Republike Srpske, bez ispunjavanja uslova iz
  člana 11. stav 1. t. b), v), đ), z) i i) ovog zakona, samo ako u statusu … ima neprekidan boravak … u trajanju od pet godina prije podnošenja
  zahtjeva.' St. 2 (their minor child): without a, b, v, đ, z, i. Čl. 13 (returned emigrants, their descendants and spouses): 'uz ispunjavanje uslova
  iz člana 11.' Čl. 17 (special interest): without a, b, đ. Čl. 28 (citizenship again): without a and b. No list names k.
* Rulebook čl. 11 st. 1: 'Странац из земље са којом Босна и Херцеговина има закључен Уговор о двојном држављанству и странац који је поднио захтјев …
  у смислу одредаба члана 16. Закона, не прибавља гаранцију, а што се констатује у образложењу рјешења о стицању држављанства Републике Српске.'

**The conditions a list leaves out stay**, as in the state twin BIH-2317. The rulebook reads čl. 16 so itself: its čl. 7 st. 1 has the same persons prove
tač. d and e, which čl. 16 does not list either.

**Priority.** A bylaw against the law it executes (its preamble names čl. 11 st. 3, 12 st. 2, 16 and 28 st. 2): ranks differ, neither gives way in its
text. Those articles let the minister regulate 'pribavljanje dokaza' in detail, not change a condition.

**The other reading.** The guarantee 'служи у сврху престанка ранијег држављанства' (rulebook čl. 10 st. 1), so k may be read as following đ: who need
not give up a citizenship needs no guarantee. Then nothing collides (`no_collision_if_k_follows_dj`). The words of the lists are against it.

Modelling choices.
* Conduct: whether the body decides without holding the lack of a guarantee against the applicant. The other conditions, some of them open terms, are the
  same under both norms and are left out of both.
* Spouses (čl. 12) and children of naturalised parents (čl. 15) are outside: those articles have their own conditions and do not refer to čl. 11.
-/

namespace BihLaw.Findings.Bih3145

open BihLaw

/-- The article of the law the applicant relies on, among those that refer to čl. 11. -/
inductive Ground where
  /-- čl. 11 -/
  | general
  /-- čl. 13: returned emigrant, descendant or spouse -/
  | emigrant
  /-- čl. 16 st. 1 -/
  | statelessOrRefugee
  /-- čl. 16 st. 2: minor child of such a person -/
  | refugeeChild
  /-- čl. 17: special interest -/
  | specialInterest
  /-- čl. 28: citizenship again -/
  | again
  deriving DecidableEq, Repr

structure Applicant where
  ground : Ground
  /-- years of unbroken stay as a refugee or stateless person before the request -/
  yearsInStatus : Nat
  /-- citizen of a state with a treaty on dual citizenship -/
  treatyState : Bool
  /-- holds a valid guarantee -/
  hasGuarantee : Bool
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

/-- The condition of čl. 16 st. 1 itself: five years in the status. -/
def OnTheGround (s : Applicant) : Prop := s.ground = .statelessOrRefugee → 5 ≤ s.yearsInStatus

/-- Čl. 11 st. 1 tač. k with čl. 13, 16, 17 and 28 (quoted above). Conditions encoded: one of these grounds; no valid guarantee. Compliant: the lack
of it is not passed over. -/
def needsGuarantee : Norm Applicant Bool :=
  { source := law "čl. 11 st. 1 tač. k"
    scope := fun s => OnTheGround s ∧ s.hasGuarantee = false
    deontic := .duty fun _ passesOver => passesOver = false }

/-- Rulebook čl. 11 st. 1 (quoted above). Conditions encoded: a treaty state, or an application under čl. 16 of the law; no guarantee. Allowed: the
decision without one. -/
def freed : Norm Applicant Bool :=
  { source := rulebook "čl. 11 st. 1"
    scope := fun s => OnTheGround s ∧ (s.treatyState = true ∨ s.ground = .statelessOrRefugee ∨ s.ground = .refugeeChild) ∧ s.hasGuarantee = false
    deontic := .permission fun _ passesOver => passesOver = true }

theorem unsettled : ¬ Settled freed needsGuarantee ∧ ¬ Settled needsGuarantee freed :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A situation both govern is one of collision. -/
theorem genuine_of {s : Applicant} (hr : freed.scope s) (hl : needsGuarantee.scope s) : GenuineConflict freed needsGuarantee :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl hr, Norm.applies_of_no_exceptions rfl hl, true, rfl, fun h => Bool.noConfusion h⟩, unsettled⟩

/-- Witness: a recognised refugee, six years in Banja Luka in that status, applies under čl. 16 without a guarantee. The rulebook has the ruling made
without one; the law keeps the guarantee among the conditions. -/
theorem conflict : GenuineConflict freed needsGuarantee :=
  genuine_of (s := ⟨.statelessOrRefugee, 6, false, false⟩) ⟨fun _ => by decide, Or.inr (Or.inl rfl), rfl⟩ ⟨fun _ => by decide, rfl⟩

/-- The same for a citizen of a treaty state under čl. 11: tač. đ names the treaty, tač. k does not. -/
theorem conflict_treaty_state : GenuineConflict freed needsGuarantee :=
  genuine_of (s := ⟨.general, 0, true, false⟩) ⟨fun h => Ground.noConfusion h, Or.inl rfl, rfl⟩ ⟨fun h => Ground.noConfusion h, rfl⟩

/-- The applicants the law frees from tač. đ (end of the earlier citizenship). -/
def FreedFromDj (s : Applicant) : Prop :=
  s.treatyState = true ∨ s.ground = .statelessOrRefugee ∨ s.ground = .refugeeChild ∨ s.ground = .specialInterest

/-- The rule of the law with tač. k read as following tač. đ. -/
def followsDj : Norm Applicant Bool :=
  { needsGuarantee with scope := fun s => needsGuarantee.scope s ∧ ¬ FreedFromDj s }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_k_follows_dj (s : Applicant) : ¬ Collide freed followsDj s := by
  intro ⟨⟨⟨_, hr, _⟩, _⟩, ⟨⟨_, hf⟩, _⟩, _⟩
  apply hf
  rcases hr with h | h | h
  · exact Or.inl h
  · exact Or.inr (Or.inl h)
  · exact Or.inr (Or.inr (Or.inl h))

end BihLaw.Findings.Bih3145
