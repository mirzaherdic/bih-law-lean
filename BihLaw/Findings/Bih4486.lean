import BihLaw.Defeasible

/-!
# BIH-4486: a holder of a war honour and a war invalid claim the last housing aid, Zapadnohercegovački kanton

Formalized in MH-3795, as its counterpart BIH-4345 (Hercegovačko-neretvanski kanton, MH-3750).

Zapadnohercegovački kanton, Zakon o dopunskim pravima branitelja i članova njihovih obitelji (Z; 3/20 to 22/22), čl. 22: persons who meet its conditions 'ostvaruju pravo na pomoć pri stambenom
zbrinjavanju po sljedećim prioritetima: a) … ratni vojni invalidi sa oštećenjem organizma od 100 % I grupe; b) … 100 % II grupe; c) … ratni vojni invalidi od III. do V. grupe i dobitnici ratnih
priznanja ili odličja; d) ostali ratni vojni invalidi od VI. do X. grupe …; e) razvojačeni branitelji'. The canton's rulebook (14/20) čl. 2 repeats the groups, and its čl. 12 st. 2 has the list of precedence
drawn up by them.

FBiH Zakon o pravima branilaca i članova njihovih porodica (VL; 33/04 to 6/26), čl. 29 st. 2: 'Stambeno zbrinjavanje i pomoć u stambenom zbrinjavanju branilačke populacije vrši se po pravu prvenstva
kako sljedi: 1. … 100% I grupe; 2. … 100% II grupe; 3. … 90%, 80% i 70%; 4. ostalim ratnim vojnim invalidima;'. St. 1: the cantons secure the housing by their rules 'u skladu sa važećim propisima'. Čl. 10: groups III
to V are 90, 80 and 70 %, groups VI to X 60 to 20 %, so the two orders divide the invalids alike.

FBiH Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja (HL; 70/05 to 6/26), čl. 3 st. 1 tač. 10: 'prioritet pri rješavanju stambenog pitanja pod jednakim uvjetima'; st. 2: that is 'prednost
pod jednakim uvjetima u okviru boračke kategorije kojoj pripada lice iz člana 2. ovog Zakona (demobilizirani borci, ratni vojni invalidi, članovi porodice …)'. So the honour lifts a demobilised defender
over other demobilised defenders, not over an invalid.

**The reading taken.** The order of VL covers the housing aid of the whole 'branilačka populacija'; whoever it does not name has no 'pravo prvenstva' and comes after those it names. This is an inference.

**The reading not taken** (`no_collision_if_silent`): VL orders only the groups it names and leaves the place of the others to the canton. For it speak the words (no group 5, no 'ostali'), HL čl. 4 (the cantons
prescribe the rights of čl. 3 tač. 1 to 13) and the FBiH law on demobilised veterans (54/19) čl. 32 and 34, which has their housing aid given under cantonal rules with the canton's criteria. Against it: HL čl. 3
st. 2 itself fixes how far the priority reaches, and 'po pravu prvenstva' would say little if groups outside the list could be put before those in it. No clause decides.

**The model** has veterans only; the families in the two orders are left out of both norms. Money for one aid is left, and the conduct is its award to one of the two: leaving it unspent is no award.
-/

namespace BihLaw.Findings.Bih4486

open BihLaw

/-- A veteran who claims the aid. -/
structure Veteran where
  /-- the damage in per cent, 0 for none; a war invalid from 20 (VL čl. 3, 10) -/
  damage : Nat
  /-- group I: 100 % with need of care by another person (VL čl. 10) -/
  groupI : Bool
  /-- a holder of a war honour (HL čl. 2) -/
  honour : Bool
  deriving Repr

/-- Two claimants and money for one aid left. -/
structure Claim where
  x : Veteran
  y : Veteran
  /-- both meet every condition of Z čl. 22 (housing need, ten years of residence) and of the rulebook čl. 6, no bar of its čl. 8 or of Z čl. 50, neither has the right on another ground (Z čl. 49 st. 1) -/
  bothEligible : Bool
  deriving Repr

inductive Recipient where
  | x
  | y
  deriving DecidableEq, Repr

/-- The place in Z čl. 22 (a = 1 to e = 5). -/
def cantonPlace (v : Veteran) : Nat :=
  if 100 ≤ v.damage then (if v.groupI then 1 else 2)
  else if 70 ≤ v.damage ∨ v.honour = true then 3
  else if 20 ≤ v.damage then 4 else 5

/-- The place in VL čl. 29 st. 2; 5 stands for a veteran it does not name. -/
def federalPlace (v : Veteran) : Nat :=
  if 100 ≤ v.damage then (if v.groupI then 1 else 2)
  else if 70 ≤ v.damage then 3
  else if 20 ≤ v.damage then 4 else 5

/-- The award passes over nobody with a better place. -/
def Respects (place : Veteran → Nat) (s : Claim) (r : Recipient) : Prop :=
  (place s.x < place s.y → r = .x) ∧ (place s.y < place s.x → r = .y)

/-- Z čl. 22 (quoted above). Condition encoded: both claimants meet the other conditions. -/
def cantonalOrder : Norm Claim Recipient :=
  { source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law
                act := "Zakon o dopunskim pravima branitelja i članova njihovih obitelji"
                gazette := "Narodne novine Županije Zapadnohercegovačke 3/20, 17/20, 9/22, 22/22", article := "čl. 22 tač. c, d" }
    scope := fun s => s.bothEligible = true
    deontic := .duty (Respects cantonPlace) }

/-- VL čl. 29 st. 2, with HL čl. 3 st. 2 for the honour (quoted above): a veteran the list does not name comes after those it names, with or without an honour. -/
def federalOrder : Norm Claim Recipient :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
                gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 29 st. 2" }
    scope := fun s => s.bothEligible = true
    deontic := .duty (Respects federalPlace) }

/-- x: a demobilised defender with a war honour and no disability; y: a war invalid of 40 % without an honour. -/
def witness : Claim :=
  { x := { damage := 0, groupI := false, honour := true }, y := { damage := 40, groupI := false, honour := false }, bothEligible := true }

/-- The witness in words: the canton puts the holder of the honour third and the invalid fourth, so the holder gets the aid; the federal order names the invalid and not the holder, whose honour
counts only among demobilised defenders, so the invalid gets it. -/
theorem conflict : GenuineConflict cantonalOrder federalOrder := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro r ⟨hc, hf⟩
  have a : r = .x := hc.1 (by decide)
  have b : r = .y := hf.2 (by decide)
  rw [a] at b
  cases b

/-! ## Controls -/

/-- The reading not taken: the federal list orders only the veterans it names. -/
def federalOrderIfSilent : Norm Claim Recipient :=
  { federalOrder with deontic := .duty fun s r => federalPlace s.x ≤ 4 → federalPlace s.y ≤ 4 → Respects federalPlace s r }

/-- The canton never puts a veteran before one whom the federal law places better, if both are invalids. -/
theorem canton_keeps_order {v w : Veteran} (hw : federalPlace w ≤ 4) (h : federalPlace v < federalPlace w) :
    cantonPlace v ≤ cantonPlace w := by
  unfold federalPlace at h hw
  unfold cantonPlace
  repeat' split at h
  all_goals (repeat' split at hw)
  all_goals (repeat' split)
  all_goals (first | omega | simp_all)

/-- Control: on that reading some award always honours both. -/
theorem no_collision_if_silent (s : Claim) : ¬ Collide cantonalOrder federalOrderIfSilent s := by
  intro h
  by_cases h₁ : cantonPlace s.x < cantonPlace s.y
  · refine h.2.2 .x ⟨⟨fun _ => rfl, fun k => absurd k (by omega)⟩, fun hx _ => ⟨fun _ => rfl, fun k => ?_⟩⟩
    have := canton_keeps_order hx k
    omega
  · by_cases h₂ : cantonPlace s.y < cantonPlace s.x
    · refine h.2.2 .y ⟨⟨fun k => absurd k h₁, fun _ => rfl⟩, fun _ hy => ⟨fun k => ?_, fun _ => rfl⟩⟩
      have := canton_keeps_order hy k
      omega
    · by_cases h₃ : federalPlace s.x < federalPlace s.y
      · exact h.2.2 .x ⟨⟨fun _ => rfl, fun k => absurd k h₂⟩, fun _ _ => ⟨fun _ => rfl, fun k => absurd k (by omega)⟩⟩
      · exact h.2.2 .y ⟨⟨fun k => absurd k h₁, fun _ => rfl⟩, fun _ _ => ⟨fun k => absurd k h₃, fun _ => rfl⟩⟩

/-- Control: two war invalids, with or without an honour, raise no collision on the reading taken either. -/
theorem no_collision_between_invalids (s : Claim) (hx : federalPlace s.x ≤ 4) (hy : federalPlace s.y ≤ 4) :
    ¬ Collide cantonalOrder federalOrder s :=
  fun h => no_collision_if_silent s ⟨h.1, h.2.1, fun r hr => h.2.2 r ⟨hr.1, hr.2 hx hy⟩⟩

end BihLaw.Findings.Bih4486
