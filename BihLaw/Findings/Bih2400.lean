import BihLaw.Findings.Bih2396

/-!
# BIH-2400: fine for a concessionaire from 300 and 400 KM (state Zakon o koncesijama čl. 33 st. 3 and 4) vs not less than 500 KM for a legal person (state Zakon o prekršajima čl. 19 st. 2)

Formalized in MH-1810. The situation type, the limits of čl. 19 of the state Zakon o prekršajima ("ZP"; Službeni glasnik BiH 41/07, 18/12, 36/14,
81/15, 65/20, quoted there), the decision that they reach the power to fine under an older law, with its grounds, and the control for the other
reading (`no_conflict_if_legislator_only`) are in `BihLaw.Findings.Bih2396`.

**The concessions law**: Zakon o koncesijama Bosne i Hercegovine, Službeni glasnik BiH 32/02, 56/04 (32/02 published 7. 11. 2002, in force on the
eighth day, čl. 36; 56/04 changed čl. 31 only).
* čl. 33 st. 3: 'Novčanom kaznom u iznosu od 300 KM do 3.000 KM kaznit će se koncesionar po čijem naređenju, zahtjevu ili uputstvu su izvršene
  radnje iz stava 2.' St. 4: 'Novčanom kaznom u iznosu od 400 KM do 4.000 KM kaznit će se koncesionar, koji: a) prekrši neku odredbu ovog zakona, …'
  St. 6 calls the acts of st. 1 to 4 'prekršaj'.
* čl. 1 st. 2 and čl. 2: concessions are granted to 'domaćim i stranim pravnim licima'; čl. 3: the concessionaire is a 'poslovni subjekt osnovan u
  skladu sa zakonima Bosne i Hercegovine u vlasništvu domaćeg i/ili stranog pravnog lica'; čl. 28 (added in the cross-check, MH-2199):
  'Koncesionar je pravno lice osnovano u skladu sa zakonima Bosne i Hercegovine'.

Modelling choice. The two norms take every concessionaire, whatever its class; the witness is one that is a legal person, as čl. 1 st. 2 and čl. 2
suppose. So the proof does not need every 'poslovni subjekt' to be a legal person.

**Dates.** The 500 KM of ZP čl. 19 st. 2 are from 36/14 (in force 20. 5. 2014); under 41/07 the least fine of a legal person was 200 KM and nothing
collided. The concessions law is earlier than both.

**Priority.** One legal order, one rank, no clause on either side; the concessions law is narrower and earlier, the ZP general and later: unsettled.
-/

namespace BihLaw.Findings.Bih2400

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih2396

def concessionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o koncesijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 32/02, 56/04", article := article }

/-- Čl. 33 st. 3 (quoted above). Condition: a concessionaire on whose order, request or instruction the acts of st. 2 were done (only a
concessionaire can commit it, so the provision carries that condition). -/
def cl33_3 : Norm Case Fine :=
  fineRange (concessionSource "čl. 33 st. 3") 20021115 (fun _ => True) .concession33_3 300 3000

/-- Čl. 33 st. 4 (quoted above). Condition: a concessionaire that did one of its acts (as for st. 3). -/
def cl33_4 : Norm Case Fine :=
  fineRange (concessionSource "čl. 33 st. 4") 20021115 (fun _ => True) .concession33_4 400 4000

/-- A concessionaire, a legal person, that committed an offence of the provision `p`. -/
def concessionaire (p : Provision) : Case := { offender := .legal, provision := p, taxOrCustoms := false }

/-- The witness in words: a concessionaire that is a legal person breaks a provision of the concessions law (čl. 33 st. 4 tač. a) and is fined
400 KM. Čl. 33 st. 4 allows it; under ZP čl. 19 st. 2 a legal person's fine is at least 500 KM. -/
theorem conflict : GenuineConflict cl33_4 floor :=
  genuine_of_earlier_special (c := concessionaire .concession33_4)
    ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, km 400, by decide, by decide⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun _ _ => trivial, concessionaire .otherLaw, trivial, fun h => Provision.noConfusion h.2⟩

/-- The same for čl. 33 st. 3, with a fine of 300 KM. -/
theorem conflict_order : GenuineConflict cl33_3 floor :=
  genuine_of_earlier_special (c := concessionaire .concession33_3)
    ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, km 300, by decide, by decide⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun _ _ => trivial, concessionaire .otherLaw, trivial, fun h => Provision.noConfusion h.2⟩

end BihLaw.Findings.Bih2400
