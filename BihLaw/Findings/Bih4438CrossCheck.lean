import BihLaw.Defeasible

/-!
# BIH-4438, cross-check (MH-3958)

Second formalization, from the claim and the corpus text alone (`docs/method/cross-check.md`). Read: the whole Uredba; Zakon o upravnom
postupku (ZUP) čl. 1 to 5, 200 to 210, 221, 222, 227; Zakon o organizaciji organa uprave u FBiH (35/05) čl. 2, 90.

Changed after the comparison with the first module: 'upravna stvar' was read here as met whenever a body of administration decides on a right or legal
interest by applying regulations, with no hypothesis; it is now an open term, as there. Nothing else changed.

**Readings.**

* *Administrative matter.* The ZUP does not define 'upravna stvar'. Čl. 1 st. 1 names what makes the law apply: a body of administration,
  applying regulations directly, decides on rights, duties or legal interests. The Ministry does: a request whose data are confirmed 'se odobrava'
  (Uredba čl. 6 st. 7), one that does not meet the conditions is finally refused (st. 10). That speaks for an administrative matter but does not
  decide it: `matter` is an `OpenTerm`, and `no_collision_if_not_matter` is the other reading. Free assessment would change nothing (ZUP čl. 4 st. 3).
* *Who may depart.* Only a special *federal law* (ZUP čl. 2); supplementary rules of a canton must agree with the ZUP (čl. 1 st. 2).
* *Čl. 200 st. 3* lets special regulations depart where an 'organ izvršne vlasti' decides. That is the Government of the canton (35/05 čl. 90:
  'vladi kantona … kao organima izvršne vlasti'), not a ministry, an 'organ uprave'.
* *Another name.* ZUP čl. 204 st. 1 lets special regulations give a rješenje another name. The Uredba names none: it excludes the rješenje.
  The minister's 'odluka o isplati' (čl. 9) follows granted requests only; a refusal is told by electronic mail (čl. 6 st. 8).
-/

namespace BihLaw.Findings.Bih4438CrossCheck

/-- The kinds of body the ZUP tells apart here. -/
inductive Body where
  /-- 'organi uprave kantona' (čl. 1 st. 1): a cantonal ministry -/
  | administration
  /-- 'organ izvršne vlasti' (čl. 200 st. 3): a government -/
  | executive
  deriving DecidableEq

/-- A request put to a body, and the law around it. -/
structure Situation where
  /-- a request for the support under the Uredba (čl. 5) -/
  supportRequest : Bool
  body : Body
  /-- the body decides by applying regulations directly (ZUP čl. 1 st. 1) -/
  appliesRegulations : Bool
  /-- on a right, duty or legal interest of a party (ZUP čl. 1 st. 1) -/
  onRightOrInterest : Bool
  /-- the conditions of the Uredba are met (čl. 3, 4) -/
  conditionsMet : Bool
  /-- a special federal law regulates this question otherwise (ZUP čl. 2) -/
  specialFederalLaw : Bool
  /-- special regulations regulate it otherwise for an executive body (ZUP čl. 200 st. 3) -/
  specialForExecutive : Bool
  /-- a special regulation gives the rješenje in the matter another name (ZUP čl. 204 st. 1) -/
  otherNameGiven : Bool
  deriving DecidableEq

/-- What the body does about the request. -/
inductive Answer where
  /-- an act called rješenje -/
  | rjesenje (grant : Bool)
  /-- an act with the parts of a rješenje (ZUP čl. 204 st. 3) under another name -/
  | underOtherName (grant : Bool)
  /-- granted or refused with no such act: an entry on a list, a notice by electronic mail -/
  | informal (grant : Bool)
  /-- nothing is decided -/
  | silence
  deriving DecidableEq

def uredba : Source where
  jurisdiction := .canton "10"
  rank := .bylaw
  act := "Uredba o novčanoj potpori roditeljima u prvoj godini života djeteta"
  gazette := "Narodne novine Hercegbosanske županije 5/26"
  article := "čl. 6 st. 12"

def zup (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o upravnom postupku"
  gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
  article := article

/-- 'u upravnim stvarima' (ZUP čl. 1 st. 1). -/
def matter : OpenTerm Situation where
  term := "u upravnim stvarima"
  source := zup "čl. 1 st. 1"
  decidedBy := "the body that decides on the request, under review of the court in an administrative dispute"
  why := "the law does not define an administrative matter"

/-- Uredba čl. 6 st. 12: 'O odobravanju ili odbijanju zahtjeva za odobrenje novčane potpore u bilo kojoj fazi postupka utvrđenog odredbama ove
uredbe ne odlučuje se rješenjem.' The Ministry decides (čl. 6 st. 1, 10). -/
def noDecision : Norm Situation Answer where
  source := uredba
  scope := fun s => s.supportRequest = true ∧ s.body = .administration
  deontic := .duty fun _ c => ∀ g, c ≠ .rjesenje g

/-- The act is a rješenje: so marked ('Svako rješenje mora se kao takvo označiti'), or under the name a special regulation gives it. -/
def IsDecision (s : Situation) : Answer → Prop
  | .rjesenje _ => True
  | .underOtherName _ => s.otherNameGiven = true
  | _ => False

/-- ZUP čl. 200 st. 1: 'Na osnovu činjenica utvrđenih postupku organ nadležan za rješavanje donosi rješenje o stvari koja je predmet postupka',
for the bodies and matters of čl. 1 st. 1: 'organi uprave kantona … kad u upravnim stvarima, neposredno primjenjujući propise, rješavaju o
pravima, obavezama ili pravnim interesima građana'. Exceptions: čl. 2 ('mogu se samo izuzetno, posebnim federalnim zakonom, urediti drukčije')
and čl. 200 st. 3 ('koje vrši organ izvršne vlasti, … ako posebnim propisima … nije drukčije određeno'). -/
def decision : Norm Situation Answer where
  source := zup "čl. 200 st. 1, čl. 1 st. 1"
  scope := fun s => s.appliesRegulations = true ∧ s.onRightOrInterest = true ∧ matter.Holds s
  exceptions :=
    [{ source := zup "čl. 2", holds := fun s => s.specialFederalLaw = true },
     { source := zup "čl. 200 st. 3", holds := fun s => s.body = .executive ∧ s.specialForExecutive = true }]
  deontic := .duty fun s c => IsDecision s c

/-- Neither text gives way to the other: ZUP čl. 2 yields to a federal law only. -/
theorem unsettled : ¬ Settled noDecision decision ∧ ¬ Settled decision noDecision :=
  unsettled_of_order_ne (fun h => by cases h) id id

/-- Every request that is an administrative matter and on which the Ministry decides collides, granted or refused, while no federal law departs and no other name is given. -/
theorem conflict_at {s : Situation} (h₁ : s.supportRequest = true) (h₂ : s.body = .administration)
    (h₃ : s.appliesRegulations = true) (h₄ : s.onRightOrInterest = true) (h₅ : s.specialFederalLaw = false)
    (h₆ : s.otherNameGiven = false) (hm : matter.Holds s) : GenuineConflictAt noDecision decision s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨h₁, h₂⟩, ⟨⟨h₃, h₄, hm⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    simp [decision] at he
    rcases he with rfl | rfl <;> simp [h₂, h₅]
  · intro c hc
    have ha : ∀ g, c ≠ .rjesenje g := hc.1
    have hb : IsDecision s c := hc.2
    cases c with
    | rjesenje g => exact ha g rfl
    | underOtherName g => simp [IsDecision, h₆] at hb
    | informal g => exact hb
    | silence => exact hb

/-- A mother asks for the support; the Ministry finds that she was registered in the canton for less than a year before the birth. -/
def witness : Situation where
  supportRequest := true
  body := .administration
  appliesRegulations := true
  onRightOrInterest := true
  conditionsMet := false
  specialFederalLaw := false
  specialForExecutive := false
  otherNameGiven := false

/-- The mother's request is refused. The Uredba has the Ministry refuse without a rješenje; the ZUP, which binds cantonal bodies of
administration when they decide on a party's right, has it issue one, against which she could appeal (čl. 221 st. 1). No answer does both, and
leaving the request unanswered breaks the ZUP. It rests on the request being an administrative matter. -/
theorem conflict (h : matter.Holds witness) : GenuineConflict noDecision decision :=
  ⟨witness, conflict_at rfl rfl rfl rfl rfl rfl h⟩

/-- The same where the request is granted. -/
theorem conflict_granted (h : matter.Holds { witness with conditionsMet := true }) :
    GenuineConflictAt noDecision decision { witness with conditionsMet := true } :=
  conflict_at rfl rfl rfl rfl rfl rfl h

/-! ## Controls: the readings not taken -/

/-- If the request were no administrative matter, the ZUP would not govern. -/
theorem no_collision_if_not_matter {s : Situation} (h : ¬ matter.Holds s) : ¬ Collide noDecision decision s :=
  fun hc => h hc.2.1.1.2.2

/-- If the Uredba were only giving the rješenje another name (ZUP čl. 204 st. 1), an act under that name would honour both. -/
theorem no_collision_if_other_name {s : Situation} (h : s.otherNameGiven = true) : ¬ Collide noDecision decision s :=
  fun hc => hc.2.2 (.underOtherName s.conditionsMet) ⟨(fun _ h' => by cases h'), h⟩

/-- A special federal law would take the matter out. -/
theorem no_collision_if_federal_law {s : Situation} (h : s.specialFederalLaw = true) : ¬ Collide noDecision decision s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If a ministry counted as an 'organ izvršne vlasti', the Uredba would be the special regulation of ZUP čl. 200 st. 3. -/
def decisionIfMinistryExecutive : Norm Situation Answer :=
  { decision with exceptions := [{ source := zup "čl. 200 st. 3", holds := fun s => s.supportRequest = true }] }

theorem no_collision_if_ministry_executive (s : Situation) : ¬ Collide noDecision decisionIfMinistryExecutive s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self _ _) hc.1.1.1

end BihLaw.Findings.Bih4438CrossCheck
