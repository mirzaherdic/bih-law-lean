import BihLaw.Defeasible

/-!
# BIH-2067 (rejected): the fine of a legal person that gives undeveloped land to another against čl. 21 st. 3 (FBiH Zakon o građevinskom zemljištu čl. 85 st. 1 item 2, čl. 86 st. 1 item 2)

* Čl. 85 st. 1: 'Novčanom kaznom od 600,00 KM do 7.500,00 KM kaznit će se za prekršaj privredno društvo ili drugo pravno lice: … 2. ako kao korisnik
  neizgrađenog gradskog građevinskog zemljišta daje to zemljište drugom licu na privremenenu upotrebu protivno odredbi člana 21. stav 3. ovog zakona.'
* Čl. 86 st. 1: 'Novčanom kaznom od 300,00 KM do 1.500,00 KM kaznit će se za prekršaj fizičko i pravno lice: … 2. ako kao korisnik neizgrađenog
  gradskog građevinskog zemljišta, koristi to zemljište ili prenese pravo korištenja tog zemljišta na drugo lice protivno odredbama člana 21., st. 2. i
  3., i člana 23. st. 1. i 2. ovog zakona.'

Formalized in MH-1492.

**One misdemeanour.** Both points punish the breach of one rule, čl. 21 st. 3 (land may be given to another only for farming), by the same act of the
same user. They bound one fine (`docs/method/conflicts.md`, "Two fine ranges for one act"), and the ranges differ (`collide`).

**Why settled.** For the breach of čl. 21 st. 3 čl. 85 names legal persons only, čl. 86 natural and legal persons. Čl. 85 is strictly narrower, in the same act,
and prevails: 600 to 7.500 KM (`settled`, `not_genuine`). The other breaches čl. 86 lists (own use against čl. 21 st. 2, transfer against čl. 23) are
different facts and are compared apart; with them čl. 86 is only wider (`settled_whole`).

**The words 'i pravno lice' in čl. 86 keep their use**: they open the whole paragraph, and items 1 and 3 and the rest of item 2 fine legal persons
for breaches čl. 85 does not name.
-/

namespace BihLaw.Findings.Bih2067

inductive Breach where
  /-- giving the land to another for a use other than farming (čl. 21 st. 3) -/
  | givenToAnother
  /-- another breach čl. 86 st. 1 item 2 lists (čl. 21 st. 2, čl. 23 st. 1 and 2) -/
  | otherListed
  deriving DecidableEq, Repr

/-- A user of undeveloped town building land who commits a breach, without mitigating circumstances. -/
structure Case where
  legalPerson : Bool
  breach : Breach
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article }

/-- Čl. 85 st. 1 item 2 (quoted above); the conduct is the fine in KM. -/
def art85 : Norm Case Nat :=
  { source := src "čl. 85 st. 1"
    scope := fun s => s.legalPerson = true ∧ s.breach = .givenToAnother
    deontic := .permission fun _ f => 600 ≤ f ∧ f ≤ 7500 }

/-- Čl. 86 st. 1 item 2 (quoted above), for the breach of čl. 21 st. 3: natural and legal persons. -/
def art86 : Norm Case Nat :=
  { source := src "čl. 86 st. 1"
    scope := fun s => s.breach = .givenToAnother
    deontic := .duty fun _ f => 300 ≤ f ∧ f ≤ 1500 }

/-- A company fined 5.000 KM: within čl. 85, above the ceiling of čl. 86. -/
theorem collide : Collide art85 art86 ⟨true, .givenToAnother⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    5000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem settled : Settled art85 art86 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ⟨false, .givenToAnother⟩, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-2067 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict art85 art86 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Čl. 86 st. 1 item 2 with every breach it lists. -/
def art86Whole : Norm Case Nat :=
  { art86 with scope := fun s => s.breach = .givenToAnother ∨ s.breach = .otherListed }

theorem settled_whole : Settled art85 art86Whole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h.2, ⟨false, .givenToAnother⟩, Or.inl rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2067
