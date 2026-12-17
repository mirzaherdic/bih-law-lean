import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0441, cross-check (MH-554)

Second formalization, written without reading `BihLaw.Findings.Bih0441` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-554 and the text in
`corpus/fbih/zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine/`
(2/06 with the eight amending laws applied by the project, not an official consolidation; the act prints
no paragraph numbers, and the act and its amending laws count paragraphs by position, as `meta.json` notes).

**The texts** (Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i
Hercegovine, Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24),
čl. 56 (section "2. Odobrenje za građenje"), as it stands after 4/10 čl. 27:

* st. 1: the Ministry must establish whether the main design is made in line with the conditions of the
  urban planning consent or the location information.
* st. 2: "Prije izdavanja odobrenja za građenje Ministarstvo je dužno strankama u postupku omogućiti uvid u
  glavni projekt."
* st. 3: "Strankama u postupku iz stava 3. ovog člana smatraju se: pravno i/ili fizičko lice na čiji zahtjev
  se vodi postupak izdavanja odobrenja za građenje, vlasnik nekretnine i nosilac drugih stvarnih prava na
  nekretnini za koju se izdaje dozvola, kao i vlasnik i nosilac drugih stvarnih prava na nekretnini koja
  neposredno graniči sa nekretninom za koju se izdaje odobrenje za građenje."
* st. 4: "Strankom u postupku smatra se i jedinica lokalne samouprave, ako ispunjava neki od uvjeta iz stava
  4. ovog člana."
* st. 5–8: the public call to inspect the design, its time limits, a written statement of a party that did
  not respond, and its costs. They state no condition for being a party.
* 4/10 čl. 27 (the edit list): deletes st. 2 ("Ako Ministarstvo prilikom …") with "Dosadašnji st. 3. do 8.
  postaju st. 2. do 7.", and adds a new last paragraph (costs of the call). The references inside the
  renumbered paragraphs ("iz stava 3." in st. 3, "iz stava 4." in st. 4) were not changed.

**The dead rule.** st. 4's conditions: the person is a *jedinica lokalne samouprave* and it meets *one of the
conditions of st. 4* of this article. A condition "iz stava N." is one that paragraph states. The conditions
each paragraph states are listed (`condsOf`): st. 3 states three (the applicant; the owner or holder of
another real right in the property the permit is for; the owner or holder of another real right in a
directly neighbouring property), st. 4 states one, its own: meeting one of the conditions of st. 4
(`meetsSomeOfSt4`), and no other paragraph states a condition for being a party. Which conditions a person
meets is the least relation the text gives (`Meets`, an inductive predicate): a fact condition is met when
the fact holds; st. 4's own condition is met when one of the conditions of st. 4 is met. The circle has no
case to start from, so no situation meets any condition of st. 4 (`not_meets_st4`), and st. 4 is dead
(`defect`), whatever else the local self-government unit is (an owner, a neighbour, the applicant).

**Readings.**

* *'neki od uvjeta iz stava 4.' are the conditions st. 4 states*, as the act uses the words: st. 3 opens
  "Strankama u postupku iz stava 3. ovog člana", the procedure the paragraph it then cited (the former st. 3,
  now st. 2) speaks of. Read as stating no condition at all (`condsOf 4 = []`) the rule is dead the same way.
* *Why it is dead.* Before 4/10 the paragraph was st. 5 and "stava 4." was the list of parties (now st. 3);
  that is what was meant, a reading the defect does not rest on. The repaired rule ("iz stava 3.") is live
  (`repaired_live`): a municipality that owns the plot is a party.
* *'smatra se' as a rule.* st. 4 deems the unit a party; `DeadRule` is about the condition only, so the
  deontic part is a permission to take part (inspect the design under st. 2) and plays no role.
* *'i' in 'vlasnik … i nosilac drugih stvarnih prava'.* Read as alternatives (either the owner or the holder
  of another real right), as a list of parties; it plays no part in the defect, only in `repaired_live`.
-/

namespace BihLaw.Findings.Bih0441CrossCheck

open BihLaw

/-- A person in a procedure for a building permit before the Federal Ministry. -/
structure Situation where
  /-- "jedinica lokalne samouprave" -/
  localSelfGovUnit : Bool
  /-- "pravno i/ili fizičko lice na čiji zahtjev se vodi postupak izdavanja odobrenja za građenje" -/
  applicant : Bool
  /-- "vlasnik nekretnine i nosilac drugih stvarnih prava na nekretnini za koju se izdaje dozvola" -/
  ownerOrRightHolder : Bool
  /-- "vlasnik i nosilac drugih stvarnih prava na nekretnini koja neposredno graniči sa nekretninom za koju se
  izdaje odobrenje za građenje" -/
  neighbourOwnerOrRightHolder : Bool

/-- The conditions for being a party that the paragraphs of čl. 56 state. -/
inductive Cond where
  | applicant
  | ownerOrRightHolder
  | neighbourOwnerOrRightHolder
  /-- st. 4's own condition: "ako ispunjava neki od uvjeta iz stava 4. ovog člana" -/
  | meetsSomeOfSt4
  deriving DecidableEq, Repr

/-- The conditions each paragraph of čl. 56 states (after 4/10). -/
def condsOf : Nat → List Cond
  | 3 => [.applicant, .ownerOrRightHolder, .neighbourOwnerOrRightHolder]
  | 4 => [.meetsSomeOfSt4]
  | _ => []

/-- Which conditions a person meets: the least relation the text gives. -/
inductive Meets (s : Situation) : Cond → Prop where
  | applicant : s.applicant = true → Meets s .applicant
  | owner : s.ownerOrRightHolder = true → Meets s .ownerOrRightHolder
  | neighbour : s.neighbourOwnerOrRightHolder = true → Meets s .neighbourOwnerOrRightHolder
  | st4 (c : Cond) : c ∈ condsOf 4 → Meets s c → Meets s .meetsSomeOfSt4

/-- What st. 4 allows: taking part in the procedure (the inspection of the design under st. 2). -/
structure Participation where
  inspectsDesign : Bool

def zppkz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
    article }

/-- The rule of čl. 56 st. 4 citing paragraph `k`: "Strankom u postupku smatra se i jedinica lokalne
samouprave, ako ispunjava neki od uvjeta iz stava [k]. ovog člana." -/
def partyRule (k : Nat) : Norm Situation Participation :=
  { source := zppkz "čl. 56 st. 4"
    scope := fun s => s.localSelfGovUnit = true ∧ ∃ c ∈ condsOf k, Meets s c
    deontic := .permission fun _ p => p.inspectsDesign = true }

/-- čl. 56 st. 4 as written: "iz stava 4.". -/
def partySt4 : Norm Situation Participation := partyRule 4

/-- No condition st. 4 states is ever met: its only condition is meeting one of its own. -/
theorem not_meets_st4 (s : Situation) : ∀ c, Meets s c → c ∈ condsOf 4 → False := by
  intro c h
  induction h with
  | applicant _ => simp [condsOf]
  | owner _ => simp [condsOf]
  | neighbour _ => simp [condsOf]
  | st4 c' hc' _ ih => exact fun _ => ih hc'

/-- čl. 56 st. 4 is a dead rule. -/
theorem defect : DeadRule partySt4 := by
  intro s ⟨_, c, hc, hm⟩
  exact not_meets_st4 s c hm hc

/-- The repaired st. 4, citing st. 3 (the list of parties, st. 4 before 4/10). -/
def partyRepaired : Norm Situation Participation := partyRule 3

/-- A municipality that owns the plot. -/
def municipalOwner : Situation :=
  { localSelfGovUnit := true, applicant := false, ownerOrRightHolder := true,
    neighbourOwnerOrRightHolder := false }

theorem repaired_live : ¬ DeadRule partyRepaired :=
  not_deadRule_of_scope (s := municipalOwner)
    ⟨rfl, .ownerOrRightHolder, by simp [condsOf], .owner rfl⟩

end BihLaw.Findings.Bih0441CrossCheck
