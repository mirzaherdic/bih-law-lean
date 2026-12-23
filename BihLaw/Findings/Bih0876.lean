import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0876: dismissal of the director when the governing board fails to dismiss within 30 days: decided by the Vlada Županije on the minister's proposal (HBŽ Zakon o zdravstvenoj zaštiti čl. 47 st. 3) vs by rješenje of the competent minister of health (FBiH Zakon o zdravstvenoj zaštiti čl. 69 st. 3)

Kanton 10 (Hercegbosanska županija): Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22;
11/05 with 10/22 applied in `corpus/`, not an official consolidation). Federation: Zakon o zdravstvenoj zaštiti (Službene
novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53). Formalized in MH-829.

Dates. Cantonal čl. 47 is the text of 11/05 (issue of 20 December 2005, in force on the eighth day after publication,
čl. 141: 28 December 2005); 10/22 replaces čl. 43, 45 and 46, inserts čl. 43a and deletes čl. 44, and leaves čl. 47.
Federal čl. 69 is the text of 46/10 (in force 10 August 2010, čl. 249). The witness is of 2026.

Why both texts govern the case. The federal law governs health care in the whole Federation (čl. 1) and its čl. 69 obliges
the 'upravni odbor' of any health institution to dismiss the director on the grounds of st. 2; čl. 64 st. 4, 5, 7 and 8
name the boards of institutions of a canton and of a municipality. The cantonal čl. 47 obliges the 'Upravno vijeće' of the
same institutions (čl. 43 st. 1 and 2). Both st. 3 are triggered by the same event: no dismissal within 30 days of learning
of a ground 'propisan' in the st. 2 of the respective article.

The grounds (`Ground`). The lists overlap and are not equal. In both: the director's own request; a reason that ends the
employment; breach of the contract with the health insurance fund; breach of regulations and general acts; damage or
neglect (the federal text asks for 'veću štetu' or 'veće smetnje', the cantonal for 'štetu' or 'poremećaja'); a breach found
by the health inspector. Only federal: the board's work programme not carried out, an unjustified loss, an 'nepravilnost u
radu direktora' found by the inspection. Only cantonal: lesser damage; not carrying out the board's decisions with a
justification (federal: 'neopravdano ne izvršava'). Each norm has its own list in its `scope`; the claim rests on the
common ones.

The reading of 'nadležni ministar zdravstva' (`Reading`), as in BIH-0460. For institutions of cantons, municipalities and
private founders federal čl. 57 st. 3 gives the decision to the 'nadležni kantonalni ministar' and st. 4 calls the one who
so decided 'nadležni ministar zdravstva', so the competent minister is the cantonal one (the reading taken). On either
reading it is a minister deciding by rješenje, not the cantonal government on his proposal: the theorem holds for both.

Why no reconciling rule decides. Two legal orders (`unsettled_of_order_ne`); neither article defers to the other's law. No
priority clause of the Constitution is encoded, as in BIH-0458 and BIH-0460.

Modelling choices.
* Situation: owner, ground, days since the board learned of it, whether the board has dismissed. Conduct: the body whose
  act dismisses the director; one dismissal is one act of one body. The minister's proposal under the cantonal law precedes
  the government's decision and is not the dismissing act.
* The owner is the canton or a municipality. Institutions of the Federation and private or mixed ones (cantonal čl. 51 st. 1
  applies the management rules to them 'odgovarajuće') are left out of the situation type, for both norms alike.
-/

namespace BihLaw.Findings.Bih0876

open BihLaw

/-- Who owns the health institution. -/
inductive Owner where
  | canton
  | municipality
  deriving DecidableEq, Repr

/-- Grounds for dismissing the director (cantonal čl. 47 st. 2, federal čl. 69 st. 2). -/
inductive Ground where
  /-- 'ako ravnatelj to osobno zahtijeva' / 'direktor to lično zahtijeva' -/
  | ownRequest
  /-- a reason that under special or labour rules ends the employment -/
  | employmentEnds
  /-- contractual obligations to the health insurance fund not carried out -/
  | insuranceContract
  /-- 'krši propise i opće akte zdravstvene ustanove', or acts contrary to the board's decisions -/
  | breachesRules
  /-- the board's decisions not carried out, with a justification (cantonal only) -/
  | decisionsNotCarriedOutJustified
  /-- the board's decisions not carried out without justification -/
  | decisionsNotCarriedOutUnjustified
  /-- greater damage or disturbance by careless or irregular work ('veću štetu', 'veće smetnje') -/
  | majorDamage
  /-- damage or disturbance short of that (cantonal only) -/
  | minorDamage
  /-- a breach of regulations and general acts found by the health inspector -/
  | inspectorFoundBreach
  /-- an irregularity in the director's work found by the inspection, no breach (federal only) -/
  | inspectorFoundIrregularity
  /-- the board's programme of work and development not carried out (federal only) -/
  | programmeNotCarriedOut
  /-- 'nastane neopravdani gubitak' (federal only) -/
  | unjustifiedLoss
  deriving DecidableEq, Repr

/-- Whether cantonal čl. 47 st. 2 lists the ground. -/
def Ground.cantonal : Ground → Bool
  | .inspectorFoundIrregularity | .programmeNotCarriedOut | .unjustifiedLoss => false
  | _ => true

/-- Whether federal čl. 69 st. 2 lists the ground. -/
def Ground.federal : Ground → Bool
  | .decisionsNotCarriedOutJustified | .minorDamage => false
  | _ => true

/-- A health institution in Kanton 10 and its director, a ground of dismissal having arisen. -/
structure Case where
  owner : Owner
  ground : Ground
  /-- Days since the board learned of the ground ('od dana saznanja za neki od ovih razloga'). -/
  daysSinceLearned : Nat
  /-- The board has dismissed the director. -/
  boardDismissed : Bool
  deriving Repr

/-- The bodies whose act could dismiss the director. -/
inductive Body where
  | board
  /-- Vlada Županije. -/
  | cantonGovernment
  /-- The cantonal minister of health. -/
  | cantonalMinister
  | federalMinister
  deriving DecidableEq, Repr

/-- Whose act dismisses the director. -/
structure Dismissal where
  decidedBy : Body
  deriving DecidableEq, Repr

/-- Two readings of 'nadležni ministar zdravstva' (federal čl. 69 st. 3) for these institutions. -/
inductive Reading where
  /-- The cantonal minister, as federal čl. 57 st. 3 and 4 distribute competence. -/
  | cantonalMinister
  | federalMinister
  deriving DecidableEq, Repr

/-- The competent minister on a reading. -/
def Reading.minister : Reading → Body
  | .cantonalMinister => .cantonalMinister
  | .federalMinister => .federalMinister

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 47 st. 3: "Ako Upravno vijeće ne razriješi ravnatelja iz razloga propisanih u stavku 2. ovog članka u roku
od 30 dana od dana saznanja za neki od ovih razloga, odluku o razrješenju ravnatelja donosi Vlada Županije, na prijedlog
ministra zdravstva."

Conditions encoded: a ground of st. 2; more than 30 days since the board learned of it; no dismissal by the board.
Compliant: the Vlada Županije decides the dismissal. -/
def cantonalDismissal : Norm Case Dismissal :=
  { source := cantonSrc "čl. 47 st. 3"
    enacted := 20051228
    scope := fun c => c.ground.cantonal = true ∧ 30 < c.daysSinceLearned ∧ c.boardDismissed = false
    deontic := .duty fun _ d => d.decidedBy = .cantonGovernment }

/-- Federal čl. 69 st. 3: "Ako upravni odbor ne razriješi direktora iz razloga propisanih u stavu 2. ovoga člana u roku od
30 dana od dana saznanja za neki od razloga, rješenje o razrješenju direktora donosi nadležni ministar zdravstva."

Conditions encoded: a ground of st. 2; more than 30 days since the board learned of it; no dismissal by the board.
Compliant: the competent minister (on reading `r`) dismisses. -/
def federalDismissal (r : Reading) : Norm Case Dismissal :=
  { source := fbihSrc "čl. 69 st. 3"
    enacted := 20100810
    scope := fun c => c.ground.federal = true ∧ 30 < c.daysSinceLearned ∧ c.boardDismissed = false
    deontic := .duty fun _ d => d.decidedBy = r.minister }

/-- Every case on a common ground collides, on both readings of the minister. -/
theorem collide_of (r : Reading) (c : Case) (hc : c.ground.cantonal = true) (hf : c.ground.federal = true)
    (hd : 30 < c.daysSinceLearned) (hb : c.boardDismissed = false) :
    Collide cantonalDismissal (federalDismissal r) c :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hd, hb⟩, Norm.applies_of_no_exceptions rfl ⟨hf, hd, hb⟩,
    fun d ⟨h1, h2⟩ => by
      have h1' : d.decidedBy = .cantonGovernment := h1
      have h2' : d.decidedBy = r.minister := h2
      rw [h1'] at h2'
      cases r <;> exact Body.noConfusion h2'⟩

/-- Witness: a hospital of the canton; the health inspector found that the director breached the regulations; the board has
known for 31 days and has not dismissed. -/
def witness : Case :=
  { owner := .canton, ground := .inspectorFoundBreach, daysSinceLearned := 31, boardDismissed := false }

/-- The witness in words: in 2026 the health inspector finds that the director of a hospital founded and owned by the canton
breached regulations and the hospital's general acts, a ground of both cantonal čl. 47 st. 2 (sixth indent) and federal
čl. 69 st. 2 (eighth indent). The board learns of it and 31 days later has not dismissed the director. Under cantonal
čl. 47 st. 3 the Vlada Županije decides the dismissal, on the minister's proposal; under federal čl. 69 st. 3 the competent
minister of health, for a canton's institution the cantonal minister, issues the rješenje himself (against which only an
administrative dispute lies, st. 4). One dismissal cannot be the act of both. Two legal orders, neither yields: no
reconciling rule decides. -/
theorem conflict : GenuineConflict cantonalDismissal (federalDismissal .cantonalMinister) :=
  ⟨witness, collide_of _ witness rfl rfl (by decide) rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If 'nadležni ministar zdravstva' were the federal minister, the conflict stands. -/
theorem conflict_federalMinisterReading : GenuineConflict cantonalDismissal (federalDismissal .federalMinister) :=
  ⟨witness, collide_of _ witness rfl rfl (by decide) rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: within the 30 days, or once the board has dismissed, neither norm governs. -/
theorem no_collision_board_in_time (r : Reading) (c : Case) (h : c.daysSinceLearned ≤ 30 ∨ c.boardDismissed = true) :
    ¬ Collide cantonalDismissal (federalDismissal r) c := by
  intro ⟨⟨⟨_, hd, hb⟩, _⟩, _⟩
  rcases h with h | h
  · omega
  · rw [hb] at h; exact Bool.noConfusion h

/-- Control: on a ground only the federal law lists (an unjustified loss) the cantonal norm does not govern. -/
theorem no_collision_loss (r : Reading) (c : Case) (h : c.ground = .unjustifiedLoss) :
    ¬ Collide cantonalDismissal (federalDismissal r) c := by
  intro ⟨⟨⟨hg, _⟩, _⟩, _⟩
  rw [h] at hg
  exact Bool.noConfusion hg

end BihLaw.Findings.Bih0876
