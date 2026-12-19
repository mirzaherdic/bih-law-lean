import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0547: the location information for a municipality's part of cantonal infrastructure: the Ministry (čl. 64 st. 3 tač. a) and the municipal authority (čl. 64 st. 4)

Unsko-sanski kanton, Zakon o prostornom uređenju i građenju (Službeni glasnik Unsko-sanskog kantona 8/25 –
prečišćeni tekst, 8/26; the official consolidated text 8/25 with the amending law 8/26 applied by hand in
`corpus/`; 8/26 did not change čl. 64), čl. 64 (Izdavanje lokacijske informacije):

* st. 3: "Zahtjev za izdavanje lokacijske informacije podnosi se Ministarstvu za: a) izgradnju građevina i vršenje
  drugih zahvata od značaja za Kanton, b) izgradnju građevina i vršenje drugih zahvata koji će se vršiti na
  područjima dvije ili više općina, c) izgradnju građevina i vršenje drugih zahvata koji mogu u znatnoj mjeri
  uticati na okoliš Kantona, …"
* st. 4: "Iznimno, od odredbi stava (3) tačka b) ovoga člana za građevine saobraćajne, komunalne i energetske
  infrastrukture zahtjev za izdavanje lokacijske informacije se podnosi općinskom organu uprave nadležnom za
  poslove prostornog uređenja za dio infrastrukture koji se odnosi na područje te općine."
* st. 6: "Građevine i zahvate iz stava (3) tačke a) i c) ovog člana, utvrdit će Vlada Kantona posebnim propisom
  …" (the regulation is not in `corpus/`).

**The collision.** A regional water main (communal infrastructure) runs through two municipalities, and the
Government's regulation lists it among the buildings of significance for the Canton. The investor asks for the
location information for the section in one municipality. Tač. a sends the request to the Ministry; st. 4 sends
it to the municipal authority. The two fix the one body that receives and decides the one request (st. 7:
"Ministarstvo, odnosno općinski organ … dužni su zahtjev … riješiti"), so no conduct honours both.

**Exceptions.** St. 4 is written as an exception from tač. b only ("Iznimno, od odredbi stava (3) tačka b)"), so
it is an `Exception` of the tač. b norm (not modelled here) and of nothing else; tač. a names no exception. Kept
apart, the exception does not reach tač. a. The reading that would reconcile them (st. 4 confined to buildings the
Ministry would take only under tač. b) adds a condition st. 4 does not write; it is the doubt the finding carries.

**Open term.** "od značaja za Kanton" is fixed by the Government's regulation (st. 6), which is not read here. It
is an `OpenTerm` decided by that regulation. The conflict needs three determinations, each a hypothesis:
the water main is listed (the collision); some building that is not such infrastructure is listed (so tač. a is not
narrower than st. 4); and some infrastructure section over two municipalities is not listed (so st. 4 is not
narrower than tač. a). Were every such infrastructure section listed, st. 4 would be strictly narrower and
*lex specialis* would settle the pair for the municipality (`settled_if_all_listed`).
-/

namespace BihLaw.Findings.Bih0547

open BihLaw

/-- One request for a location information: the building or intervention it concerns and its features. -/
structure Request where
  /-- which building or intervention (keeps apart requests with the same features) -/
  building : String
  /-- "građevine saobraćajne, komunalne i energetske infrastrukture" -/
  infrastructure : Bool
  /-- "na područjima dvije ili više općina" -/
  severalMunicipalities : Bool
  /-- the request is for "dio infrastrukture koji se odnosi na područje te općine" -/
  partInOneMunicipality : Bool

/-- The body to which the request is submitted and which decides it. -/
inductive Body where
  | ministry
  | municipalAuthority
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- čl. 64 st. 3 tač. a "od značaja za Kanton", fixed by the Government's regulation of st. 6. -/
def cantonSignificance : OpenTerm Request :=
  { term := "od značaja za Kanton",
    source := src "čl. 64 st. 3 tač. a",
    decidedBy := "the Government of the Canton, by the special regulation of čl. 64 st. 6 (not in corpus/)",
    why := "the law leaves the list of buildings and interventions of significance for the Canton to the regulation" }

/-- čl. 64 st. 3 tač. a: "Zahtjev za izdavanje lokacijske informacije podnosi se Ministarstvu za: a) izgradnju
građevina i vršenje drugih zahvata od značaja za Kanton".

Conditions encoded: the building is of significance for the Canton (the open term). No exception is written for
tač. a (st. 4 names tač. b only). Compliant: the request goes to the Ministry. -/
def toMinistry : Norm Request Body :=
  { source := src "čl. 64 st. 3 tač. a",
    enacted := 20110705,
    scope := fun r => cantonSignificance.Holds r,
    deontic := .duty fun _ b => b = .ministry }

/-- čl. 64 st. 4 (quoted above).

Conditions encoded: a building of transport, communal or energy infrastructure ("za građevine saobraćajne,
komunalne i energetske infrastrukture"); over two or more municipalities (the case of tač. b it departs from:
"Iznimno, od odredbi stava (3) tačka b)"); the request is for the part in one municipality ("za dio
infrastrukture koji se odnosi na područje te općine"). No exception is written elsewhere. Compliant: the request
goes to that municipality's authority for spatial planning. -/
def toMunicipality : Norm Request Body :=
  { source := src "čl. 64 st. 4",
    enacted := 20110705,
    scope := fun r => r.infrastructure = true ∧ r.severalMunicipalities = true ∧ r.partInOneMunicipality = true,
    deontic := .duty fun _ b => b = .municipalAuthority }

/-- The witness: the Cazin section of a regional water main through Bihać and Cazin. -/
def waterMain : Request :=
  { building := "regional water main, Cazin section", infrastructure := true, severalMunicipalities := true,
    partInOneMunicipality := true }

/-- A building of significance for the Canton that is not infrastructure over several municipalities. -/
def hospital : Request :=
  { building := "cantonal hospital", infrastructure := false, severalMunicipalities := false,
    partInOneMunicipality := false }

/-- An infrastructure section over two municipalities that the regulation does not list. -/
def localRoad : Request :=
  { building := "local road between two villages of neighbouring municipalities, one section",
    infrastructure := true, severalMunicipalities := true, partInOneMunicipality := true }

theorem collide (h : Determined [cantonSignificance] waterMain) : Collide toMinistry toMunicipality waterMain :=
  ⟨Norm.applies_of_no_exceptions rfl (h _ (List.Mem.head _)),
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun b ⟨h1, h2⟩ => by rw [h1] at h2; exact Body.noConfusion h2⟩

/-- The witness in words: the Government's regulation lists a regional water main through Bihać and Cazin among
the buildings of significance for the Canton; the investor asks for the location information for the Cazin
section. Tač. a sends the request to the Ministry, st. 4 to the Cazin municipal authority; one request goes to one
body. Both provisions are of one act, so posterior does not apply; their conditions cross (a listed hospital falls
under tač. a only, an unlisted road section over two municipalities under st. 4 only), so specialis does not
decide; no clause says which prevails. The conflict is genuine, if the regulation so determines. -/
theorem conflict (hw : Determined [cantonSignificance] waterMain)
    (hh : Determined [cantonSignificance] hospital) (hr : ¬ cantonSignificance.Holds localRoad) :
    GenuineConflict toMinistry toMunicipality :=
  ⟨waterMain, collide hw,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := hospital) (hh _ (List.Mem.head _)) (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := localRoad) ⟨rfl, rfl, rfl⟩ hr)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: were every infrastructure section over several municipalities listed, and some listed building not
such a section, st. 4 would be strictly narrower than tač. a, and *lex specialis* would settle the pair for the
municipal authority: no defect. -/
theorem settled_if_all_listed
    (hall : ∀ r, toMunicipality.scope r → cantonSignificance.Holds r)
    (hh : Determined [cantonSignificance] hospital) :
    Settled toMunicipality toMinistry :=
  settled_specialis_within_act rfl rfl rfl
    ⟨hall, hospital, hh _ (List.Mem.head _), fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0547
