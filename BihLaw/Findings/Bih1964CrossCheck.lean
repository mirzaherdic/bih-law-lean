import BihLaw.Defeasible

/-!
# BIH-1964, cross-check (MH-2150)

Second formalization, made from the claim and the articles alone. In a municipality of Unsko-sanski
kanton the mayor finds a fresh decision of the council harmful, though lawful, and wants it reviewed.
-/

namespace BihLaw.Findings.Bih1964CrossCheck

/-- The council or the mayor; each may ask only the other to review. -/
inductive Organ where
  | council
  | mayor
  deriving DecidableEq

/-- A decision or act of one organ, as the one who would contest it sees it. -/
structure Case where
  /-- the municipality or town lies in Unsko-sanski kanton -/
  inUSK : Bool
  author : Organ
  contester : Organ
  /-- days since the decision was made ('u roku od tri dana nakon donošenja odluke') -/
  days : Nat
  /-- 'štetnim po jedinicu lokalne samouprave' -/
  harmful : Bool
  /-- there is a provision of a higher act the decision is contrary to -/
  contraryToHigherAct : Bool

/-- What the contester does. -/
structure Request where
  filed : Bool
  statesReason : Bool
  statesContestedProvisions : Bool
  /-- it names provisions of a higher act -/
  namesHigherProvisions : Bool

def cantonLaw : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11"
    article := "čl. 34 st. 1, 4" }

def federalLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/06, 51/09"
    article := "čl. 21 st. 1" }

/-- FBiH čl. 21 st. 1 (and USK čl. 34 st. 1). Written as a plain condition before the comparison; the
first module rightly keeps it open, and this one now does too. -/
def irreparableHarm : OpenTerm Case :=
  { term := "nepopravljivu štetu po interese ili imovinu jedinice lokalne samouprave"
    source := federalLaw
    decidedBy := "the organ that asks for the review, then the organ that made the decision"
    why := "the law does not say which harm is irreparable" }

/-- FBiH čl. 21 st. 1: 'Vijeće, odnosno načelnik/ca može u roku od tri dana nakon donošenja odluke
zatražiti da vijeće, odnosno načelnik/ca preispita odluku, ili akt koji smatra štetnim po jednicu
lokalne samouprave, a čije izvršenje može proizvesti nepopravljivu štetu …'. Unlawfulness is the
ground of another review (čl. 20 st. 1) and is no condition here. The law covers every unit in the
Federation (čl. 3). A request that states its reason and the contested provisions is allowed: the
permission is kept this narrow so that the canton's rules on form alone make no collision. -/
def harmReview : Norm Case Request :=
  { source := federalLaw
    enacted := 20060907
    scope := fun s => s.contester ≠ s.author ∧ s.days ≤ 3 ∧ s.harmful = true ∧
      irreparableHarm.Holds s
    deontic := .permission fun _ c =>
      c.filed = true ∧ c.statesReason = true ∧ c.statesContestedProvisions = true }

/-- USK čl. 34 st. 4: 'Osporavatelj odluke mora navesti razlog osporavanja, te precizirati sporne
odredbe odluke ili akta, kao i odredbe višeg pravnog akta kojem su suprotne odredbe osporene odluke
ili akta.' It binds whoever contests under st. 1 ('koji smatra neustavnim, nezakonitim i štetnim'),
with no exception for a request on harm. Provisions the decision is contrary to can be named only
where there are some. Who files nothing breaches nothing. -/
def contesterDuty : Norm Case Request :=
  { source := cantonLaw
    enacted := 20110528
    scope := fun s => s.inUSK = true ∧ s.contester ≠ s.author ∧ s.days ≤ 3
    deontic := .duty fun s c => c.filed = true →
      c.statesReason = true ∧ c.statesContestedProvisions = true ∧
        c.namesHigherProvisions = true ∧ s.contraryToHigherAct = true }

/-- Two days after the council decided to sell the town's only market hall at a lawful but ruinous
price, the mayor considers the sale harmful. No higher act is broken. -/
def witness : Case :=
  { inUSK := true, author := .council, contester := .mayor, days := 2
    harmful := true, contraryToHigherAct := false }

/-- The mayor meets every condition of the Federation's čl. 21 st. 1 and contests a decision in the
canton: if the harm is irreparable (`h`), the request the one allows, the other forbids. -/
theorem conflict (h : Determined [irreparableHarm] witness) : GenuineConflict harmReview contesterDuty := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, h _ (by simp)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    ⟨⟨true, true, true, false⟩, ⟨rfl, rfl, rfl⟩, fun h => absurd (h rfl).2.2.1 (by decide)⟩⟩, ?_⟩
  exact unsettled_of_order_ne (by simp [harmReview, contesterDuty, federalLaw, cantonLaw]) id id

/-- It is no matter of form: in the witness no request at all meets the canton's rule, whatever it
names. -/
theorem no_request_possible (c : Request) (h : c.filed = true) :
    ¬ (c.filed = true → c.statesReason = true ∧ c.statesContestedProvisions = true ∧
        c.namesHigherProvisions = true ∧ witness.contraryToHigherAct = true) :=
  fun hd => absurd (hd h).2.2.2 (by decide)

/-! ## Controls: readings not taken -/

/-- The canton's rule if the provisions of a higher act had to be named only where the request says
that one is broken. -/
def dutyIfOnlyForUnlawfulness : Norm Case Request :=
  { contesterDuty with
    deontic := .duty fun s c => c.filed = true →
      c.statesReason = true ∧ c.statesContestedProvisions = true ∧
        (s.contraryToHigherAct = true → c.namesHigherProvisions = true) }

/-- Then nothing collides where the decision is lawful. Not taken: st. 4 asks for the three things in
one breath, 'kao i', of every contester. -/
theorem none_if_only_for_unlawfulness (s : Case) (h : s.contraryToHigherAct = false) :
    ¬ GenuineConflictAt harmReview dutyIfOnlyForUnlawfulness s := by
  intro ⟨⟨_, _, c, hp, hn⟩, _⟩
  exact hn fun _ => ⟨hp.2.1, hp.2.2, fun hc => absurd (h.symm.trans hc) (by decide)⟩

/-- The canton's rule if it governed only requests against unlawful decisions and left the review for
harm to the Federation's law. -/
def dutyIfOtherReviewLeftOpen : Norm Case Request :=
  { contesterDuty with scope := fun s => contesterDuty.scope s ∧ s.contraryToHigherAct = true }

/-- Then a lawful decision falls outside it. Not taken: st. 1 takes the ground of čl. 21 ('štetnim',
'nepopravljivu štetu') into its own single review. -/
theorem none_if_other_review_left_open (s : Case) (h : s.contraryToHigherAct = false) :
    ¬ GenuineConflictAt harmReview dutyIfOtherReviewLeftOpen s :=
  fun hg => absurd (h.symm.trans hg.1.2.1.1.2) (by decide)

end BihLaw.Findings.Bih1964CrossCheck
