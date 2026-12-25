import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2031 (rejected): an outgoing mayor elected to the new Assembly: in office until the new mayor is elected (Brčko Statute čl. 46 st. 1) vs no other public office for a deputy (čl. 26 st. 1)

Formalized in MH-1467.

Statut Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26):
* čl. 46 st. 1: 'Gradonačelnik obavlja svoje dužnosti za vrijeme mandata Skupštine koja ga je izabrala i ostaje na funkciji do izbora novog
  gradonačelnika.';
* čl. 59 st. 1: 'Gradonačelnik može dati ostavku …'; st. 2: 'Vlada Distrikta sa zamjenikom gradonačelnika na čelu nastavlja da obavlja svoje
  dužnosti dok se ne izabere novi gradonačelnik.';
* čl. 26 st. 1: 'Zastupnici ne mogu vršiti nikakvu drugu javnu dužnost u Distriktu …'; st. 2: persons elected deputies 'koja tim izborom krše
  pravilo' announce within eight days of the certified results their 'izbor između funkcije zastupnika i službe koja je nespojiva s funkcijom
  zastupnika', otherwise they are unfit to be a deputy.

**Why nothing collides.** Čl. 26 st. 2 is written for this very person and leaves the choice open. Whoever chooses the seat resigns as mayor, which čl. 59
st. 1 allows without a condition, and st. 2 provides for the time until the new election; čl. 46 st. 1 keeps in office a mayor who has not
resigned, it does not forbid resigning. Whoever chooses the office gives up the seat. Either way both provisions are honoured. To be mayor to
the last day and still a candidate for a second term (čl. 56 st. 1 asks for a member of the Assembly) is a wish the Statute makes hard; no provision
imposes it. This assumes the reading least favourable to the result: that the person is a deputy already before the oath of čl. 24 st. 1.
-/

namespace BihLaw.Findings.Bih2031

structure Person where
  /-- Mayor, elected by the outgoing Assembly. -/
  mayor : Bool
  /-- Elected to the new Assembly, results certified. -/
  electedDeputy : Bool
  /-- The new Assembly has elected a mayor. -/
  newMayorElected : Bool
  deriving Repr

/-- What becomes of the mayor's office. -/
inductive Office where
  | stays
  /-- 'Može dati ostavku' (čl. 59 st. 1). -/
  | resigns
  /-- Leaves the office without resigning. -/
  | abandons
  deriving Repr, DecidableEq

structure Choice where
  office : Office
  keepsSeat : Bool
  deriving Repr

def statut (article : String) : Source :=
  { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26", article := article }

/-- Čl. 46 st. 1 with čl. 59 st. 1. Conditions encoded: the mayor, no new mayor elected yet. Compliant: stays in office, unless resigning. -/
def staysInOffice : Norm Person Choice :=
  { source := statut "čl. 46 st. 1, čl. 59 st. 1"
    scope := fun p => p.mayor = true ∧ p.newMayorElected = false
    deontic := .duty fun _ c => c.office ≠ .abandons }

/-- Čl. 26 st. 1 and 2. Conditions encoded: elected deputy. Compliant: not both the seat and the mayor's office. -/
def noOtherOffice : Norm Person Choice :=
  { source := statut "čl. 26 st. 1, 2"
    scope := fun p => p.electedDeputy = true
    deontic := .duty fun p c => ¬ (p.mayor = true ∧ c.keepsSeat = true ∧ c.office = .stays) }

/-- Whichever the person chooses, the seat or the office, both provisions can be honoured. -/
theorem both_honoured (p : Person) (keep : Bool) :
    ∃ c : Choice, c.keepsSeat = keep ∧ c.office ≠ .abandons ∧ ¬ (p.mayor = true ∧ c.keepsSeat = true ∧ c.office = .stays) := by
  cases keep with
  | true => exact ⟨⟨.resigns, true⟩, rfl, by decide, fun h => Office.noConfusion h.2.2⟩
  | false => exact ⟨⟨.stays, false⟩, rfl, by decide, fun h => Bool.noConfusion h.2.1⟩

theorem not_genuine : ¬ GenuineConflict staysInOffice noOtherOffice :=
  fun ⟨p, ⟨_, _, h⟩, _⟩ =>
    let ⟨c, _, h1, h2⟩ := both_honoured p true
    h c ⟨h1, h2⟩

/-- Control: only without resignation (čl. 59 st. 1 left out) and with a duty to keep the seat, which no provision imposes, is there no way out. -/
theorem no_way_if_neither (p : Person) (hm : p.mayor = true) :
    ∀ c : Choice, ¬ (c.office = .stays ∧ c.keepsSeat = true ∧ ¬ (p.mayor = true ∧ c.keepsSeat = true ∧ c.office = .stays)) :=
  fun _ ⟨h1, h2, h3⟩ => h3 ⟨hm, h2, h1⟩

end BihLaw.Findings.Bih2031
