import BihLaw.Defeasible

/-!
# BIH-1839: establishing one personal name for a person entered under different names: the names law is not applied (FBiH Uputstvo o načinu vođenja matičnih knjiga tač. 54 st. 9), and the ministry acts in accordance with the rules on personal names (FBiH Zakon o matičnim knjigama čl. 50 st. 2)

Formalized in MH-1345; the conditions of the two rules completed in the cross-check (MH-1701). A ministry's instruction against the law it is issued under: Uputstvo o načinu vođenja matičnih knjiga (Službene novine
Federacije BiH 51/13; tač. 54 replaced by 6/15, published 28. 1. 2015, in force the next day) and Zakon o matičnim knjigama (ZMK; 37/12,
80/14).

* Tač. 54 st. 9: 'U rješavanju zahtjeva iz ove tačke ne primjenjuje se Zakon o ličnom imenu.' St. 2: the requests are those of ZMK čl. 50a st. 1.
* ZMK čl. 50 st. 2: 'Utvrđivanje identiteta lica za koja su lična imena različito upisana u matičnim knjigama i identifikacionim dokumentima
  vrši kantonalno ministarstvo u skladu sa propisima o ličnom imenu o čemu se donosi rješenje …'
* ZMK čl. 50a st. 1: 'Utvrđivanje identiteta lica i ličnog imena tog lica postoji onda kada je za isto lice lično ime različito upisano u matičnu
  knjigu rođenih i ostale matične knjige ili u matičnu knjigu rođenih i identifikacijske ili druge dokumente tog lica …'

**One and the same request.** Čl. 50 st. 3 describes the establishing of st. 2 as čl. 50a st. 2 does (is it one person; then one name at the
party's request; the others annulled), and tač. 54 st. 1 itself says that the two articles 'se odnose na isto pitanje'.

**Čl. 50 st. 2 is in force beside čl. 50a.** The same article of the amending law (80/14 čl. 16) added čl. 50a and, to čl. 50, st. 3 ('Utvrđivanje
identiteta iz stava 2. ovog člana sastoji se u tome …') and st. 4 ('Odredbe st. 2. i 3. ovog člana primjenjuju se i na umrlo lice'). The legislator
left st. 2 as it was and built on it. Čl. 50a does not say that the names rules are not applied, and its st. 5 lets the instruction regulate the
procedure 'bliže', not against čl. 50. Tač. 54 st. 1 reconciles st. 3 and 4 with čl. 50a and passes over st. 2.

**What the reference asks.** Where the rules on personal names regulate a question that the request raises, the ministry applies them. The Zakon o
ličnom imenu (7/12) has no chapter on differing entries, but some of its rules reach such a request. The witness uses čl. 15 st. 3 and 4: with a
request through a proxy goes the applicant's certified statement on the name 'kojim se ubuduće u pravnom saobraćaju želi koristiti'. Where it
regulates nothing, both are met (`apart_if_nothing_regulated`). The instruction names this law, and the corpus holds no other act on names.

**Priority.** The ranks differ and no clause of the law gives way to the instruction, so nothing settles the pair.

**What this rests on.** Were čl. 50a read as replacing čl. 50 st. 2 for these requests, nothing would collide (`not_genuine_if_50a_replaces`). And were
čl. 15 and the other rules on a *change* of name held not to reach the *establishing* of a name even through čl. 50 st. 2, the reference
would be empty; it is read as having an effect.
-/

namespace BihLaw.Findings.Bih1839

open BihLaw

/-- A request to a cantonal ministry about a person's name. -/
structure Request where
  /-- the name in the register of births differs from the name in the person's other registers -/
  differsBetweenRegisters : Bool
  /-- the name in the registers differs from the name in the person's identity documents -/
  differsFromIdentityDocuments : Bool
  /-- a deceased person whose relatives have no succession or other legal interest tied to the name (ZMK čl. 50a st. 3) -/
  deceasedWithoutInterest : Bool
  /-- the name was only wrongly copied from a decision, a religious register or another register of births (ZMK čl. 47 st. 4) -/
  miscopied : Bool
  /-- the request raises a question that the rules on personal names regulate -/
  regulatedByNamesRules : Bool
  deriving DecidableEq, Repr

/-- How the ministry handles the request. -/
structure Handling where
  appliesNamesRules : Bool
  deriving DecidableEq, Repr

def zmkSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- ZMK čl. 47 st. 4: the name is established by the ministry 'osim u slučajevima kada se radi o pogrešnom prepisu ličnog imena …, o čemu odlučuje
općinska i gradska služba za matične knjige'. It takes the case out of both rules (added in the cross-check, MH-1701). -/
def miscopy : Exception Request := { source := zmkSrc "čl. 47 st. 4", holds := fun r => r.miscopied = true }

/-- Tač. 54 st. 9 with st. 2 and 5 (quoted above). Conditions encoded: a request to establish identity and name after differing entries, between the
registers or between them and the identity documents; for a deceased person, with the relatives' legal interest. Compliant: the names law is not
applied. -/
def notApplied : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
        gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article := "čl. 54 st. 9" }
    enacted := 20150129
    scope := fun r => (r.differsBetweenRegisters = true ∨ r.differsFromIdentityDocuments = true) ∧ r.deceasedWithoutInterest = false
    exceptions := [miscopy]
    deontic := .duty fun _ h => h.appliesNamesRules = false }

/-- ZMK čl. 50 st. 2 (quoted above). Condition encoded: the names differ between the registers and the identity documents. Compliant: the names rules are applied to every question
they regulate. -/
def inAccordance : Norm Request Handling :=
  { source := zmkSrc "čl. 50 st. 2"
    enacted := 20120511
    scope := fun r => r.differsFromIdentityDocuments = true
    exceptions := [miscopy]
    deontic := .duty fun r h => r.regulatedByNamesRules = true → h.appliesNamesRules = true }

/-- 'Mehmed' in the register of births, 'Meho' in the identity card; the request comes through a proxy (names law čl. 15 st. 3 and 4). -/
def witness : Request := 
  { differsBetweenRegisters := false, differsFromIdentityDocuments := true, deceasedWithoutInterest := false, miscopied := false
    regulatedByNamesRules := true }

/-- The witness in words: a man is 'Mehmed' in the register of births and 'Meho' in his identity card. His proxy asks the cantonal ministry to
establish one name and brings no certified statement of his own on the name he will use. The law has the ministry decide in accordance with the
rules on personal names, which ask for that statement; the instruction says that the names law is not applied. The ministry cannot do both. -/
theorem conflict : GenuineConflict notApplied inAccordance :=
  ⟨witness,
    ⟨⟨⟨Or.inr rfl, rfl⟩, by simp [notApplied, miscopy, witness]⟩, ⟨rfl, by simp [inAccordance, miscopy, witness]⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans (h.2 rfl))⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a request that raises no question regulated by the names rules meets both. -/
theorem apart_if_nothing_regulated (r : Request) (h : r.regulatedByNamesRules = false) : ¬ Collide notApplied inAccordance r :=
  fun ⟨_, _, hc⟩ => hc ⟨false⟩ ⟨rfl, fun h' => Bool.noConfusion (h.symm.trans h')⟩

/-- ZMK čl. 50 st. 2 under a reading **not** taken: čl. 50a takes these requests out of it. -/
def inAccordanceUnless50a : Norm Request Handling :=
  { inAccordance with
    exceptions := [{ source := zmkSrc "čl. 50a", holds := fun r => r.differsFromIdentityDocuments = true }] }

theorem not_genuine_if_50a_replaces : ¬ GenuineConflict notApplied inAccordanceUnless50a :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

end BihLaw.Findings.Bih1839
