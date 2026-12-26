import BihLaw.Findings.Bih2396

/-!
# BIH-2397: fine for the responsible person of a legal person up to 40.000 KM (state Zakon o zaštiti zdravlja bilja čl. 84 st. 2) vs at most 20.000 KM (state Zakon o prekršajima čl. 19 st. 3)

Formalized in MH-1810. The situation type, the limits of čl. 19 of the state Zakon o prekršajima ("ZP"; Službeni glasnik BiH 41/07, 18/12, 36/14,
81/15, 65/20, quoted there), the decision that they reach the power to fine under an older law, with its grounds, and the control for the other
reading (`no_conflict_if_legislator_only`) are in `BihLaw.Findings.Bih2396`.

**The plant health law**: Zakon o zaštiti zdravlja bilja, Službeni glasnik BiH 23/03 (published 7. 8. 2003, in force on the eighth day, čl. 94),
never amended. Čl. 84 st. 2: 'Odgovornom licu pravnog lica izriče se novčana kazna od 1.500 KM do 40.000 KM za prekršaj iz stava 1.' Čl. 84 st. 4
leaves the procedure to the bodies of the entities and the District; ZP čl. 1 covers them.

**Priority.** One legal order, one rank, no clause on either side; the plant health law is narrower and earlier, the ZP general and later: unsettled.
-/

namespace BihLaw.Findings.Bih2397

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih2396

def plantHealthSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti zdravlja bilja",
    gazette := "Službeni glasnik BiH 23/03", article := "čl. 84 st. 2" }

/-- Čl. 84 st. 2 (quoted above). Conditions: the responsible person of a legal person, an offence of st. 1. -/
def cl84 : Norm Case Fine :=
  fineRange plantHealthSource 20030815 (fun o => o = .responsible) .plantHealth84 1500 40000

/-- The responsible person of a legal person that committed an offence of čl. 84 st. 1. -/
def witness : Case := { offender := .responsible, provision := .plantHealth84, taxOrCustoms := false }

theorem collide_at_witness : Collide cl84 ceiling witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨fun h => Provision.noConfusion h, by simp [ceiling, traderException, taxException, witness]⟩,
    km 30000, by decide, by decide⟩

theorem narrower : MoreSpecific cl84 ceiling :=
  ⟨fun _ h he => Provision.noConfusion (h.2.symm.trans he),
    { witness with provision := .otherLaw }, fun h => Provision.noConfusion h, fun h => Provision.noConfusion h.2⟩

/-- The witness in words: the director of a firm that imports a consignment of plants outside the designated points of entry (čl. 84 st. 1 tač. i)
is fined 30.000 KM. Čl. 84 st. 2 allows that amount (1.500 to 40.000 KM); under ZP čl. 19 st. 3 the fine of a responsible person laid down by a
law is at most 20.000 KM. -/
theorem conflict : GenuineConflict cl84 ceiling :=
  genuine_of_earlier_special collide_at_witness rfl rfl (by decide) (by decide) (by decide) narrower

end BihLaw.Findings.Bih2397
