import BihLaw.Findings.Bih2405

/-!
# BIH-2406: fine collected at once, on the spot and whole (state Zakon o fitofarmaceutskim sredstvima čl. 61) vs eight days to pay half of it or to ask for a court decision (state Zakon o prekršajima čl. 30 st. 2, čl. 32 st. 2)

Formalized in MH-1812 on the situation type, the two rules of the misdemeanour law and the general theorems of `BihLaw.Findings.Bih2405`, where those rules
are quoted.

Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine, Službeni glasnik BiH 49/04 (published 2. 11. 2004, in force on the eighth day, čl. 67):
* čl. 61 st. 1: 'Mandatnom kaznom od 3.000 KM, koja se naplaćuje odmah na licu mjesta, kažnjava se za prekršaj pravna osoba: a) ako daje u promet FFS
  koja nisu razvrstana, pakovana i označena u skladu s propisima, …'
* čl. 61 st. 2: 'Novčanom kaznom od 2.000 KM, koja se naplaćuje odmah na licu mjesta, kažnjava se za prekršaj iz prethodnog stava pojedinac, koji učini
  radnju u vezi sa samostalnim obavljanjem djelatnosti.'
* čl. 54 st. 1: agricultural, phytosanitary and sanitary inspectors supervise the law. An inspector is an 'ovlašteni organ' of the ZP (čl. 3 st. 1).

**Does the wording set a procedure? Read here: yes.** The law itself grades it: 'naplaćuje se odmah na licu mjesta' in čl. 61 st. 1 and 2, 'naplaćuje na
licu mjesta' without 'odmah' for the responsible person (st. 3), and only 'kaznit će se na licu mjesta' for individuals (čl. 63). St. 3 and čl. 63 are left
out: a fine laid down on the spot by an order can still be paid later. On the reading that the words only name the kind of fine nothing collides
(`Bih2405.no_conflict_if_kind_only`, which holds for any norm of this shape).

**Priority**: as in BIH-2405. This law (49/04) is narrower and earlier than the ZP (41/07; čl. 30 st. 2 from 81/15).
-/

namespace BihLaw.Findings.Bih2406

open BihLaw BihLaw.Findings.Bih2405

def plantProtectionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 49/04", article := "čl. 61 st. 1, 2" }

/-- Čl. 61 st. 1 and 2, in KM. The other classes have no fine that is collected 'odmah'. -/
def plantProtectionFine : Offender → Option Nat
  | .legal => some 3000
  | .trader => some 2000
  | .responsible => none
  | .natural => none

/-- Čl. 61 st. 1 and 2 (quoted above). Conditions: an offence of st. 1; a legal person, or an individual acting in connection with an independent business;
the fixed fine of that class. -/
def plantProtection : Norm Case Payment :=
  onSpotFine plantProtectionSource 20041110 .plantProtection61 plantProtectionFine

/-- A sole trader who sells products without the prescribed labels (čl. 61 st. 1 tač. a). -/
def witness : Case :=
  { offender := .trader, provision := .plantProtection61, kind := .fixed, fine := 2000, minor := false, resident := true }

theorem plantProtection_applies : plantProtection.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- The witness in words: an inspector finds a sole trader living in BiH selling plant protection products without the prescribed labels. The fine is fixed, 2.000
KM, and this law has it collected at once. The ZP lets the trader pay 1.000 KM within eight days and be free of the rest. -/
theorem conflict : GenuineConflict plantProtection halfPrice :=
  genuine_of_earlier_special (s := witness)
    ⟨plantProtection_applies, ⟨fun h => FineKind.noConfusion h, by simp [halfPrice, minorException, nonResidentException, witness]⟩,
      ⟨0, 1000, false⟩, ⟨rfl, rfl⟩, by decide⟩
    rfl rfl (by decide) (by decide) (by decide) (narrower _ _ .plantProtection61 (by decide) _ _ fun _ => Iff.rfl)

/-- The trader may instead ask for a court decision, which voids the fine. This does not rest on 81/15. -/
theorem conflict_court : GenuineConflict plantProtection courtDecision :=
  genuine_of_earlier_special (s := witness)
    ⟨plantProtection_applies, ⟨fun h => FineKind.noConfusion h, by simp [courtDecision, minorException, witness]⟩,
      ⟨0, 0, true⟩, ⟨rfl, rfl, rfl⟩, by decide⟩
    rfl rfl (by decide) (by decide) (by decide) (narrower _ _ .plantProtection61 (by decide) _ _ fun _ => Iff.rfl)

end BihLaw.Findings.Bih2406
