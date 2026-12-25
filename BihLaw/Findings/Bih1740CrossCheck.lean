import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1740, cross-check (MH-1534)

Second formalization, written without reading `BihLaw.Findings.Bih1740` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1534 and the texts in `corpus/fbih/`.

**The texts.**

* Porodični zakon Federacije BiH (35/05, 31/14, 32/19), čl. 17: st. 1 "Osobe koje namjeravaju sklopiti brak osobno
  podnose prijavu matičaru u općini u kojoj žele sklopiti brak." St. 2 "Uz prijavu iz stava 1. ovog člana prilažu se
  izvodi iz matične knjige rođenih, a kada je to potrebno i druge isprave."
* Zakon o matičnim knjigama (37/12, 80/14), čl. 6 st. 3: "Kada organi uprave i drugi organi ili pravna lica rješavaju po
  zahtjevu građana ili po službenoj dužnosti o određenim pravima i dužnostima građana, a za rješavanje tih zahtjeva
  potrebne su činjenice ili podaci iz matičnih knjiga, dužni su dokaz o tim činjenicama i podacima pribaviti po službenoj
  dužnosti od organa uprave općine i grada nadležnog za matične knjige …".

**Does čl. 6 st. 3 govern the application to marry?** The registrar is a civil servant of the municipality (PZ čl. 7
st. 2). On the couple's application the registrar checks the conditions of the marriage (čl. 18 st. 1), refuses it when
one is missing (st. 2), and the municipal service then decides by "rješenje" (st. 3). That is deciding on citizens' request about
a right of theirs. Age (čl. 15) and kinship (čl. 12) are facts of the birth register, which is why the extract is asked for.

**Can both be honoured?** Read as two unrelated acts they could: the couple encloses the extract and the body obtains
the same proof again (`joint_if_not_exclusive`). That is not what čl. 6 st. 3 means. A duty to obtain proof "po
službenoj dužnosti" says who supplies it, the body and not the party. The law on administrative procedure, which čl. 6
st. 1 applies, says it in so many words: "ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne
isprave o činjenicama o kojima organi uprave … vode službene evidencije. Podaci o tim činjenicama pribavljaju se po
službenoj dužnosti" (Zakon o upravnom postupku čl. 158 st. 4). The ministry reads the two provisions as
incompatible too: Uputstvo o načinu vođenja matičnih knjiga čl. 26 st. 5 makes the application to marry an *exception*
("Izuzetno") to obtaining proof ex officio and sends the party to PZ čl. 17.

**Priority.** PZ čl. 17 st. 2 is the special rule (one kind of request) and the earlier one (published 20 June 2005,
in force on the eighth day); čl. 6 st. 3 is the general and later one (published 3 May 2012, in force on the eighth
day). They point opposite ways. No clause orders them: the 2012 law names the Porodični zakon only for the *entry* of
a concluded marriage (čl. 24), not for the evidence in the application. The Uputstvo is a bylaw and cannot decide
between two laws.

**What the situation type leaves out.** Every situation here concerns persons whose birth is entered in a register
of the Federation, as čl. 6 st. 3 presupposes ("organa uprave općine i grada nadležnog za matične knjige"). Persons born
elsewhere are outside the comparison; for them only PZ čl. 17 st. 2 speaks. The restriction is put in the type and
not in the scope of čl. 6 st. 3 (`docs/method/formalizing.md`): inside the matter both regulate, the application to
marry is one case of the general rule.
-/

namespace BihLaw.Findings.Bih1740CrossCheck

open BihLaw

/-- What is asked of the body, or what it deals with of its own motion. -/
inductive Matter where
  /-- the application of a couple to marry (PZ čl. 17 st. 1) -/
  | marriageApplication
  /-- any other matter: whether a citizen's right or duty is decided, and whether register facts are needed for it -/
  | other (decidesRightOrDuty needsRegisterFacts : Bool)

/-- "rješavaju … o određenim pravima i dužnostima građana". The application to marry is such a matter (PZ čl. 18). -/
def Matter.DecidesRight : Matter → Prop
  | .marriageApplication => True
  | .other d _ => d = true

/-- "potrebne su činjenice ili podaci iz matičnih knjiga". For a marriage: age and kinship (PZ čl. 12, 15, 17 st. 2). -/
def Matter.NeedsRegisterFacts : Matter → Prop
  | .marriageApplication => True
  | .other _ n => n = true

/-- A matter before a body of the Federation, about persons whose birth is entered in a register of the Federation. -/
structure Situation where
  matter : Matter

/-- Who supplies the proof of the facts in the birth register. -/
structure Conduct where
  /-- the party has to enclose the extract -/
  partySupplies : Bool
  /-- the body obtains the proof from the body that keeps the register -/
  bodyObtains : Bool

def familySource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Porodični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)"
    article := "čl. 17 st. 2" }

def registerSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o matičnim knjigama"
    gazette := "Službene novine Federacije BiH 37/12, 80/14"
    article := "čl. 6 st. 3" }

/-- PZ čl. 17 st. 2. Condition: an application to marry under st. 1. The birth-register extracts are enclosed with it, by
those who file it. -/
def extractsEnclosed : Norm Situation Conduct :=
  { source := familySource
    enacted := 20050628
    scope := fun s => s.matter = .marriageApplication
    deontic := .duty fun _ c => c.partySupplies = true }

/-- ZMK čl. 6 st. 3. Conditions: a body decides, on request or of its own motion, on rights or duties of citizens, and
facts from the registers are needed for it. The body obtains the proof ex officio; the party is not made to supply it. -/
def obtainedExOfficio : Norm Situation Conduct :=
  { source := registerSource
    enacted := 20120511
    scope := fun s => s.matter.DecidesRight ∧ s.matter.NeedsRegisterFacts
    deontic := .duty fun _ c => c.bodyObtains = true ∧ c.partySupplies = false }

def witness : Situation := { matter := .marriageApplication }

theorem collide : Collide extractsEnclosed obtainedExOfficio witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨trivial, trivial⟩,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2.2)⟩

/-- The application to marry is one of the matters of čl. 6 st. 3. -/
theorem specialis : PrevailsBy .specialis extractsEnclosed obtainedExOfficio := by
  refine ⟨rfl, rfl, ?_, { matter := .other true true }, ⟨rfl, rfl⟩, fun h => nomatch h⟩
  intro ⟨m⟩ h
  cases (show m = .marriageApplication from h)
  exact ⟨trivial, trivial⟩

/-- čl. 6 st. 3 is the later rule. -/
theorem posterior : PrevailsBy .posterior obtainedExOfficio extractsEnclosed :=
  ⟨rfl, rfl, (show registerSource.act ≠ familySource.act by decide), (show 0 < 20050628 by decide),
    (show 20050628 < 20120511 by decide)⟩

/-- Witness: two persons whose births are entered in registers of the Federation apply to marry. PZ čl. 17 st. 2 has
them enclose their birth-register extracts; čl. 6 st. 3 has the body, which decides on their request and needs the facts
of the birth register, obtain the proof itself instead of asking them for it. -/
theorem conflict : GenuineConflict extractsEnclosed obtainedExOfficio :=
  ⟨witness, collide, unsettled_specialis_posterior specialis posterior⟩

/-- The conflict rests on reading "po službenoj dužnosti" as relieving the party. Were it only a duty to obtain the
proof as well, one conduct would meet both: the couple encloses the extracts and the body obtains them again. -/
theorem joint_if_not_exclusive :
    ∃ c : Conduct, c.partySupplies = true ∧ c.bodyObtains = true :=
  ⟨⟨true, true⟩, rfl, rfl⟩

end BihLaw.Findings.Bih1740CrossCheck
