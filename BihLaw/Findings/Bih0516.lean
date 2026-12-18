import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0516: a decision under čl. 29 of the 30/09 law "izdato … prije stupanja na snagu ovog zakona", where "ovaj zakon" is that law

Brčko distrikt BiH, Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko
distrikta BiH 21/24, official consolidated text; 4/26 applied in `corpus/`), čl. 161 st. 3: "Rješenje iz člana 29
Zakona o visokom obrazovanju („Službeni glasnik Brčko distrikta BiH“, broj 30/09) izdato visokoškolskim ustanovama
prije stupanja na snagu ovog zakona predstavlja licencu visokoškolske ustanove." 29/18 čl. 19 replaced čl. 161 whole
("Član 161 mijenja se i glasi:"; the Assembly's print, adopted 4 July 2018, Broj: 01-02-416/18), its st. 3 then
ending "… predstavlja licencu i prvu akreditaciju visokoškolske ustanove"; 16/20 deleted "i prvu akreditaciju".

**The reading.** Inside the act, "ovaj zakon" is the Zakon o visokom obrazovanju u Brčko distriktu Bosne i
Hercegovine; čl. 161 st. 4 names it with its first gazette ("Zakona o visokom obrazovanju u Brčko distriktu Bosne i
Hercegovine („Službeni glasnik Brčko distrikta BiH“, broj 30/09)"), and čl. 164 states its entry into force: "Zakon o
visokom obrazovanju u Brčko distriktu Bosne i Hercegovine stupio je na snagu 24. oktobra 2009. godine, a njegove
izmjene i dopune 17. jula 2018. godine, …". A decision "iz člana 29" of the 30/09 law is one issued on that article
(čl. 29 st. 3: "Na osnovu pozitivne ocjene komisije iz stava 1 ovog člana, Odjeljenje donosi rješenje o ispunjavanju
uslova …"), which could be issued only once the law was in force, from 24 October 2009. The participle "izdato"
joins the two conditions: the decision is under čl. 29 of the 30/09 law **and** was issued before "ovaj zakon"
entered into force. Read so (`Reading.act`, the reading of BIH-0409), no decision meets both (`defect`). Read with
"ovaj zakon" as 29/18 (`Reading.amendingLaw`, in force 17 July 2018 by čl. 164), the rule has cases
(`amendingLaw_live`). The finding rests on the first reading and says so.
-/

namespace BihLaw.Findings.Bih0516

open BihLaw
open BihLaw.Findings.Bih0409 (Reading)

/-- The 30/09 law in force on 24 October 2009 (čl. 164). -/
def inForce30 : Date := ⟨2009, 10, 24⟩

/-- 29/18 in force on 17 July 2018 (čl. 164). -/
def inForce29 : Date := ⟨2018, 7, 17⟩

/-- The entry into force "ovog zakona" names, on each reading. -/
def start : Reading → Date
  | .act => inForce30
  | .amendingLaw => inForce29

/-- A decision issued to a higher-education institution. A decision on čl. 29 of the 30/09 law is issued on a day
that law is in force (`basis`): an article that is not yet in force is no basis for a decision. -/
structure Situation where
  /-- the decision is one "iz člana 29 Zakona o visokom obrazovanju (… 30/09)" -/
  underCl29of30 : Bool
  /-- it was issued to a higher-education institution ("izdato visokoškolskim ustanovama") -/
  toInstitution : Bool
  /-- the day it was issued -/
  issued : Date
  basis : underCl29of30 = true → inForce30 ≤ issued

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26",
    article }

/-- čl. 161 st. 3 (quoted above).

Conditions encoded, all three joined: the decision is one under čl. 29 of the 30/09 law, it was issued to a
higher-education institution, and it was issued before the entry into force "ovog zakona". No exception is written
elsewhere. Conduct: whether the decision is treated as the institution's licence ("predstavlja licencu"). -/
def licenceAt (r : Reading) : Norm Situation Bool :=
  { source := src "čl. 161 st. 3",
    enacted := 20091024,
    scope := fun s => s.underCl29of30 = true ∧ s.toInstitution = true ∧ s.issued < start r,
    deontic := .duty fun _ licence => licence = true }

/-- The rule on the reading the finding rests on. -/
def licence : Norm Situation Bool := licenceAt .act

/-- No decision is both one under čl. 29 of the 30/09 law (so issued from 24 October 2009) and issued before
24 October 2009. -/
theorem defect : DeadRule licence := by
  intro s ⟨h1, _, h3⟩
  have h := s.basis h1
  rw [Date.le_def] at h
  rw [Date.lt_def] at h3
  simp only [start] at h3
  omega

/-- Control: read with "ovaj zakon" as 29/18, the rule has cases: a decision under čl. 29 issued to an institution on
1 March 2012. -/
theorem amendingLaw_live : ¬ DeadRule (licenceAt .amendingLaw) :=
  not_deadRule_of_scope (s := ⟨true, true, ⟨2012, 3, 1⟩, fun _ => by decide +kernel⟩) ⟨rfl, rfl, by decide +kernel⟩

end BihLaw.Findings.Bih0516
