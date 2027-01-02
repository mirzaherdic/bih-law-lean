import BihLaw.Findings.Bih4047

/-!
# BIH-4048: a patient's health data asked for by the chamber, Županija Posavska

* Cantonal Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26) čl. 72a (inserted by 1/13) st. 1: 'Zdravstveni djelatnici dužni su čuvati kao
  profesionalnu tajnu sve što znaju o zdravstvenom stanju pacijenta.' St. 4: 'Iznimno od odredbe stavka 3. ovoga članka, osobe iz st. 1. i 2. ovoga članka obvezne su podatke
  o zdravstvenome stanju pacijenta priopćiti na zahtjev mjerodavnoga ministarstva zdravstva, drugih tijela državne uprave sukladno posebnim propisima, mjerodavne komore ili u
  kaznenom odnosno parničnom postupku, kada su pozvani u svojstvu svjedoka, sukladno propisima o kaznenom odnosno parničnom postupku.'
* FBiH Zakon o evidencijama u oblasti zdravstva (37/12) čl. 63 st. 5, quoted in `BihLaw/Findings/Bih4047.lean`.

The pair, its readings and its priority data are those of BIH-4047. Two differences in the text, neither of which changes the result:

* St. 3, from which st. 4 makes its exception, is here the paragraph that calls a breach of secrecy a serious breach of duty. Whatever the exception lifts, st. 4 says who 'obvezne su'
  to hand the data over.
* This law calls the chambers 'strukovna udruženja' (čl. 117) with the status of a legal person (čl. 118) and has them issue and take away the permits for independent work 'po službenoj
  dužnosti' (čl. 119 item 7). That speaks both ways on whether a chamber is a 'drugi organ' (`no_collision_if_chamber_is_body`).
-/

namespace BihLaw.Findings.Bih4048

open BihLaw
open BihLaw.Findings.Bih4047 (Request Act disclosureWith secrecy secrecyWith secrecy_applies chamberAsBody federalTwin witness)

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article := article }

/-- Čl. 72a st. 4 (quoted above). Conditions encoded: work in the canton and a requester of the list; 'sukladno posebnim propisima' belongs to the other administrative bodies. -/
def disclosure : Norm Request Act := disclosureWith (cantonal "čl. 72a st. 4") fun _ => True

/-- Witness: that of BIH-4047, a nurse whom the competent chamber asks for a patient's data, here in Orašje; the law names a chamber of health technicians (čl. 117). -/
theorem conflict : GenuineConflict disclosure secrecy :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr (Or.inl ⟨rfl, trivial⟩))⟩, secrecy_applies,
    fun _ ⟨h, h'⟩ => Act.noConfusion (h.symm.trans h')⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if 'sukladno posebnim propisima' covered the chamber too, its request without a special rule would collide with nothing. -/
theorem no_collision_if_special_rule_for_all (s : Request) (hc : s.requester = .competentChamber) (hr : s.specialRule = false) (hw : s.summonedAsWitness = false) :
    ¬ Collide (disclosureWith (cantonal "čl. 72a st. 4") fun s => s.specialRule = true) secrecy s :=
  Bih4047.no_collision_if_special_rule_for_all _ s hc hr hw

/-- Control: if the chamber is a 'drugi organ' of 40/10 čl. 35 st. 1, a request by it collides with nothing. -/
theorem no_collision_if_chamber_is_body (s : Request) (hc : s.requester = .competentChamber) : ¬ Collide disclosure (secrecyWith [chamberAsBody]) s :=
  Bih4047.no_collision_if_chamber_is_body _ s hc

/-- Control: if FBiH 46/10 čl. 138 st. 5 stands beside the records law (BIH-4171), nothing collides. -/
theorem no_collision_if_federal_twin_stands (s : Request) : ¬ Collide disclosure (secrecyWith [federalTwin]) s :=
  Bih4047.no_collision_if_federal_twin_stands _ s

end BihLaw.Findings.Bih4048
