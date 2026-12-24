import BihLaw.Defeasible

/-!
# BIH-1738 (rejected): establishing the name of a deceased person: without a condition (FBiH Zakon o matičnim knjigama čl. 50 st. 4) vs only for a legal interest of relatives (čl. 50a st. 3)

Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14; 80/14 applied in the corpus). Formalized in MH-1271.

* Čl. 50 st. 2: 'Utvrđivanje identiteta lica za koja su lična imena različito upisana u matičnim knjigama i identifikacionim dokumentima vrši
  kantonalno ministarstvo …'; st. 3: one name is then established and the others annulled; st. 4: 'Odredbe st. 2. i 3. ovog člana primjenjuju
  se i na umrlo lice.'
* Čl. 50a st. 1: the same procedure where the name is entered differently in the register of births and in the other registers or in
  'identifikacijske ili druge dokumente'. St. 3: 'Utvrđivanje ličnog imena prema uvjetima iz stava 1. ovog člana može se vršiti i za umrlo lice,
  što se čini samo u slučaju ako su određeni nasljednopravni ili drugi na zakonu zasnovani pravni interesi srodnika vezani uz lično ime umrlog
  lica, s tim da u tom postupku ne smiju biti povrijeđena prava trećih lica stečena pravnim poslovima za života umrlog …'

**Why it is no defect.** Čl. 50 st. 4 says that the procedure exists for the deceased; čl. 50a st. 3 says when it may be used for them.
'Samo u slučaju ako' forbids it in the remaining cases. Those are a strict part of the cases of čl. 50 st. 4, in the same act, so the special
rule prevails (`settled`). Nothing in čl. 50 says that it applies notwithstanding čl. 50a. Both provisions were inserted by one article of
80/14 (čl. 16), and čl. 47 st. 4 sends the establishing of a name to čl. 50a. The ministry's instruction reads them so (51/13, tač. 54 st. 1: they
apply 'u okviru odredbi člana 50a. … kao jedinstvena cjelina, jer se odnose na isto pitanje'; tač. 123 st. 1); a bylaw does not order two
paragraphs of a law, and the proof does not use it.

Modelling choices.
* A situation is a request about a person whose name differs between the register of births and an identity document, the case both articles
  describe. Čl. 50a also covers a difference from another register or another document. A name that differs only between another
  register and an identity document differs from the register of births in one of them (čl. 2 st. 4: that register is the basic one), so
  čl. 50a governs it too, and the comparison is the same.
* Čl. 50a st. 3 is encoded as what it forbids: establishing the name of a deceased person where one of its two conditions fails.
-/

namespace BihLaw.Findings.Bih1738

open BihLaw

/-- A request to settle a name that differs between the register of births and an identity document. -/
structure Request where
  /-- the person whose name it is has died -/
  deceased : Bool
  /-- an inheritance or other legal interest of relatives is tied to the name -/
  relativesInterest : Bool
  /-- rights third persons acquired by legal transactions during the person's life would be harmed -/
  harmsThirdPersons : Bool
  deriving Repr

inductive Decision where
  | establishName
  | refuse
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Čl. 50 st. 4 with st. 2 and 3 (quoted above). Conditions encoded: a deceased person with differently entered names. Allowed: the ministry
establishes one name. -/
def alsoForDeceased : Norm Request Decision :=
  { source := src "čl. 50 st. 4"
    scope := fun r => r.deceased = true
    deontic := .permission fun _ c => c = .establishName }

/-- Čl. 50a st. 3 (quoted above). Conditions encoded: a deceased person with differently entered names; no legal interest of relatives, or
harm to acquired rights of third persons. Compliant: the name is not established. -/
def onlyForInterest : Norm Request Decision :=
  { source := src "čl. 50a st. 3"
    scope := fun r => r.deceased = true ∧ (r.relativesInterest = false ∨ r.harmsThirdPersons = true)
    deontic := .duty fun _ c => c ≠ .establishName }

/-- A family historian's request, with no legal interest. -/
def historian : Request := { deceased := true, relativesInterest := false, harmsThirdPersons := false }

/-- An heir's request. -/
def heir : Request := { historian with relativesInterest := true }

/-- Taken alone, the two provisions do point apart. -/
theorem collide : Collide alsoForDeceased onlyForInterest historian :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    .establishName, rfl, fun h => h rfl⟩

/-- The heir's request is only under čl. 50 st. 4: čl. 50a st. 3 does not forbid it. -/
theorem more_specific : MoreSpecific onlyForInterest alsoForDeceased :=
  ⟨fun _ h => h.1, heir, rfl, fun h => h.2.elim (fun e => Bool.noConfusion e) (fun e => Bool.noConfusion e)⟩

/-- *Lex specialis* within the act: the conditions of čl. 50a st. 3 govern. -/
theorem settled : Settled onlyForInterest alsoForDeceased :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict alsoForDeceased onlyForInterest :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

end BihLaw.Findings.Bih1738
