import BihLaw.Defeasible

/-!
# BIH-2149 (rejected): the certificate of no convictions of a school guard in Unsko-sanski kanton (Zakon o srednjem obrazovanju čl. 188 st. 7 tač. a) does not collide with FBiH Zakon o krivičnom postupku čl. 227 st. 4

Formalized in MH-1591. Cantonal act: Zakon o srednjem obrazovanju (Službeni glasnik Unsko-sanskog kantona 29/25). Federal act: Zakon o krivičnom postupku
Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20), an unofficial consolidation in `corpus/`.

* Čl. 188 st. 7: 'Svaki zaštitar angažovan u školskom okruženju mora imati: a) uvjerenje o nekažnjavanju, …'
* Čl. 188 st. 9: 'Kantonalna uprava za inspekcijske poslove vrši redovan nadzor nad primjenom mjera zaštite u školama.'
* ZKP čl. 227 st. 4: 'Niko nema pravo tražiti od građana da podnose dokaze o svojoj osuđivanosti, odnosno neosuđivanosti.'
* ZKP čl. 227 st. 3: 'Građanima se, na njihov zahtjev, mogu davati podaci o njihovoj osuđivanosti ili neosuđivanosti ako su im ti podaci potrebni
  radi ostvarivanja njihovih prava.'

**Whom 'Niko nema pravo tražiti od građana' binds.** Decided once for BIH-2149 to 2152: everybody, public bodies and private persons alike, also
outside criminal proceedings. The word is 'niko'. St. 1 and 2 deal with courts and state bodies and st. 3 with citizens who need the data for their
rights, so the article governs the use of the record outside the proceedings, and st. 5 makes it a special rule also against the law on access to
information. The narrow reading, a rule only for those who act in criminal proceedings (ZKP čl. 1), is **not** taken. What is forbidden is to *demand* that a citizen *submit* the proof ('tražiti … da podnose dokaze'). Asking for
no conviction as a condition is not touched, nor is a citizen who obtains the certificate (st. 3) and hands it in unasked.

**Why nothing collides here.** Čl. 188 st. 7 orders the guard to *have* the certificate. Unlike the provisions of BIH-2150, 2151 and 2152 it names nobody to
whom the guard submits it and gives nobody a right to demand it; st. 9 speaks of supervision in general. A guard can obtain the certificate under ZKP
čl. 227 st. 3 and show it unasked, and then both provisions are honoured (`compatible`, `not_genuine`). A school, agency or inspector that demands it from
the guard breaches the ZKP, but the cantonal law does not order that. If čl. 188 is read as also entitling them to demand it, the pair is the same as in
BIH-2150 (`conflict_if_demand_allowed`).
-/

namespace BihLaw.Findings.Bih2149

/-- A guard, a citizen. -/
structure Guard where
  /-- engaged in the surroundings of a school -/
  inSchool : Bool
  deriving Repr

structure Conduct where
  /-- the guard has the certificate -/
  hasCertificate : Bool
  /-- somebody demands that the guard submit it -/
  demanded : Bool
  deriving Repr

def zsoSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article := "čl. 188 st. 7 tač. a" }

def zkpSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article := "čl. 227 st. 4" }

/-- Čl. 188 st. 7 tač. a (quoted above). Condition: a guard engaged in the surroundings of a school. Compliant: the guard has the certificate. -/
def mustHave : Norm Guard Conduct :=
  { source := zsoSource
    scope := fun s => s.inSchool = true
    deontic := .duty fun _ c => c.hasCertificate = true }

/-- ZKP čl. 227 st. 4 (quoted above), binding everybody. Condition: a citizen, as the guard here is. Compliant: nobody demands the proof. -/
def noDemand : Norm Guard Conduct :=
  { source := zkpSource
    scope := fun _ => True
    deontic := .duty fun _ c => c.demanded = false }

/-- One conduct honours both: the guard has the certificate and nobody demanded it. -/
theorem compatible (s : Guard) : ¬ Collide mustHave noDemand s :=
  fun ⟨_, _, h⟩ => h { hasCertificate := true, demanded := false } ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict mustHave noDemand :=
  fun ⟨s, h, _⟩ => compatible s h

/-- Čl. 188 st. 7 on the reading **not** taken: it also entitles the school, the agency or the inspection to demand the certificate from the guard. -/
def mayDemand : Norm Guard Conduct :=
  { mustHave with deontic := .permission fun _ c => c.demanded = true }

theorem conflict_if_demand_allowed : GenuineConflict mayDemand noDemand :=
  ⟨{ inSchool := true },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      { hasCertificate := false, demanded := true }, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2149
