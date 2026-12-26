import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2079: amount of the development fee for town building land in Županija Posavska: set by a separate act (Zakon o prostornom uređenju i građenju Županije Posavske čl. 62 st. 2) vs set in the ruling on the urban planning consent (FBiH Zakon o građevinskom zemljištu čl. 62 st. 3, 72 st. 1)

Formalized in MH-1494, one of five cantons with the same pattern (BIH-2079, 2080, 2082, 2083, 2084).

Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24):
* čl. 62 st. 2: 'Iznos naknade troškova uređenja građevinskog zemljišta za svaki pojedinačan slučaj utvrđuje se posebnim upravnim aktom koji donosi nadležna gradska/općinska služba, na temelju tarife iz odluke gradskog/općinskog vijeća o građevinskom zemljištu bazirane na Zakonu o građevinskom zemljištu.'
* čl. 127 st. 7: 'U postupku izdavanja odobrenja za građenje, nadležna gradska/općinska služba kao prethodno pitanje rješava naknadu za uređenje građevinskog zemljišta … Odmah po prijemu kompletnog zahtjeva, služba je dužna da utvrdi iznose spomenutih naknada i da izda rješenje investitoru u roku od 10 dana'.
* čl. 64 st. 2, 71 st. 1: the consent (urbanistička suglasnost) is issued where no implementing plan exists; čl. 127 st. 2: the permit is issued on its conditions, so it comes first; čl. 76 st. 1 lists what the consent holds and names 'uvjete u vezi sa uređenjem građevinskog zemljišta', not the amount of the fee.

FBiH Zakon o građevinskom zemljištu (ZGZ; Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)):
* čl. 62 st. 3: '… a iznos naknade za uređenje gradskog građevinskog zemljišta utvrđuje se rješenjem o urbanističkoj saglasnosti.'
* čl. 71, 72 st. 1: the fee 'plaćaju investitori građevine koja se gradi na tom zemljištu, prema jedinici površine objekta za čiju izgradnju se
  izdaje urbanistička saglasnost' and 'utvrđuje se rješenjem o urbanističkoj saglasnosti'.
* čl. 72 st. 2: whoever is allotted undeveloped land and develops it himself 'nije dužan da plati naknadu za uređenje zemljišta' (exception).
* čl. 91 st. 1: land allotted under čl. 90 'bit će oslobođena … obaveze plaćanja naknade ukoliko je podnosilac zahtjeva platio takvu naknadu prije
  otkazivanja' of the right of use (exception; added in the cross-check, MH-1829).

**Conduct**: in which act the municipal service fixes the amount for one investor. The canton has the amount set after the complete application for the permit has come in; the consent is by then issued.

**Reading** (`Reading`). 'Utvrđuje se' + the act is read as naming the act that fixes the amount and against which the investor's remedies run
(`.fixes`): one amount for one case, fixed once, and 'posebnim' says that this act is not the consent. If each rule only wanted the figure to be
found somewhere in its act (`.mentions`), an amount written in both would meet both (`no_collision_if_mentions`).
The federal Zakon o prostornom planiranju i korištenju zemljišta čl. 41 st. 1 tač. 9 also puts the 'iznos troškova uređenja građevinskog
zemljišta' among the contents of the consent, which supports the federal half; the theorem does not use it.

**Priority.** Two legal orders. The cantonal law refers to the building-land rules for the fee, but no clause of it gives way to them on the act that
fixes the amount, so `yields` stays empty.
-/

namespace BihLaw.Findings.Bih2079

open BihLaw

/-- One building for which an investor owes the fee for the development of the land. -/
structure Case where
  /-- 'gradsko građevinsko zemljište' (ZGZ), building land in an urban area (the canton's chapter) -/
  townLand : Bool
  /-- An urban planning consent is issued for the building: there is no detailed plan (čl. 64 st. 2, 71 st. 1). Otherwise only a location information. -/
  consentIssued : Bool
  /-- Undeveloped land was allotted and its user develops it (ZGZ čl. 72 st. 2). -/
  userDevelops : Bool
  /-- Land allotted again under ZGZ čl. 90 to an applicant who had already paid the fee (ZGZ čl. 91 st. 1). -/
  paidBefore : Bool
  deriving Repr

/-- Where the amount is fixed. -/
inductive FixedIn where
  | consent
  | separateAct
  /-- the same figure written in both -/
  | both
  deriving Repr, DecidableEq

/-- What 'utvrđuje se' + an act asks for. -/
inductive Reading where
  | fixes
  | mentions
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

def zgzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article }

/-- Čl. 62 st. 2 (quoted above). Condition encoded: building land in an urban area; 'za svaki pojedinačan slučaj' has no other. Compliant: the
amount is fixed by the separate act. -/
def separateAct (r : Reading) : Norm Case FixedIn :=
  { source := cantonSource "čl. 62 st. 2"
    scope := fun s => s.townLand = true
    deontic := .duty fun _ c => c = .separateAct ∨ (r = .mentions ∧ c = .both) }

/-- ZGZ čl. 72 st. 2 (quoted above): no fee is owed. -/
def noFee : Exception Case :=
  { source := zgzSource "čl. 72 st. 2", holds := fun s => s.userDevelops = true }

/-- ZGZ čl. 91 st. 1 (quoted above): released from the fee, paid before. -/
def alreadyPaid : Exception Case :=
  { source := zgzSource "čl. 91 st. 1", holds := fun s => s.paidBefore = true }

/-- ZGZ čl. 62 st. 3 with čl. 71 and 72 st. 1 (quoted above). Conditions encoded: town building land; a consent is issued, since without one the
rule has no ruling to stand in. Compliant: the amount is fixed by the ruling on the consent. -/
def consentRuling (r : Reading) : Norm Case FixedIn :=
  { source := zgzSource "čl. 62 st. 3"
    scope := fun s => s.townLand = true ∧ s.consentIssued = true
    exceptions := [noFee, alreadyPaid]
    deontic := .duty fun _ c => c = .consent ∨ (r = .mentions ∧ c = .both) }

/-- A house on town building land without a detailed plan; the municipality develops the land and an urban planning consent is issued. -/
def witness : Case := { townLand := true, consentIssued := true, userDevelops := false, paidBefore := false }

/-- The witness in words: an investor builds on town building land for which no detailed plan exists. The land is urban building land, so the canton
has the amount of the development fee fixed by a separate act; an urban planning consent is issued, so the federal law has it fixed by that ruling. -/
theorem conflict : GenuineConflict (separateAct .fixes) (consentRuling .fixes) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he h
    cases he with
    | head => cases h
    | tail _ he =>
      cases he with
      | head => cases h
      | tail _ he => cases he
  · rintro c ⟨h1, h2⟩
    rcases h1 with h1 | ⟨h1, _⟩
    · rcases h2 with h2 | ⟨h2, _⟩
      · rw [h1] at h2; cases h2
      · cases h2
    · cases h1

/-- Control, the reading not taken: if each rule only wants the figure in its act, writing it in both meets both. -/
theorem no_collision_if_mentions (s : Case) : ¬ Collide (separateAct .mentions) (consentRuling .mentions) s :=
  fun h => h.2.2 .both ⟨Or.inr ⟨rfl, rfl⟩, Or.inr ⟨rfl, rfl⟩⟩

/-- Control: where a detailed plan exists and only a location information is issued, nothing collides. -/
theorem no_collision_without_consent (r : Reading) (s : Case) (h : s.consentIssued = false) :
    ¬ Collide (separateAct r) (consentRuling r) s := by
  intro hc
  have hs := hc.2.1.1.2
  rw [h] at hs
  cases hs

end BihLaw.Findings.Bih2079
