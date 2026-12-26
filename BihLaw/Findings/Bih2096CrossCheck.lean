import BihLaw.Defeasible

/-!
# BIH-2096, cross-check (MH-1846)

Second formalization, written without reading `BihLaw.Findings.Bih2096` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1846 and the text in `corpus/`.

Porodični zakon FBiH.

* Čl. 249 st. 1: "U postupku za izdržavanje maloljetnog djeteta ili punoljetnog djeteta nad kojim roditelji ostvaruju
  roditeljsko staranje, sud može po službenoj dužnosti odrediti privremene mjere radi davanja izdržavanja." St. 3: the measure
  is ordered if the facts on which the right depends are made probable.
* Čl. 376 st. 1: interim measures for a minor child or 'punoljetnog djeteta iz stava 2. član 216.' are ordered ex officio.
  St. 2: "U drugim slučajevima mjere osiguranja radi izdržavanja sud može odrediti samo na prijedlog povjerioca izdržavanja."
  St. 3: "Organ starateljstva može podnijeti prijedlog za određivanje mjere osiguranja kada je prema odredbama ovog Zakona
  ovlašćen podnijeti prijedlog za izvršenje."
* Čl. 158 st. 1: "Sud u vanparničnom postupku može odlučiti da roditelji ostvaruju roditeljsko staranje i nakon punoljetstva
  djeteta kojem je oduzeta ili ograničena poslovna sposobnost, ukoliko su roditelji sposobni i pristanu na to."
* Čl. 216 st. 2: an adult child unable to work through illness or defects **and** without enough means.

**The class exists.** Čl. 158 asks for removed or limited legal capacity, not for incapacity for work or want of means. Such a
child may have a claim: čl. 159 st. 1 applies the act's rules on the duties of parents to the parents who exercise care after
majority, and čl. 216 st. 1 gives maintenance during regular schooling up to the age of 26, also to a child able to work.

**One measure.** Čl. 373 st. 1 counts the 'privremena mjera radi izdržavanja' among the 'mjere osiguranja', and čl. 377 st. 1
lets it order the giving of maintenance: the measure of čl. 249. No clause says that čl. 249 or čl. 376 prevails.

**Changed after the comparison.** In the module committed blind probability was a plain fact of the case.
Now it is an open term, as `docs/method/formalizing.md` asks, on the `Claim`. Nothing else changed.
-/

namespace BihLaw.Findings.Bih2096CrossCheck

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
  /-- the child's legal capacity was removed or limited (čl. 158 st. 1) -/
  capacityRemovedOrLimited : Bool
  /-- a court decided, with the consent of capable parents, that they exercise parental care after majority (čl. 158 st. 1) -/
  careDecision : Bool
  /-- unable to work through illness, physical or mental defects (čl. 216 st. 2) -/
  unableToWork : Bool
  /-- has not enough means to live, or cannot get them from own property (čl. 216 st. 2) -/
  lacksMeans : Bool
  /-- a procedure for maintenance is pending (čl. 249 st. 1) -/
  maintenanceProcedure : Bool
  /-- the maintenance creditor has proposed the measure -/
  creditorProposed : Bool
  /-- the guardianship authority, authorised to propose enforcement, has proposed it (čl. 376 st. 3) -/
  authorityProposed : Bool
  deriving DecidableEq, Repr

/-- What the court orders. -/
inductive Conduct where
  | nothing
  /-- 'privremena mjera' (čl. 373 st. 2) -/
  | interim
  /-- 'prethodna mjera' (čl. 373 st. 3), of which čl. 249 does not speak -/
  | prior
  deriving DecidableEq, Repr

def pzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Porodični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)"
    article }

/-- Čl. 249 st. 3, and in the same sense čl. 375 st. 1. -/
def vjerovatno : OpenTerm Claim where
  term := "ako se učini vjerovatnim postojanje činjenica od kojih zavisi pravo na izdržavanje"
  source := pzSource "čl. 249 st. 3"
  decidedBy := "the court"
  why := "whether the facts are made probable is a judgment on the evidence of the case"

/-- An adult child over whom the parents exercise parental care (čl. 158 st. 1). -/
def adultUnderCare (s : Situation) : Prop :=
  s.claimant = .adultChild ∧ s.capacityRemovedOrLimited = true ∧ s.careDecision = true

/-- The adult child of čl. 216 st. 2: both conditions ('a nema dovoljno sredstava'). -/
def adult216 (s : Situation) : Prop :=
  s.claimant = .adultChild ∧ s.unableToWork = true ∧ s.lacksMeans = true

/-- Čl. 249 st. 1 with st. 3, for the persons `who`: in a procedure for their maintenance, the facts made probable, the court
may order an interim measure of its own motion: whether or not anyone proposed it. -/
def mayExOfficioFor (who : Situation → Prop) : Norm Situation Conduct where
  source := pzSource "čl. 249 st. 1"
  enacted := 20050628
  scope s := who s ∧ s.maintenanceProcedure = true ∧ vjerovatno.Holds s.claim
  deontic := .permission fun _ c => c = .interim

/-- The whole paragraph: a minor child, or an adult child under parental care. -/
def mayExOfficio : Norm Situation Conduct :=
  mayExOfficioFor fun s => s.claimant = .minorChild ∨ adultUnderCare s

/-- Čl. 376 st. 2: 'u drugim slučajevima', neither a minor child nor the adult child of čl. 216 st. 2. Any measure of
security, interim or prior, only on the creditor's proposal, or that of the guardianship authority under st. 3. -/
def onlyOnProposal : Norm Situation Conduct where
  source := pzSource "čl. 376 st. 2"
  enacted := 20050628
  scope s := ¬ (s.claimant = .minorChild ∨ adult216 s)
  deontic := .duty fun s c => c ≠ .nothing → s.creditorProposed = true ∨ s.authorityProposed = true

/-- An adult child with limited legal capacity, over whom a court let the parents keep parental care, attends regular
schooling and is able to work. In the procedure for the child's maintenance nobody proposes an interim measure. -/
def witness (c : Claim) : Situation := ⟨c, .adultChild, true, true, false, true, true, false, false⟩

/-- An adult child under parental care who is unable to work but has means of their own: the other case of the claim. -/
def withMeans (c : Claim) : Situation := { witness c with unableToWork := true, lacksMeans := false }

/-- An adult child under parental care, unable to work and without means: čl. 249 st. 1 and čl. 376 st. 1, not st. 2. -/
def unable (c : Claim) : Situation := { witness c with unableToWork := true }

/-- A spouse's suit: čl. 376 st. 2 only. -/
def spouse (c : Claim) : Situation := ⟨c, .other, false, false, true, true, true, false, false⟩

/-- The pair is not ordered by *lex specialis* on any reading of čl. 249 st. 1 that takes in the adult child under care and
leaves out other persons: the conditions cross (`unable`, `spouse`). -/
theorem unsettled_for (who : Situation → Prop) (c : Claim) (h : vjerovatno.Holds c) (hc : who (unable c))
    (hs : ¬ who (spouse c)) :
    ¬ Settled (mayExOfficioFor who) onlyOnProposal ∧ ¬ Settled onlyOnProposal (mayExOfficioFor who) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := unable c) ⟨hc, rfl, h⟩ (fun hb => hb (Or.inr ⟨rfl, rfl, rfl⟩)))
    (not_moreSpecific_of (t := spouse c) (by simp [onlyOnProposal, adult216, spouse]) (fun ha => hs ha.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- If the court finds the claim of `witness` probable, čl. 249 st. 1 lets the court order the interim measure of its own motion, since the parents exercise parental
care; čl. 376 st. 2 forbids it without a proposal, since the child is able to work and so is not the child of čl. 216 st. 2. -/
theorem conflict (c : Claim) (h : Determined [vjerovatno] c) : GenuineConflict mayExOfficio onlyOnProposal :=
  ⟨witness c,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, rfl, rfl⟩, rfl, h _ (by simp)⟩,
      Norm.applies_of_no_exceptions rfl (by simp [onlyOnProposal, adult216, witness]),
      .interim, rfl, fun h => by have := h (by decide); simp [witness] at this⟩,
    unsettled_for _ c (h _ (by simp)) (Or.inr ⟨rfl, rfl, rfl⟩) (by simp [adultUnderCare, spouse])⟩

/-- The same when only the second class of čl. 249 st. 1, the adult child under care, is compared. -/
theorem conflict_adult_class (c : Claim) (h : Determined [vjerovatno] c) :
    GenuineConflict (mayExOfficioFor adultUnderCare) onlyOnProposal :=
  ⟨witness c,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl, h _ (by simp)⟩,
      Norm.applies_of_no_exceptions rfl (by simp [onlyOnProposal, adult216, witness]),
      .interim, rfl, fun h => by have := h (by decide); simp [witness] at this⟩,
    unsettled_for _ c (h _ (by simp)) ⟨rfl, rfl, rfl⟩ (by simp [adultUnderCare, spouse])⟩

/-- The child with means of their own meets the same collision. -/
theorem conflict_with_means (c : Claim) (h : Determined [vjerovatno] c) :
    GenuineConflictAt mayExOfficio onlyOnProposal (withMeans c) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, rfl, rfl⟩, rfl, h _ (by simp)⟩,
      Norm.applies_of_no_exceptions rfl (by simp [onlyOnProposal, adult216, withMeans, witness]),
      .interim, rfl, fun h => by have := h (by decide); simp [withMeans, witness] at this⟩,
    unsettled_for _ c (h _ (by simp)) (Or.inr ⟨rfl, rfl, rfl⟩) (by simp [adultUnderCare, spouse])⟩

/-- With the creditor's proposal nothing collides. -/
theorem no_collision_with_proposal {s : Situation} (h : s.creditorProposed = true) :
    ¬ Collide mayExOfficio onlyOnProposal s :=
  fun ⟨_, _, _, _, hn⟩ => hn (fun _ => Or.inl h)

/-- For a minor child or the adult child of čl. 216 st. 2 nothing collides: čl. 376 st. 1 also acts ex officio. -/
theorem no_collision_par1 {s : Situation} (h : s.claimant = .minorChild ∨ adult216 s) :
    ¬ Collide mayExOfficio onlyOnProposal s :=
  fun hc => hc.2.1.1 h

end BihLaw.Findings.Bih2096CrossCheck
