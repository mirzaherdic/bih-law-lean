import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1449, cross-check (MH-1349)

Second formalization, written without reading `BihLaw.Findings.Bih1449` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1349 and the texts in
`corpus/canton-posavski/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-posavskoj/`
(Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17), `corpus/fbih/ustav-federacije-bosne-i-hercegovine/` and
`corpus/fbih/odluka-kojom-se-donose-amandmani-na-ustav-federacije-bosne-i-hercegovine/` (Amendment CXXVIII, Službene
novine Federacije BiH 79/22). The model follows the published cross-check of BIH-0390 (the same constitutional
provisions against the law of another canton).

**The texts.**

* Posavina čl. 3 st. 1: "Struktura državnih službenika i namještenika u tijelima državne službe okvirno odražava
  nacionalnu strukturu stanovništva prema posljednjem popisu stanovništva." St. 2: the Government supervises it and
  takes measures "da se ostvari poštivanje načela proporcionalne zastupljenosti u odnosu na nacionalnu pripadnost".
  Čl. 1 st. 2: the bodies are "županijska i općinska tijela uprave". Čl. 6: office-holders, their advisers and the
  police are not civil servants under this law.
* Ustav FBiH čl. V.1: "U izvršavanju svojih nadležnosti utvrđenih u članovima III. 2. i 4. svaki kanton će: … c)
  osigurati da konstitutivni narodi i pripadnici grupe Ostalih budu proporcionalno zastupljeni u ministarstvima
  kantona. Takva proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine do potpune provedbe
  Aneksa 7."
* Ustav FBiH čl. VI.1: "U vršenju svojih nadležnosti svaka općina: … c) Konstitutivni narodi i pripadnici ostalih bit
  će proporcionalno zastupljeni u općinskim organima vlasti. Takva zastupljenost će odražavati popis stanovništva iz
  1991. godine do potpune provedbe Aneksa 7. u skladu sa članom IX.11.a. ovog ustava."
* Ustav FBiH čl. IX.11a: proportional representation in the "javnim institucijama", "bazirati na popisu iz 1991.
  godine, dok se Aneks 7. u potpunosti ne provede"; these are among others "ministarstva u … vladama kantona, općinski
  organi vlasti". "Ovaj opći princip će se precizirati entitetskim zakonima": a cantonal law is not one.
* Ustav FBiH čl. IX.7 st. 1: the 1991 census "na odgovarajući način će se koristiti za sva izračunavanja koja
  zahtijevaju demografske podatke dok se Aneks 7. u potpunosti ne provede"; st. 2 (Amendment CXXVIII) excepts the
  calculations "potrebna … za izbor delegata u Dom naroda".

**The model.** The situation is the staffing of a body with civil servants and employees; the conduct is their national
composition (each group's share, in per cent). 'Do potpune provedbe Aneksa 7.' is an `OpenTerm`.

**Readings.**

* 'Okvirno' leaves the cantonal rule a margin, and 'proporcionalno' may leave the constitutional one a margin too. No
  text gives a figure. Both margins are parameters (`m`, `k`, percentage points per group), and `conflict` holds for
  every pair whose sum stays below the largest difference between the two censuses (`conflict_general`).
* The bodies: cantonal ministries (V.1 c, IX.11a) and municipal bodies (VI.1 c, IX.11a). Cantonal administrations that
  are no ministries fall under the cantonal rule and under IX.7 only.
* The proportion the Constitution requires in a ministry is applied to its civil servants and employees.
* The witness's shares are hypothetical: the census results are not in `corpus/`. The collision exists in fact only if
  the two censuses differ in the relevant population by more than the margins.
-/

namespace BihLaw.Findings.Bih1449CrossCheck

open BihLaw

/-- The constituent peoples and the group of Others. -/
inductive Group where
  | bosniaks
  | croats
  | serbs
  | others
  deriving Repr, DecidableEq

/-- The body whose civil servants and employees are counted. -/
inductive Body where
  | cantonalMinistry
  /-- a cantonal administrative body that is not a ministry -/
  | otherCantonalBody
  | municipalBody
  /-- a body outside the cantonal and municipal administration (čl. 1 st. 2) -/
  | outsideTheLaw
  deriving Repr, DecidableEq

/-- The staffing of a body. -/
structure Situation where
  body : Body
  /-- each group's share of the population by the 1991 census, in per cent -/
  census1991 : Group → Nat
  /-- each group's share by the last census, in per cent -/
  lastCensus : Group → Nat
  /-- the calculation serves the election of delegates to the House of Peoples (Amendment CXXVIII) -/
  forHouseOfPeoples : Bool

/-- The composition of the civil servants and employees: each group's share, in per cent. -/
structure Conduct where
  share : Group → Nat

/-- Every group's share is within `m` percentage points of its share of the population. -/
def Within (m : Nat) (share population : Group → Nat) : Prop :=
  ∀ g, share g ≤ population g + m ∧ population g ≤ share g + m

def posavinaSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def ustavSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08, 79/22", article }

/-- 'do potpune provedbe Aneksa 7.' (V.1 c, VI.1 c), 'dok se Aneks 7. u potpunosti ne provede' (IX.11a, IX.7): the
period before the full implementation of Annex 7 is still running. -/
def annex7Pending : OpenTerm Situation :=
  { term := "do potpune provedbe Aneksa 7.", source := ustavSrc "čl. V.1 tač. c"
    decidedBy := "the Constitutional Court of the Federation, in a dispute; no body is named to declare it"
    why := "the Constitution names no act or date that marks the full implementation of Annex 7" }

/-- Posavina čl. 3 st. 1 (bodies: čl. 1 st. 2): the structure of the civil servants and employees 'okvirno' (within `m`
points) reflects the national structure of the population by the last census. -/
def cantonalLaw (m : Nat) : Norm Situation Conduct :=
  { source := posavinaSrc "čl. 3 st. 1"
    scope := fun s => s.body ≠ .outsideTheLaw
    deontic := .duty fun s c => Within m c.share s.lastCensus }

/-- Ustav FBiH čl. V.1 tač. c: proportional representation in the ministries of the canton, by the 1991 census, until
Annex 7 is fully implemented. -/
def ustavV1c (k : Nat) : Norm Situation Conduct :=
  { source := ustavSrc "čl. V.1 tač. c"
    scope := fun s => s.body = .cantonalMinistry ∧ annex7Pending.Holds s
    deontic := .duty fun s c => Within k c.share s.census1991 }

/-- Ustav FBiH čl. VI.1 tač. c: the same in the municipal authorities. -/
def ustavVI1c (k : Nat) : Norm Situation Conduct :=
  { source := ustavSrc "čl. VI.1 tač. c"
    scope := fun s => s.body = .municipalBody ∧ annex7Pending.Holds s
    deontic := .duty fun s c => Within k c.share s.census1991 }

/-- Ustav FBiH čl. IX.11a: the same in the public institutions, cantonal ministries and municipal authorities among
them. -/
def ustavIX11a (k : Nat) : Norm Situation Conduct :=
  { source := ustavSrc "čl. IX.11a"
    scope := fun s => (s.body = .cantonalMinistry ∨ s.body = .municipalBody) ∧ annex7Pending.Holds s
    deontic := .duty fun s c => Within k c.share s.census1991 }

/-- Ustav FBiH čl. IX.7 st. 1: the 1991 census for every calculation that needs demographic data, until Annex 7 is
fully implemented. Exception: st. 2 (Amendment CXXVIII). -/
def ustavIX7 (k : Nat) : Norm Situation Conduct :=
  { source := ustavSrc "čl. IX.7 st. 1"
    scope := fun s => annex7Pending.Holds s
    exceptions := [{ source := ustavSrc "čl. IX.7 st. 2 (Amandman CXXVIII)",
                     holds := fun s => s.forHouseOfPeoples = true }]
    deontic := .duty fun s c => Within k c.share s.census1991 }

/-- Where some group's shares in the two censuses lie further apart than both margins together, no composition is
within both. -/
theorem clash_of_gap {s : Situation} {g : Group} {m k : Nat}
    (h : s.lastCensus g + m + k < s.census1991 g ∨ s.census1991 g + m + k < s.lastCensus g) (c : Conduct) :
    ¬ (Within m c.share s.lastCensus ∧ Within k c.share s.census1991) := by
  intro ⟨h1, h2⟩
  have := h1 g
  have := h2 g
  omega

/-- The general form: every staffing of a cantonal ministry while Annex 7 is not fully implemented, for every pair of
margins the difference between the censuses exceeds. -/
theorem conflict_general {s : Situation} {g : Group} {m k : Nat} (hb : s.body = .cantonalMinistry)
    (hgap : s.lastCensus g + m + k < s.census1991 g ∨ s.census1991 g + m + k < s.lastCensus g)
    (h : annex7Pending.Holds s) : GenuineConflictAt (cantonalLaw m) (ustavV1c k) s :=
  ⟨⟨⟨by simp [cantonalLaw, hb], fun e he => by cases he⟩, ⟨⟨hb, h⟩, fun e he => by cases he⟩,
    clash_of_gap hgap⟩, unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-- Hypothetical shares (not the census results): 50, 20, 25 and 5 per cent in 1991, 75, 20, 3 and 2 by the last
census. -/
def witness (b : Body) : Situation :=
  { body := b, forHouseOfPeoples := false
    census1991 := fun | .croats => 50 | .bosniaks => 20 | .serbs => 25 | .others => 5
    lastCensus := fun | .croats => 75 | .bosniaks => 20 | .serbs => 3 | .others => 2 }

theorem witness_gap (b : Body) {m k : Nat} (h : m + k < 25) :
    (witness b).census1991 .croats + m + k < (witness b).lastCensus .croats := by
  show 50 + m + k < 75
  omega

/-- A ministry of Županija Posavska is staffed while Annex 7 is not fully implemented, and the share of one people
differs by 25 points between the two censuses. Čl. 3 st. 1 of the cantonal law wants the composition broadly by the
last census, čl. V.1 tač. c of the FBiH Constitution proportional by that of 1991: no composition is both, whatever
margins 'okvirno' and 'proporcionalno' leave, as long as they stay below 25 points together. A cantonal law against the
Federation's Constitution, no clause giving way: genuine, **if** Annex 7 is not yet fully implemented. -/
theorem conflict {m k : Nat} (hmk : m + k < 25) (h : annex7Pending.Holds (witness .cantonalMinistry)) :
    GenuineConflict (cantonalLaw m) (ustavV1c k) :=
  ⟨_, conflict_general rfl (Or.inr (witness_gap _ hmk)) h⟩

/-- The same collision in a municipal body, with čl. VI.1 tač. c. -/
theorem conflict_vi1c {m k : Nat} (hmk : m + k < 25) (h : annex7Pending.Holds (witness .municipalBody)) :
    GenuineConflict (cantonalLaw m) (ustavVI1c k) :=
  ⟨witness .municipalBody, ⟨⟨by simp [cantonalLaw, witness], fun e he => by cases he⟩,
    ⟨⟨rfl, h⟩, fun e he => by cases he⟩, clash_of_gap (Or.inr (witness_gap _ hmk))⟩,
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-- The same collision with čl. IX.11a, in a ministry. -/
theorem conflict_ix11a {m k : Nat} (hmk : m + k < 25) (h : annex7Pending.Holds (witness .cantonalMinistry)) :
    GenuineConflict (cantonalLaw m) (ustavIX11a k) :=
  ⟨witness .cantonalMinistry, ⟨⟨by simp [cantonalLaw, witness], fun e he => by cases he⟩,
    ⟨⟨Or.inl rfl, h⟩, fun e he => by cases he⟩, clash_of_gap (Or.inr (witness_gap _ hmk))⟩,
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-- The same collision with čl. IX.7 st. 1; staffing a body is not the election of delegates to the House of Peoples,
so Amendment CXXVIII does not take it out. -/
theorem conflict_ix7 {m k : Nat} (hmk : m + k < 25) (h : annex7Pending.Holds (witness .cantonalMinistry)) :
    GenuineConflict (cantonalLaw m) (ustavIX7 k) := by
  refine ⟨witness .cantonalMinistry, ⟨⟨by simp [cantonalLaw, witness], fun e he => by cases he⟩, ⟨h, ?_⟩,
    clash_of_gap (Or.inr (witness_gap _ hmk))⟩,
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩
  intro e he
  simp [ustavIX7] at he
  subst he
  intro h'
  cases h'

/-! ## Controls -/

/-- Where the two censuses give the same shares, one composition meets both. -/
theorem no_collision_same_shares (m k : Nat) (s : Situation) (h : ∀ g, s.lastCensus g = s.census1991 g) :
    ¬ Collide (cantonalLaw m) (ustavV1c k) s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨s.lastCensus⟩ ⟨fun g => ?_, fun g => ?_⟩
  · exact ⟨Nat.le_add_right _ _, Nat.le_add_right _ _⟩
  · have := h g
    show s.lastCensus g ≤ s.census1991 g + k ∧ s.census1991 g ≤ s.lastCensus g + k
    omega

/-- If 'okvirno' let the composition stray from the last census by as much as the censuses differ, the composition of
1991 would meet both. -/
theorem no_collision_wide_margin (m k : Nat) (s : Situation) (h : Within m s.census1991 s.lastCensus) :
    ¬ Collide (cantonalLaw m) (ustavV1c k) s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨s.census1991⟩ ⟨h, fun g => ⟨Nat.le_add_right _ _, Nat.le_add_right _ _⟩⟩

end BihLaw.Findings.Bih1449CrossCheck
