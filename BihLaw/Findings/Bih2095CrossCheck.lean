import BihLaw.Defeasible

/-!
# BIH-2095, cross-check (MH-1846)

Second formalization, written without reading `BihLaw.Findings.Bih2095` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1846 and the text in `corpus/`.

Porodični zakon FBiH.

* Čl. 249 st. 1: "U postupku za izdržavanje maloljetnog djeteta ili punoljetnog djeteta nad kojim roditelji ostvaruju
  roditeljsko staranje, sud može po službenoj dužnosti odrediti privremene mjere radi davanja izdržavanja." St. 2: "U ostalim
  parnicama za izdržavanje sud će odrediti privremene mjere radi davanja izdržavanja samo na prijedlog osobe koja traži
  izdržavanje." St. 3: the measure is ordered if the facts on which the right depends are made probable.
* Čl. 376 st. 1: "Privremene mjere osiguranja radi izdržavanja maloljetnog djeteta ili punoljetnog djeteta iz stava 2. član
  216. ovog Zakona sud će, ako za to postoji potreba, odrediti i provesti po službenoj dužnosti."
* Čl. 216 st. 2: "Ako je punoljetno dijete zbog bolesti, fizičkih ili psihičkih nedostataka nesposobno za rad, a nema dovoljno
  sredstava za život ili ih ne može ostvariti iz svoje imovine, roditelji su dužni izdržavati ga dok ta nesposobnost traje."
* Čl. 158 st. 1: parents exercise parental care after majority only by a court decision, for a child deprived of capacity or
  limited in it. Incapacity for work needs no such decision, so the two classes of adult children differ.

**One measure, two names.** Čl. 377 st. 1 says that the 'privremena mjera radi izdržavanja' may order the opponent to give
maintenance: the 'privremene mjere radi davanja izdržavanja' of čl. 249. Čl. 373 st. 2 has it ordered before and during
maintenance disputes, so also in the suits of čl. 249.

**Other rules looked at.** Čl. 276 covers minors and spouses in other disputes. Čl. 376 st. 3 lets the guardianship authority
propose a measure; in the witness it has not. Čl. 357 and 379 refer to the law on civil procedure only where this act has no
rule of its own. No clause says that čl. 249 or čl. 376 prevails.

**Changed after the comparison.** In the module committed blind probability was a plain fact of the case.
It is now an open term, as `docs/method/formalizing.md` asks, and the open terms are on the `Claim`. Nothing else changed.
-/

namespace BihLaw.Findings.Bih2095CrossCheck

open BihLaw

/-- Who asks for maintenance. -/
inductive Claimant where
  | minorChild
  | adultChild
  /-- a spouse, an extramarital partner, a parent or another person with a right under part V -/
  | other
  deriving DecidableEq, Repr

/-- The circumstances of the claim, which the court weighs when it determines an open term. -/
structure Claim where
  description : String
  deriving DecidableEq, Repr

/-- A claim for maintenance before the court. -/
structure Situation where
  claim : Claim
  claimant : Claimant
  /-- the parents exercise parental care over the adult child (čl. 158 st. 1) -/
  continuedCare : Bool
  /-- unable to work through illness, physical or mental defects (čl. 216 st. 2) -/
  unableToWork : Bool
  /-- has not enough means to live, or cannot get them from own property (čl. 216 st. 2) -/
  lacksMeans : Bool
  /-- a suit for maintenance is pending (čl. 249: 'parnica za izdržavanje') -/
  maintenanceSuit : Bool
  /-- another procedure deciding on the child's rights and interests is pending (čl. 373 st. 4) -/
  otherChildProcedure : Bool
  /-- the person seeking maintenance has proposed the measure -/
  proposed : Bool
  /-- danger to important interests, or of frustrated enforcement, is made probable (čl. 375 st. 1) -/
  dangerProbable : Bool
  /-- the claim is only for an increase after a parent's means grew (čl. 375 st. 3, 'osim ako') -/
  increaseOnly : Bool
  deriving DecidableEq, Repr

/-- What the court does about an interim measure of maintenance. -/
inductive Conduct where
  | order
  | noOrder
  deriving DecidableEq, Repr

def pzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Porodični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)"
    article }

/-- Čl. 376 st. 1, 'ako za to postoji potreba'. -/
def potreba : OpenTerm Claim where
  term := "ako za to postoji potreba"
  source := pzSource "čl. 376 st. 1"
  decidedBy := "the court"
  why := "the act does not say when an interim measure is needed; the court weighs the child's circumstances"

/-- Čl. 249 st. 3, and in the same sense čl. 375 st. 1. -/
def vjerovatno : OpenTerm Claim where
  term := "ako se učini vjerovatnim postojanje činjenica od kojih zavisi pravo na izdržavanje"
  source := pzSource "čl. 249 st. 3"
  decidedBy := "the court"
  why := "whether the facts are made probable is a judgment on the evidence of the case"

/-- The adult child of čl. 216 st. 2. -/
def adult216 (s : Situation) : Prop :=
  s.claimant = .adultChild ∧ s.unableToWork = true ∧ s.lacksMeans = true

/-- The cases of čl. 249 st. 1: a minor, or an adult child under continued parental care. -/
def par1 (s : Situation) : Prop :=
  s.claimant = .minorChild ∨ (s.claimant = .adultChild ∧ s.continuedCare = true)

/-- Čl. 375 st. 1 with st. 3: the duty is probable, and danger is made probable or, for a child of čl. 376 st. 1, presumed
unless the claim is only for an increase. -/
def conditions375 (s : Situation) : Prop :=
  vjerovatno.Holds s.claim ∧ (s.dangerProbable = true ∨ s.increaseOnly = false)

/-- Čl. 249 st. 2: a maintenance suit other than those of st. 1. The court may order the measure 'samo na prijedlog osobe
koja traži izdržavanje': an order without that proposal is unlawful. -/
def onlyOnProposal : Norm Situation Conduct where
  source := pzSource "čl. 249 st. 2"
  enacted := 20050628
  scope s := s.maintenanceSuit = true ∧ ¬ par1 s
  deontic := .duty fun s c => c = .order → s.proposed = true

/-- Čl. 376 st. 1 for the persons `who`: need, the conditions of čl. 375, in a maintenance dispute, before it (čl. 373 st. 2)
or in another procedure on the child (čl. 373 st. 4), so at any stage. The court must ('sud će') order the measure of its own
motion: whether or not anyone proposed it. -/
def exOfficioFor (who : Situation → Prop) : Norm Situation Conduct where
  source := pzSource "čl. 376 st. 1"
  enacted := 20050628
  scope s := who s ∧ potreba.Holds s.claim ∧ conditions375 s
  deontic := .duty fun _ c => c = .order

/-- The whole paragraph: a minor child or the adult child of čl. 216 st. 2. -/
def exOfficio : Norm Situation Conduct :=
  exOfficioFor fun s => s.claimant = .minorChild ∨ adult216 s

/-- An adult child whom illness makes unable to work, without means, keeps full legal capacity, so no court decided on
continued parental care. The child sues a parent for maintenance. Nobody proposes a measure. -/
def witness (c : Claim) : Situation := ⟨c, .adultChild, false, true, true, true, false, false, false, false⟩

/-- A spouse's suit for maintenance: čl. 249 st. 2 only. -/
def spouse (c : Claim) : Situation := ⟨c, .other, false, true, true, true, false, false, false, false⟩

/-- The adult child of `witness` with parental care continued: čl. 376 st. 1, but čl. 249 st. 1 and not st. 2. -/
def underCare (c : Claim) : Situation := { witness c with continuedCare := true }

theorem witness_not_par1 (c : Claim) : ¬ par1 (witness c) := by
  simp [par1, witness]

theorem adult216_witness (c : Claim) : adult216 (witness c) := ⟨rfl, rfl, rfl⟩

/-- The collision, for any reading of čl. 376 st. 1 that takes in the adult child of čl. 216 st. 2 and leaves out other
persons. The conditions cross (`spouse`, `underCare`), so *lex specialis* orders neither. -/
theorem conflict_for (who : Situation → Prop) (c : Claim) (hw : who (witness c)) (hc : who (underCare c))
    (hs : ¬ who (spouse c)) (h : Determined [potreba, vjerovatno] c) :
    GenuineConflict onlyOnProposal (exOfficioFor who) :=
  have hn : potreba.Holds c := h _ (by simp)
  have hp : vjerovatno.Holds c := h _ (by simp)
  ⟨witness c,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, witness_not_par1 c⟩,
      Norm.applies_of_no_exceptions rfl ⟨hw, hn, hp, Or.inr rfl⟩,
      fun _ hcc => by have := hcc.1 hcc.2; cases this⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := spouse c) ⟨rfl, by simp [par1, spouse]⟩ (fun hb => hs hb.1))
      (not_moreSpecific_of (t := underCare c) ⟨hc, hn, hp, Or.inr rfl⟩ (fun ha => ha.2 (Or.inr ⟨rfl, rfl⟩)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- If the court finds the claim of `witness` probable and a measure needed, čl. 376 st. 1 makes it order one of its own
motion, and čl. 249 st. 2 forbids any order, since the child has proposed none. -/
theorem conflict (c : Claim) (h : Determined [potreba, vjerovatno] c) : GenuineConflict onlyOnProposal exOfficio :=
  conflict_for _ c (Or.inr (adult216_witness c)) (Or.inr ⟨rfl, rfl, rfl⟩) (by simp [adult216, spouse]) h

/-- The same when only the second class of čl. 376 st. 1, the adult child, is compared with čl. 249 st. 2. -/
theorem conflict_adult_class (c : Claim) (h : Determined [potreba, vjerovatno] c) :
    GenuineConflict onlyOnProposal (exOfficioFor adult216) :=
  conflict_for _ c (adult216_witness c) ⟨rfl, rfl, rfl⟩ (by simp [adult216, spouse]) h

/-- Once the claimant has proposed the measure, nothing collides: the clash is only over the proposal. -/
theorem no_collision_with_proposal {s : Situation} (h : s.proposed = true) :
    ¬ Collide onlyOnProposal exOfficio s :=
  fun ⟨_, _, hn⟩ => hn .order ⟨fun _ => h, rfl⟩

/-- No collision for a minor or an adult child under continued parental care: čl. 249 st. 2 leaves them to st. 1. -/
theorem no_collision_par1 {s : Situation} (h : par1 s) : ¬ Collide onlyOnProposal exOfficio s :=
  fun hc => hc.1.1.2 h

end BihLaw.Findings.Bih2095CrossCheck
