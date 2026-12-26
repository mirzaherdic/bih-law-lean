import BihLaw.Defeasible

/-!
# BIH-3145, second formalization (MH-2395)

Written from the claim and the articles alone. Pravilnik 86/14 čl. 11 st. 1 frees whoever applies under čl. 16 of
the law from the guarantee; the law itself, čl. 16 st. 1, frees them from other conditions of čl. 11 st. 1 and not from tač. k.
-/

namespace BihLaw.Findings.Bih3145CrossCheck

/-- The applicant's status. -/
inductive Status where
  | stateless
  | refugee
  | otherForeigner
  deriving Repr, DecidableEq

/-- Zakon čl. 16 st. 1: 'Lice bez državljanstva i lice koje ima status izbjeglice'. -/
def Status.Cl16 : Status → Prop
  | .stateless | .refugee => True
  | .otherForeigner => False

/-- A request for citizenship at the time of the decision. -/
structure Situation where
  status : Status
  /-- Years of unbroken residence in RS in that status before the request (čl. 16 st. 1). -/
  yearsInStatus : Nat
  /-- Čl. 11 st. 1 tač. a, g, d, e, ž and j are met: the conditions other than k that čl. 16 st. 1 keeps. -/
  otherKeptMet : Bool
  /-- Čl. 11 st. 1 tač. b, v, đ, z and i are met. -/
  waivedMet : Bool
  /-- Tač. k: 'da ima važeću garanciju o sticanju državljanstva Bosne i Hercegovine i Republike Srpske'. -/
  validGuarantee : Bool
  /-- A citizen of a country with a treaty on dual citizenship with BiH. -/
  treatyCountry : Bool
  /-- The procedure established a ground of čl. 11 st. 2 (security, public order, interests of BiH and RS). -/
  groundCl11St2 : Bool
  begunBeforeLaw : Bool
  deriving Repr, DecidableEq

/-- How the Ministry ends the procedure (zakon čl. 31 st. 1, pravilnik čl. 9 st. 3). -/
inductive Outcome where
  | acquires
  | refused
  | discontinued
  deriving Repr, DecidableEq

/-- Službeni glasnik RS 59/14 of 11 July 2014; čl. 46: in force on the eighth day after publication. -/
def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- Službeni glasnik RS 86/14 of 29 September 2014; čl. 13: in force on the eighth day after publication. -/
def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем"
    gazette := "Službeni glasnik Republike Srpske 86/14", article := article }

/-- What the law asks for besides the guarantee: for a stateless person or refugee, five years in the status and the
kept conditions; for anyone else all of čl. 11 st. 1. No ground of čl. 11 st. 2. -/
def RestMet (s : Situation) : Prop :=
  s.otherKeptMet = true ∧ s.groundCl11St2 = false ∧
    ((s.status.Cl16 ∧ 5 ≤ s.yearsInStatus) ∨ (¬ s.status.Cl16 ∧ s.waivedMet = true))

/-- Pravilnik čl. 11 st. 1: "Странац из земље са којом Босна и Херцеговина има закључен Уговор о двојном држављанству и
странац који је поднио захтјев за стицање држављанства Републике Српске, у смислу одредаба члана 16. Закона, не прибавља
гаранцију, а што се констатује у образложењу рјешења о стицању држављанства Републике Српске." The ruling granting the
citizenship records that there is no guarantee, so it may be given without one, if the rest is met. -/
def noGuarantee : Norm Situation Outcome :=
  { source := rulebookSrc "čl. 11 st. 1"
    enacted := 20141007
    scope := fun s => (s.status.Cl16 ∨ s.treatyCountry = true) ∧ RestMet s
    deontic := .permission fun _ c => c = .acquires }

/-- Zakon čl. 43: procedures begun before the law entered into force end under whichever law favours the party. -/
def begunEarlier : Exception Situation :=
  { source := lawSrc "čl. 43", holds := fun s => s.begunBeforeLaw = true }

/-- Zakon čl. 16 st. 1: "Lice bez državljanstva i lice koje ima status izbjeglice može steći državljanstvo Republike
Srpske, bez ispunjavanja uslova iz člana 11. stav 1. t. b), v), đ), z) i i) ovog zakona, samo ako u statusu … ima
neprekidan boravak na teritoriji Republike Srpske u trajanju od pet godina prije podnošenja zahtjeva." The list leaves out
tač. k, so čl. 11 st. 1 tač. k ("da ima važeću garanciju …") stays a condition of acquiring. -/
def guaranteeKept : Norm Situation Outcome :=
  { source := lawSrc "čl. 11 st. 1 tač. k with čl. 16 st. 1"
    enacted := 20140719
    scope := fun s => s.status.Cl16
    exceptions := [begunEarlier]
    deontic := .duty fun s c => c = .acquires → RestMet s ∧ s.validGuarantee = true }

/-- A recognised refugee, six years in RS in that status, who meets every kept condition but has no guarantee. -/
def witness : Situation :=
  { status := .refugee, yearsInStatus := 6, otherKeptMet := true, waivedMet := false, validGuarantee := false
    treatyCountry := false, groundCl11St2 := false, begunBeforeLaw := false }

theorem unsettled : ¬ Settled noGuarantee guaranteeKept ∧ ¬ Settled guaranteeKept noGuarantee :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Every stateless person or refugee who meets all but the guarantee. -/
theorem genuineAt (s : Situation) (hs : s.status.Cl16) (hr : RestMet s) (hg : s.validGuarantee = false)
    (hb : s.begunBeforeLaw = false) : GenuineConflictAt noGuarantee guaranteeKept s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl hs, hr⟩, ⟨hs, ?_⟩, .acquires, rfl, ?_⟩, unsettled⟩
  · intro e he
    simp only [guaranteeKept, List.mem_singleton] at he
    subst he
    simp [begunEarlier, hb]
  · intro h
    have := (h rfl).2
    simp [hg] at this

/-- **BIH-3145.** The rulebook lets the witness acquire citizenship without a guarantee; under the law nobody in that
status acquires it without one. -/
theorem conflict : GenuineConflict noGuarantee guaranteeKept :=
  ⟨witness, genuineAt witness trivial (by simp [RestMet, witness, Status.Cl16]) rfl rfl⟩

/-- Control: an applicant who does hold a valid guarantee meets both. -/
theorem no_collision_with_guarantee (s : Situation) (hg : s.validGuarantee = true) :
    ¬ Collide noGuarantee guaranteeKept s := by
  intro ⟨ha, _, c, _, hn⟩
  exact hn fun _ => ⟨ha.1.2, hg⟩

/-- The reading not taken: the guarantee serves only the end of the earlier citizenship (pravilnik čl. 10 st. 1), so tač. k
would fall away together with tač. đ. The law's list names đ and not k, and in čl. 28 st. 1 too it lists what it waives. -/
def guaranteeFallsToo : Norm Situation Outcome :=
  { guaranteeKept with deontic := .duty fun s c => c = .acquires → RestMet s }

theorem no_conflict_if_guarantee_falls_too : ¬ GenuineConflict noGuarantee guaranteeFallsToo := by
  intro ⟨_, ⟨ha, _, _, _, hn⟩, _⟩
  exact hn fun _ => ha.1.2

end BihLaw.Findings.Bih3145CrossCheck
