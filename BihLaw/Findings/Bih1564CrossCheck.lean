import BihLaw.Defeasible

/-!
# BIH-1564, second formalization (cross-check, MH-1432)

The conduct is which deputy takes the office of president of the Assembly.

* Canton, čl. 22 st. 2: "Skupština bira predsjednika većinom glasova zastupnika u Skupštini." St. 3 has the vice-presidents
  chosen by the clubs of the peoples and confirmed by the Assembly; nothing of the kind is said of the president.
* Constitution of the Federation, čl. V.7 st. 5: "Tri kandidata koja potvrdi skupština kantona odlučuju između sebe ko će biti
  predsjedavajući." St. 3: each club proposes one candidate from its members "za izbor na mjesto predsjedavajućeg ili zamjenika
  predsjedavajućeg, koje potvrđuje zakonodavni organ kantona". 'Predsjedavajući' and 'predsjednik' are the same office: the one
  presiding over the cantonal legislature, beside whom stand two deputies. St. 4 deals with a people not represented in the
  legislature; st. 5 speaks of three confirmed candidates, and only that case is taken here.

The two bodies may happen to choose the same person; the conflict is where they do not.

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation. The two norms are of
different legal orders, so no date is given: *lex posterior* does not reach across them.
-/

namespace BihLaw.Findings.Bih1564CrossCheck

open BihLaw

/-- The three confirmed candidates, one of each constituent people's club, and the other deputies. -/
inductive Deputy where
  | bosniakCandidate | croatCandidate | serbCandidate
  | other (n : Nat)
  deriving DecidableEq, Repr

def Deputy.isCandidate : Deputy → Bool
  | .other _ => false
  | _ => true

structure Situation where
  /-- the office of president of the Assembly is to be filled -/
  officeToFill : Bool
  /-- each of the three clubs proposed one of its members (čl. V.7 st. 3) -/
  threeProposed : Bool
  /-- the Assembly confirmed all three (čl. V.7 st. 4) -/
  threeConfirmed : Bool
  /-- the deputy for whom the majority of the deputies in the Assembly votes as president -/
  majorityChoice : Deputy
  /-- the one of the three on whom they decided between themselves -/
  choiceOfThree : Deputy
  deriving DecidableEq, Repr

/-- The deputy who becomes president. -/
abbrev Conduct := Deputy

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution, act := "Ustav Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11"
    article }

def ustav (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article }

/-- Čl. 22 st. 2. Condition: a president is to be elected. Duty: the president is the deputy the majority of the deputies elected. -/
def electedByMajority : Norm Situation Conduct where
  source := zzh "čl. 22 st. 2"
  scope s := s.officeToFill = true
  deontic := .duty fun s c => c = s.majorityChoice

/-- Čl. V.7 st. 5 with st. 3 and 4. Conditions: the office is to be filled, the three clubs proposed their candidates and the
Assembly confirmed all three; what they decide is one of them. Duty: the president is the one they decided on. Čl. V.4 gives the
provision priority over the cantonal constitution: "Ustavi kantona moraju biti u skladu sa ovim ustavom." -/
def decidedByTheThree : Norm Situation Conduct where
  source := ustav "čl. V.7 st. 5"
  scope s := s.officeToFill = true ∧ s.threeProposed = true ∧ s.threeConfirmed = true ∧ s.choiceOfThree.isCandidate = true
  outranks src := src.jurisdiction = .canton "Zapadnohercegovački"
  deontic := .duty fun s c => c = s.choiceOfThree

theorem unsettled : ¬ Settled electedByMajority decidedByTheThree ∧ ¬ Settled decidedByTheThree electedByMajority :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- With three confirmed candidates the two collide exactly where the two choices differ. -/
theorem conflict_iff {s : Situation} (ho : s.officeToFill = true) (hp : s.threeProposed = true)
    (hc : s.threeConfirmed = true) (hk : s.choiceOfThree.isCandidate = true) :
    GenuineConflictAt electedByMajority decidedByTheThree s ↔ s.majorityChoice ≠ s.choiceOfThree := by
  constructor
  · intro h he
    exact h.1.2.2 s.majorityChoice ⟨rfl, he⟩
  · intro hne
    exact ⟨⟨Norm.applies_of_no_exceptions rfl ho, Norm.applies_of_no_exceptions rfl ⟨ho, hp, hc, hk⟩,
      fun _ h => hne (h.1.symm.trans h.2)⟩, unsettled⟩

/-- Witness: the Assembly confirmed the candidates of the three clubs; they decide that the Bosniak candidate presides, and the
majority of the deputies votes for the Croat candidate. -/
theorem conflict : GenuineConflict electedByMajority decidedByTheThree :=
  ⟨⟨true, true, true, .croatCandidate, .bosniakCandidate⟩, (conflict_iff rfl rfl rfl rfl).2 (by decide)⟩

/-- Under čl. 22 st. 2 the majority may also elect a deputy who is none of the three. -/
theorem conflict_outsider : GenuineConflict electedByMajority decidedByTheThree :=
  ⟨⟨true, true, true, .other 0, .croatCandidate⟩, (conflict_iff rfl rfl rfl rfl).2 (by decide)⟩

/-- Which one to apply: the Constitution of the Federation. That does not settle the collision; it makes čl. 22 st. 2 unlawful
in it. -/
theorem federation_superior : PrevailsBy .superior decidedByTheThree electedByMajority :=
  ⟨Or.inr (Or.inr rfl), fun h => h⟩

end BihLaw.Findings.Bih1564CrossCheck
