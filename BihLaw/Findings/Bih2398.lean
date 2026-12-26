import BihLaw.Findings.Bih2396

/-!
# BIH-2398: fine for an individual carrying on an independent business up to 50.000 KM (state Zakon o fitofarmaceutskim sredstvima čl. 60 st. 2) vs at most 20.000 KM (state Zakon o prekršajima čl. 19 st. 5)

Formalized in MH-1810. The situation type, the limits of čl. 19 of the state Zakon o prekršajima ("ZP"; Službeni glasnik BiH 41/07, 18/12, 36/14,
81/15, 65/20, quoted there), the decision that they reach the power to fine under an older law, with its grounds, and the control for the other
reading (`no_conflict_if_legislator_only`) are in `BihLaw.Findings.Bih2396`.

**The law on plant protection products**: Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine, Službeni glasnik BiH 49/04 (published
2. 11. 2004, in force on the eighth day, čl. 67), never amended. Čl. 60 st. 2: 'Novčanom kaznom od 250 KM do 50.000 KM kaznit će se za prekršaj
pojedinac, ako izvrši radnju iz prethodnog stava u vezi sa samostalnim obavljanjem djelatnosti.'

Modelling choice. 'pojedinac … u vezi sa samostalnim obavljanjem djelatnosti' and 'pojedinac obavljajući samostalnu poslovnu djelatnost' (ZP čl. 19
st. 5) are read as the same person: the title of čl. 60 calls him 'samostalni poduzetnik pojedinac'. If čl. 60 st. 2 also reached acts only
connected with the business, outside ZP čl. 19 st. 5, its scope would not be the narrower one and the later ZP would prevail
(`settled_if_wider`).

**Priority.** One legal order, one rank, no clause on either side; the law on plant protection products is narrower and earlier, the ZP general and
later: unsettled.
-/

namespace BihLaw.Findings.Bih2398

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih2396

def plantProtectionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 49/04", article := "čl. 60 st. 2" }

/-- Čl. 60 st. 2 (quoted above). Conditions: an individual, acting in their independent business; an act of st. 1. -/
def cl60 : Norm Case Fine :=
  fineRange plantProtectionSource 20041110 (fun o => o = .trader) .plantProtection60 250 50000

/-- A sole trader that committed an act of čl. 60 st. 1. -/
def witness : Case := { offender := .trader, provision := .plantProtection60, taxOrCustoms := false }

theorem collide_at_witness : Collide cl60 traderCeiling witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨rfl, fun h => Provision.noConfusion h⟩, by simp [traderCeiling, taxException, witness]⟩,
    km 30000, by decide, by decide⟩

theorem narrower : MoreSpecific cl60 traderCeiling :=
  ⟨fun _ h => ⟨h.1, fun he => Provision.noConfusion (h.2.symm.trans he)⟩,
    { witness with provision := .otherLaw }, ⟨rfl, fun h => Provision.noConfusion h⟩, fun h => Provision.noConfusion h.2⟩

/-- The witness in words: a sole trader puts an unregistered plant protection product on the market (čl. 60 st. 1 tač. a) and is fined 30.000 KM.
Čl. 60 st. 2 allows that amount (250 to 50.000 KM); under ZP čl. 19 st. 5 the fine laid down by a law for an individual carrying on an independent
business is at most 20.000 KM. -/
theorem conflict : GenuineConflict cl60 traderCeiling :=
  genuine_of_earlier_special collide_at_witness rfl rfl (by decide) (by decide) (by decide) narrower

/-- Čl. 60 st. 2 if it also reached individuals outside the business of ZP čl. 19 st. 5. -/
def cl60Wider : Norm Case Fine :=
  fineRange plantProtectionSource 20041110 (fun o => o = .trader ∨ o = .natural) .plantProtection60 250 50000

/-- On that reading the conditions cross and the later ZP prevails. -/
theorem settled_if_wider : Settled traderCeiling cl60Wider :=
  settled_if_not_narrower rfl rfl (by decide) (by decide) (by decide)
    (fun h => Offender.noConfusion (h.1 { witness with offender := .natural } ⟨Or.inr rfl, rfl⟩).1) id id id rfl

end BihLaw.Findings.Bih2398
