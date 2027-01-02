import BihLaw.Defeasible

/-!
# BIH-4381, blind cross-check: who is a 'dobrovoljac' in Srednjobosanski kanton

Written from the claim and the articles in `corpus/` only.

## Texts

Srednjobosanski kanton, Zakon o dopunskim pravima branilaca (Službene novine Srednjobosanskog kantona 7/16, 6/26):

* čl. 1 st. 1: "… demobiliziranih branilaca (dobrovoljaca, veterana i učesnika Odbrambeno-oslobodilačkog rata) … koji
  imaju prebivalište na području Srednjobosanskog kantona …"
* čl. 2 st. 1: "Branilac, u smislu ovoga zakona, jeste pripadnik Armije Republike Bosne i Hercegovine, Hrvatskoga vijeća
  obrane te policije nadležnog organa unutrašnjih poslova … koji je učestvovao u odbrani Bosne i Hercegovine od 18.
  septembra 1991. godine … do 23. decembra 1996. godine, odnosno do prestanka neposredne ratne opasnosti i koji je
  demobiliziran rješenjem nadležnoga vojnog organa te lice koje je učestvovalo u pripremi za odbranu i u odbrani Bosne i
  Hercegovine u periodu prije 18. septembra 1991. godine, a koje je angažovao nadležni organ."
* čl. 2 st. 3: "Dobrovoljac i organizator otpora, u smislu ovoga zakona, jeste pripadnik vojne jedinice koji je
  učestvovao u pripremi za odbranu i u odbrani Bosne i Hercegovine u periodu do 19. juna 1992. godine te drugo lice koje
  nije bilo vojni obveznik u vrijeme dobrovoljnog stupanja u oružane snage i koje je ostalo neprekidno u jedinici do
  kraja Odbrambeno-oslobodilačkog rata ili ga je ranije demobilizirao nadležni vojni organ."
* čl. 2 st. 6: "Pojmovi i definicije iz ovoga člana koriste se i primjenjuju prilikom regulisanja prava i pogodnosti u
  svim oblastima te na svim nivoima vlasti, koje se tiču branilaca i članova njihovih porodica."
* čl. 57: "Općine će svojim propisima utvrditi prava za lica iz članova 1., 2. i 3. zakona …"

Federation, Zakon o pravima branilaca i članova njihovih porodica (Službene novine Federacije BiH 33/04, …, 6/26):

* čl. 2 st. 2: "Dobrovoljcem, u smislu ovog zakona, smatra se pripadnik vojnih jedinica koji je učestvovao u pripremi za
  odbranu i u odbrani Bosne i Hercegovine u periodu od 18.09.1991. do 09.04.1992. godine, kao i drugo lice koje nije
  bilo vojni obveznik u vrijeme dobrovoljnog stupanja u Oružane snage i ostalo neprekidno u jedinicama do kraja rata ili
  je ranije demobilizirano od nadležnog vojnog organa."
* čl. 2 st. 5: "Pojmovi i definicije iz ovog člana koriste se i primjenjuju kod regulisanja prava i pogodnosti u svim
  oblastima i nivoima vlasti koje se tiču branilaca i članova njihovih porodica."

Federation, Zakon o pravima demobiliziranih branilaca i članova njihovih porodica (54/19, …, 59/26), čl. 2 st. 2:
"Demobiliziranim braniocem dobrovoljcem smatra se i lice koje je kao maloljetno dobrovoljno stupilo u Oružane snage u
periodu iz stava (1) ovog člana." Period of st. 1: "od 18.09.1991. do 22.04.1996. godine". It adds only persons who
joined as minors and has no clause like st. 5.

## Readings

1. The extension clauses (st. 6, st. 5) are duties on whoever regulates or applies a right that concerns veterans: to
   use the definition, so to count as 'dobrovoljac' exactly those it covers. The words 'koriste se i primjenjuju' and
   'svim nivoima vlasti' carry this, against 'u smislu ovoga zakona' in the definitions. If each clause ended at its own
   law, nothing collides (`no_collision_if_own_law_only`).
2. Each definition has two limbs: members of a unit who took part in the stated period, and 'drugo lice' who was no
   conscript. A conscript can only come under the first.
3. The period belongs to the **taking part**, not to the joining. So the claim needs one more condition than its title
   states: no earlier taking part in the federal period (`no_collision_if_active_before_10_april`).
4. Four points of wording do not matter to the result and are left open in `Reading`.

No provision of the two acts gives a 'dobrovoljac' as such more than another veteran, and someone who stayed to the end is
a 'veteran' under both. So the clash needs a right that turns on the category, e.g. one in a municipal rule under
čl. 57 (`statusAtIssue`).
-/

namespace BihLaw.Findings.Bih4381CrossCheck

/-- Which law the right at issue rests on. -/
inductive RightFrom where
  | federalLaw | cantonalLaw | municipalRule
  deriving DecidableEq

/-- What the authority is doing. -/
inductive Activity where
  | rulemaking | individualDecision
  deriving DecidableEq

/-- One person and one matter in which an authority must say whether that person is a 'dobrovoljac'. Days are `YYYYMMDD`. -/
structure Situation where
  /-- 'prava i pogodnosti … koje se tiču branilaca i članova njihovih porodica' -/
  concernsVeterans : Bool
  /-- The right turns on the category 'dobrovoljac'. -/
  statusAtIssue : Bool
  rightFrom : RightFrom
  activity : Activity
  /-- 'prebivalište na području Srednjobosanskog kantona' -/
  residesInCanton : Bool
  /-- 'pripadnik vojne jedinice' of the armed forces -/
  memberOfMilitaryUnit : Bool
  /-- Day of joining the armed forces. -/
  joined : Nat
  joinedVoluntarily : Bool
  conscriptAtJoining : Bool
  minorAtJoining : Bool
  /-- Days of taking part in the preparation of the defence. -/
  preparation : List Nat
  /-- Days of taking part in the defence. -/
  defence : List Nat
  /-- 'ostalo neprekidno u jedinici do kraja … rata' -/
  stayedToEnd : Bool
  /-- 'ranije demobilizirao nadležni vojni organ' -/
  demobilizedEarlier : Bool
  /-- 'demobiliziran rješenjem nadležnoga vojnog organa' -/
  demobilizedByDecision : Bool
  /-- 'angažovao nadležni organ' -/
  engagedByAuthority : Bool

/-- Conduct: whether the authority counts the person as a 'dobrovoljac'. -/
abbrev Conduct := Bool

/-- Points the wording leaves open. All `false` is the plain reading. -/
structure Reading where
  /-- The closing words ('ostalo neprekidno … ili … ranije demobilizirano') bind the first limb too. -/
  closingBindsBoth : Bool := false
  /-- 'u pripremi … i u odbrani' is met by either. -/
  eitherSuffices : Bool := false
  /-- The period qualifies only the defence; the preparation may fall at any time. -/
  periodOnDefenceOnly : Bool := false
  /-- 'prilikom regulisanja' addresses only those who make rules, not those who decide single cases. -/
  rulemakingOnly : Bool := false

/-- The reading taken for the main theorem. -/
def plain : Reading := {}

/-- Some day of the list falls in the period, both ends included. -/
def Within (days : List Nat) (first last : Nat) : Prop := ∃ d ∈ days, first ≤ d ∧ d ≤ last

def Closing (s : Situation) : Prop := s.stayedToEnd = true ∨ s.demobilizedEarlier = true

/-- First limb of both definitions: a member of a military unit who took part in the preparation and in the defence in
the period. -/
def FirstLimb (r : Reading) (first last : Nat) (s : Situation) : Prop :=
  s.memberOfMilitaryUnit = true ∧
  ((Within s.defence first last ∧
      (Within s.preparation first last ∨ (r.periodOnDefenceOnly = true ∧ s.preparation ≠ []))) ∨
    (r.eitherSuffices = true ∧ (Within s.defence first last ∨ Within s.preparation first last))) ∧
  (r.closingBindsBoth = true → Closing s)

/-- Second limb of both: another person, no conscript when voluntarily joining, who stayed or was demobilized earlier. -/
def SecondLimb (s : Situation) : Prop :=
  s.conscriptAtJoining = false ∧ s.joinedVoluntarily = true ∧ Closing s

/-- The canton's 'branilac' (čl. 2 st. 1): took part 18 September 1991 to 23 December 1996 and was demobilized by
decision, or took part in both before and was engaged by the competent body. -/
def CantonVeteran (s : Situation) : Prop :=
  (Within s.defence 19910918 19961223 ∧ s.demobilizedByDecision = true) ∨
  (Within s.preparation 0 19910917 ∧ Within s.defence 0 19910917 ∧ s.engagedByAuthority = true)

/-- The canton's 'dobrovoljac' (čl. 2 st. 3). 'do 19. juna 1992' has no first day. Being a 'branilac' is asked for as
well, since čl. 1 st. 1 lists 'dobrovoljci' among the demobilized 'branioci'; this narrows the class. -/
def CantonVolunteer (r : Reading) (s : Situation) : Prop :=
  CantonVeteran s ∧ (FirstLimb r 0 19920619 s ∨ SecondLimb s)

/-- The Federation's 'dobrovoljac' (čl. 2 st. 2). Not narrowed by st. 1, which favours agreement with the canton. -/
def FederalVolunteer (r : Reading) (s : Situation) : Prop :=
  FirstLimb r 19910918 19920409 s ∨ SecondLimb s

def cantonSource : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .law
  act := "Zakon o dopunskim pravima branilaca"
  gazette := "Službene novine Srednjobosanskog kantona 7/16 (prečišćeni tekst of 9/14, 12/14 and 4/16), 6/26"
  article := "čl. 2 st. 3 and 6 (with čl. 1 st. 1, čl. 2 st. 1)"

def federalSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o pravima branilaca i članova njihovih porodica"
  gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26"
  article := "čl. 2 st. 2 and 5"

/-- What both extension clauses ask: a matter of veterans' rights in which the category counts. -/
def Matter (r : Reading) (s : Situation) : Prop :=
  s.concernsVeterans = true ∧ s.statusAtIssue = true ∧ (r.rulemakingOnly = true → s.activity = .rulemaking)

/-- Canton čl. 2 st. 6 with st. 3: 'Pojmovi i definicije iz ovoga člana koriste se i primjenjuju prilikom regulisanja prava i
pogodnosti u svim oblastima te na svim nivoima vlasti'. Scope: a matter of veterans' rights in which the category
counts, and a person residing in the canton (čl. 1 st. 1). No clause on priority over, or giving way to, federal law was
found in the act, so those fields keep their defaults. `enacted` is not given: dates order nothing between two legal
orders. -/
def canton (r : Reading) : Norm Situation Conduct where
  source := cantonSource
  scope s := Matter r s ∧ s.residesInCanton = true
  deontic := .duty fun s c => c = true ↔ CantonVolunteer r s

/-- Zakon o pravima demobiliziranih branilaca čl. 2 st. 2: who joined voluntarily as a minor between 18 September 1991 and 22
April 1996 is a volunteer too. Written as an exception of the older federal definition in every matter, which is more
than its 'u smislu ovog zakona' gives; it can only remove collisions. -/
def joinedAsMinor : Exception Situation where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica"
      gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26"
      article := "čl. 2 st. 2" }
  holds s := s.minorAtJoining = true ∧ s.joinedVoluntarily = true ∧ 19910918 ≤ s.joined ∧ s.joined ≤ 19960422

/-- Federation čl. 2 st. 5 with st. 2: 'Pojmovi i definicije iz ovog člana koriste se i primjenjuju kod regulisanja prava i
pogodnosti u svim oblastima i nivoima vlasti'. Scope: a matter of veterans' rights in which the category counts. No
clause leaves the definition to the cantons; čl. 30 lets them add 'druga dopunska prava', not define the persons. -/
def federal (r : Reading) : Norm Situation Conduct where
  source := federalSource
  scope s := Matter r s
  exceptions := [joinedAsMinor]
  deontic := .duty fun s c => c = true ↔ FederalVolunteer r s

/-! ## The class of the claim -/

/-- The persons of the claim with every condition it needs: an adult conscript residing in the canton who joined between 10
April and 19 June 1992, took part in the preparation and in the defence by 19 June, only after joining, stayed to the
end or was demobilized earlier, and was demobilized by decision. -/
structure InClass (s : Situation) : Prop where
  resides : s.residesInCanton = true
  member : s.memberOfMilitaryUnit = true
  conscript : s.conscriptAtJoining = true
  adult : s.minorAtJoining = false
  joinedFrom : 19920410 ≤ s.joined
  prepAfterJoining : ∀ d ∈ s.preparation, s.joined ≤ d
  defenceAfterJoining : ∀ d ∈ s.defence, s.joined ≤ d
  prepByJune : ∃ d ∈ s.preparation, d ≤ 19920619
  defenceByJune : ∃ d ∈ s.defence, d ≤ 19920619
  closing : Closing s
  demobilized : s.demobilizedByDecision = true

/-- The canton counts everyone in the class, on every reading. -/
theorem canton_counts (r : Reading) {s : Situation} (h : InClass s) : CantonVolunteer r s := by
  obtain ⟨d, hd, hd'⟩ := h.defenceByJune
  obtain ⟨p, hp, hp'⟩ := h.prepByJune
  have h1 := h.defenceAfterJoining d hd
  have h2 := h.joinedFrom
  exact ⟨Or.inl ⟨⟨d, hd, by omega, by omega⟩, h.demobilized⟩,
    Or.inl ⟨h.member, Or.inl ⟨⟨d, hd, by omega, hd'⟩, Or.inl ⟨p, hp, by omega, hp'⟩⟩, fun _ => h.closing⟩⟩

/-- The Federation counts nobody in the class, on every reading. -/
theorem federal_does_not_count (r : Reading) {s : Situation} (h : InClass s) : ¬ FederalVolunteer r s := by
  have h2 := h.joinedFrom
  have hd : ¬ Within s.defence 19910918 19920409 := fun ⟨d, hd, _, hl⟩ => by
    have := h.defenceAfterJoining d hd
    omega
  have hp : ¬ Within s.preparation 19910918 19920409 := fun ⟨d, hd, _, hl⟩ => by
    have := h.prepAfterJoining d hd
    omega
  rintro (⟨_, (⟨h', _⟩ | ⟨_, h' | h'⟩), _⟩ | ⟨h', _⟩)
  · exact hd h'
  · exact hd h'
  · exact hp h'
  · rw [h.conscript] at h'
    cases h'

/-- In every matter both clauses reach, the two laws collide on every person of the class, on every reading. -/
theorem collide_in_class (r : Reading) {s : Situation} (hm : Matter r s) (h : InClass s) :
    Collide (canton r) (federal r) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, h.resides⟩, ⟨hm, ?_⟩, ?_⟩
  · intro e he hs
    have : e = joinedAsMinor := by simpa [federal] using he
    subst this
    have := hs.1
    rw [h.adult] at this
    cases this
  · intro c ⟨h1, h2⟩
    exact federal_does_not_count r h (h2.1 (h1.2 (canton_counts r h)))

/-- Laws of two legal orders, neither giving way: no rule settles them. -/
theorem unsettled (r : Reading) :
    ¬ Settled (canton r) (federal r) ∧ ¬ Settled (federal r) (canton r) :=
  unsettled_of_order_ne (by simp [canton, federal, cantonSource, federalSource]) (fun h => h) (fun h => h)

/-- Witness: a municipality in Srednjobosanski kanton makes a rule under čl. 57 giving something to 'dobrovoljci'. It must
settle whether it covers a resident who was an adult conscript when he joined a unit of the Army on 15 April 1992, took
part in the preparation of the defence on 16 April and in the defence on 10 May 1992, not before, stayed to the end of
the war and was demobilized by decision. -/
def witness : Situation where
  concernsVeterans := true
  statusAtIssue := true
  rightFrom := .municipalRule
  activity := .rulemaking
  residesInCanton := true
  memberOfMilitaryUnit := true
  joined := 19920415
  joinedVoluntarily := true
  conscriptAtJoining := true
  minorAtJoining := false
  preparation := [19920416]
  defence := [19920510]
  stayedToEnd := true
  demobilizedEarlier := false
  demobilizedByDecision := true
  engagedByAuthority := false

theorem witness_in_class : InClass witness where
  resides := rfl
  member := rfl
  conscript := rfl
  adult := rfl
  joinedFrom := by decide
  prepAfterJoining := by decide
  defenceAfterJoining := by decide
  prepByJune := by decide
  defenceByJune := by decide
  closing := Or.inl rfl
  demobilized := rfl

/-- The conflict holds on all sixteen combinations of the points left open in `Reading`. -/
theorem conflict_on_every_reading (r : Reading) : GenuineConflict (canton r) (federal r) :=
  ⟨witness, collide_in_class r ⟨rfl, rfl, fun _ => rfl⟩ witness_in_class, unsettled r⟩

/-- **The conflict.** The municipality of `witness` falls under canton čl. 2 st. 6 (a right of veterans, a level of government
in the canton, a resident) and under federal čl. 2 st. 5 (the same right, any level of government). By the first it must
count the man as a 'dobrovoljac': a member of a unit who took part in the preparation and the defence before 19 June
1992. By the second it must not: he took no part by 9 April 1992 and was a conscript. The laws belong to two legal orders and
neither gives way. -/
theorem conflict : GenuineConflict (canton plain) (federal plain) := conflict_on_every_reading plain

/-! ## Controls -/

/-- Each clause confined to rights under its own law ('u smislu ovoga zakona'). -/
def cantonOwnLaw (r : Reading) : Norm Situation Conduct :=
  { canton r with scope := fun s => (canton r).scope s ∧ s.rightFrom = .cantonalLaw }

def federalOwnLaw (r : Reading) : Norm Situation Conduct :=
  { federal r with scope := fun s => (federal r).scope s ∧ s.rightFrom = .federalLaw }

/-- On that reading nothing collides. It leaves 'svim nivoima vlasti' without effect in both laws. -/
theorem no_collision_if_own_law_only (r : Reading) :
    ¬ GenuineConflict (cantonOwnLaw r) (federalOwnLaw r) := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.rightFrom = .cantonalLaw := ha.1.2
  have h2 : s.rightFrom = .federalLaw := hb.1.2
  rw [h1] at h2
  cases h2

/-- It is enough that the federal clause alone reaches beyond its law: a right under the cantonal law then falls under
both, and the conflict stays. -/
theorem conflict_if_only_federal_clause_extends (r : Reading) :
    GenuineConflict (cantonOwnLaw r) (federal r) := by
  have h := collide_in_class r (s := { witness with rightFrom := .cantonalLaw }) ⟨rfl, rfl, fun _ => rfl⟩
    { witness_in_class with }
  exact ⟨_, ⟨Norm.applies_of_no_exceptions rfl ⟨h.1.1, rfl⟩, h.2.1, h.2.2⟩,
    unsettled_of_order_ne (by simp [cantonOwnLaw, canton, federal, cantonSource, federalSource])
      (fun h => h) (fun h => h)⟩

/-- Where both definitions give one answer, nothing collides. -/
theorem no_collision_of_same_answer (r : Reading) {s : Situation}
    (h : CantonVolunteer r s ↔ FederalVolunteer r s) : ¬ Collide (canton r) (federal r) s := by
  intro ⟨_, _, hc⟩
  by_cases hv : FederalVolunteer r s
  · exact hc true ⟨⟨fun _ => h.2 hv, fun _ => rfl⟩, ⟨fun _ => hv, fun _ => rfl⟩⟩
  · exact hc false ⟨⟨fun e => (by cases e), fun e => absurd (h.1 e) hv⟩,
      ⟨fun e => (by cases e), fun e => absurd e hv⟩⟩

/-- A man like the witness, also joining on 15 April, who had already taken part in the preparation and in the defence by 9
April 1992: on the words he is a 'dobrovoljac' under both laws. The day of joining alone does not decide. -/
theorem no_collision_if_active_before_10_april :
    ¬ Collide (canton plain) (federal plain)
      { witness with preparation := [19920301], defence := [19920405] } :=
  no_collision_of_same_answer plain
    ⟨fun _ => Or.inl ⟨rfl, Or.inl ⟨⟨19920405, by decide⟩, Or.inl ⟨19920301, by decide⟩⟩, fun h => by cases h⟩,
     fun _ => ⟨Or.inl ⟨⟨19920405, by decide⟩, rfl⟩,
      Or.inl ⟨rfl, Or.inl ⟨⟨19920405, by decide⟩, Or.inl ⟨19920301, by decide⟩⟩, fun h => by cases h⟩⟩⟩

/-- The witness had he been no conscript: a 'dobrovoljac' under both by the second limb. -/
theorem no_collision_if_no_conscript :
    ¬ Collide (canton plain) (federal plain) { witness with conscriptAtJoining := false } :=
  no_collision_of_same_answer plain
    ⟨fun _ => Or.inr ⟨rfl, rfl, Or.inl rfl⟩,
     fun _ => ⟨Or.inl ⟨⟨19920510, by decide⟩, rfl⟩, Or.inr ⟨rfl, rfl, Or.inl rfl⟩⟩⟩

/-- Where the category plays no part, neither clause says anything about the person. -/
theorem no_collision_if_status_not_at_issue (r : Reading) {s : Situation} (h : s.statusAtIssue = false) :
    ¬ Collide (canton r) (federal r) s := by
  intro ⟨_, hb, _⟩
  have := hb.1.2.1
  rw [h] at this
  cases this

/-- The canton's definition if 'u periodu do 19. juna 1992' asked for service through the whole period from 18 September 1991.
The text has no such word. -/
def cantonWholePeriod : Norm Situation Conduct :=
  { canton plain with
    deontic := .duty fun s c => c = true ↔
      (CantonVeteran s ∧ ((FirstLimb plain 0 19920619 s ∧ s.joined ≤ 19910918) ∨ SecondLimb s)) }

/-- On that reading nobody in the class is a 'dobrovoljac' under either law, and nothing collides there. -/
theorem no_collision_if_whole_period {s : Situation} (h : InClass s) :
    ¬ Collide cantonWholePeriod (federal plain) s := by
  intro ⟨_, _, hc⟩
  refine hc false ⟨⟨fun e => (by cases e), ?_⟩,
    ⟨fun e => (by cases e), fun e => absurd e (federal_does_not_count plain h)⟩⟩
  rintro ⟨_, (⟨_, hj⟩ | ⟨hn, _⟩)⟩
  · have := h.joinedFrom
    omega
  · rw [h.conscript] at hn
    cases hn

/-- Conduct if the canton's 'Dobrovoljac i organizator otpora' were one category of its own, not the federal 'dobrovoljac'. -/
structure TwoLabels where
  cantonalCategory : Bool
  federalVolunteer : Bool

def cantonOwnCategory (r : Reading) : Norm Situation TwoLabels where
  source := cantonSource
  scope := (canton r).scope
  deontic := .duty fun s c => c.cantonalCategory = true ↔ CantonVolunteer r s

def federalTwoLabels (r : Reading) : Norm Situation TwoLabels where
  source := federalSource
  scope := (federal r).scope
  exceptions := [joinedAsMinor]
  deontic := .duty fun s c => c.federalVolunteer = true ↔ FederalVolunteer r s

/-- Then both can be kept side by side. Against this reading: canton čl. 1 st. 1 names 'dobrovoljaca' alone as a category. -/
theorem no_collision_if_own_category (r : Reading) :
    ¬ GenuineConflict (cantonOwnCategory r) (federalTwoLabels r) := by
  rintro ⟨s, ⟨_, _, hc⟩, _⟩
  have pick : ∀ p : Prop, ∃ b : Bool, (b = true ↔ p) := fun p => by
    by_cases hp : p
    · exact ⟨true, fun _ => hp, fun _ => rfl⟩
    · exact ⟨false, fun e => (by cases e), fun e => absurd e hp⟩
  obtain ⟨b1, h1⟩ := pick (CantonVolunteer r s)
  obtain ⟨b2, h2⟩ := pick (FederalVolunteer r s)
  exact hc ⟨b1, b2⟩ ⟨h1, h2⟩

/-- If a constitution ranked the federal law above the cantonal one (not claimed here), the collision would still be
genuine: a higher rank says which law to apply, and does not reconcile them. -/
theorem conflict_if_federal_law_outranks (r : Reading) :
    GenuineConflict (canton r) { federal r with outranks := fun src => src.act = cantonSource.act } :=
  ⟨witness, collide_in_class r ⟨rfl, rfl, fun _ => rfl⟩ witness_in_class,
    unsettled_of_order_ne (by simp [canton, federal, cantonSource, federalSource]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4381CrossCheck
