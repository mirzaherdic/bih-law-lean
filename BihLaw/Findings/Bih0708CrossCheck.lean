import BihLaw.Defeasible

/-!
# BIH-0708, cross-check (MH-1115)

Second formalization, written without reading `BihLaw.Findings.Bih0708` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-zenicko-dobojski/zakon-o-visokom-obrazovanju/` (12/22 with the amendments up to 19/26 applied).

**State law.** čl. 49: "U oblasti akreditacije, Agencija je nadležna za: … - imenovanje komisije stručnjaka, na osnovu
prijedloga nadležnih obrazovnih vlasti u pogledu izbora stručnjaka s utvrđene liste stručnjaka;". "Stručnjaci" are the
experts "za ocjenjivanje i reviziju kvaliteta i davanje preporuka o akreditaciji visokoškolskih ustanova, odnosno
njihovih studijskih programa" (first indent). The authorities propose, the Agency appoints. čl. 63 st. 1 binds the
cantonal laws.

**Cantonal law.** čl. 32 st. 3: "Stručnjake za ocjenu i reviziju kvaliteta određene visokoškolske ustanove, odnosno
studijskog programa imenuje ministarstvo sa liste eksperata koju vodi Agencija." The assessment is the one on which
accreditation rests (st. 1: "na osnovu vanjske revizije i ocjene kvaliteta").

**The collision.** The accreditation of an institution in the canton: the experts who assess it are appointed by the
Agency under the one law and by the Ministry under the other.

**Readings.**

* The conduct is which bodies appoint the experts for one accreditation. Both may act in it, so that the clash is not
  built into the type: the state article makes the appointment the Agency's competence, hence nobody else's; a
  ministry's part is the proposal. The cantonal article makes the Ministry appoint.
* The experts of čl. 32 st. 3 and the "komisija stručnjaka" are the same people: the same task, taken from the same list
  of the Agency. The cantonal law knows no other appointment and no proposal to the Agency.
* A proposal the Agency then acts on is not "imenuje": the canton's word is the one the state law uses for the Agency.

**Priority.** Two legal orders and no clause giving way in either article.

**Added after the comparison.** The framework law's own exclusion of theological institutions (čl. 65 st. 1: "Odredbe
ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije."), which the first module has and the
blind version of this one had missed. The witness is not theological; nothing else changed.
-/

namespace BihLaw.Findings.Bih0708CrossCheck

open BihLaw

/-- An assessment of quality for which experts are to be appointed. -/
structure Assessment where
  /-- the institution is in the canton (čl. 1 of the cantonal law) -/
  inCanton : Bool
  /-- a theological faculty, college or academy (čl. 154 of the cantonal, čl. 65 of the state law) -/
  theological : Bool
  /-- an institution or one of its study programmes is being assessed for accreditation -/
  forAccreditation : Bool
  deriving Repr, DecidableEq

/-- Who appoints the experts, and who proposed them. -/
structure Appointment where
  agencyAppoints : Bool
  ministryAppoints : Bool
  ministryProposes : Bool
  /-- the experts are on the Agency's list -/
  fromList : Bool
  deriving Repr, DecidableEq

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article }

/-- čl. 49, fourth indent: the Agency, and no other body, appoints the experts from the list, on the proposal of the
education authorities. Condition: "u oblasti akreditacije", an institution or a programme. Exception: čl. 65
st. 1, theological institutions. -/
def stateAgency : Norm Assessment Appointment :=
  { source := stateSrc "čl. 49",
    scope := fun s => s.forAccreditation = true,
    exceptions := [{ source := stateSrc "čl. 65 st. 1", holds := fun s => s.theological = true }],
    deontic := .duty fun _ c => c.agencyAppoints = true ∧ c.ministryAppoints = false ∧ c.ministryProposes = true ∧
      c.fromList = true }

/-- čl. 32 st. 3: the Ministry appoints them from the Agency's list. Conditions: an institution of the canton or its
programme, assessed for accreditation (st. 1). Exception: čl. 154 st. 1, theological institutions. -/
def cantonMinistry : Norm Assessment Appointment :=
  { source := cantonSrc "čl. 32 st. 3",
    scope := fun s => s.inCanton = true ∧ s.forAccreditation = true,
    exceptions := [{ source := cantonSrc "čl. 154 st. 1", holds := fun s => s.theological = true }],
    deontic := .duty fun _ c => c.ministryAppoints = true ∧ c.fromList = true }

/-- A university in Zenica asks for accreditation. -/
def witness : Assessment :=
  { inCanton := true, theological := false, forAccreditation := true }

/-- In `witness` the Ministry must appoint the experts under the cantonal law and must not under the state law. -/
theorem conflict : GenuineConflict stateAgency cantonMinistry := by
  refine ⟨witness, ⟨⟨rfl, by
      intro e he
      cases List.mem_singleton.1 he
      exact fun h => by cases h⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    cases List.mem_singleton.1 he
    exact fun h => by cases h
  · intro c h
    have h1 : c.ministryAppoints = false := h.1.2.1
    have h2 : c.ministryAppoints = true := h.2.1
    rw [h1] at h2
    cases h2

end BihLaw.Findings.Bih0708CrossCheck
