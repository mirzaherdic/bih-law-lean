import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0847: the urban planning consent for infrastructure of significance for the Canton in one municipality: the municipal mayor (čl. 48 st. 1 tač. b) and the Ministry (čl. 48 st. 4 tač. a)

Kanton Sarajevo, Zakon o prostornom uređenju Kantona Sarajevo (Službene novine Kantona Sarajevo 24/17, 1/18; the amending
law applied by hand in `corpus/`, not an official consolidation; 1/18 changed neither čl. 48 nor čl. 141). Formalized in
MH-820.

* čl. 48 st. 1: "Zahtjev za izdavanje lokacijske informacije i donošenje urbanističke saglasnosti podnosi se općinskom
  načelniku za: a) izgradnju građevina i vršenje drugih zahvata na području općine; b) izgradnju saobraćajne, komunalne i
  energetske infrastrukture na području općine ili za dio infrastrukture koji se odnosi na područje općine."
* čl. 48 st. 4: "Zahtjev za izdavanje urbanističke saglasnosti podnosi se Ministarstvu za: a) izgradnju građevina i
  infrastrukture od značaja za Kanton; …"
* čl. 48 st. 5: "Posebnim aktom Skupština Kantona, na prijedlog Vlade Kantona, po predhodno pribavljenom mišljenju općinskih
  organa, utvrđuje građevine i radove na izgradnji infrastrukture od značaja za Kanton." (the act is not in `corpus/`)
* čl. 48 st. 6: "Organi iz st. (1), (2) i (4) su nadležni organi u smislu ovog zakona."
* čl. 141 st. 1 tač. c, among the tasks transferred to the municipal mayor: "donošenje urbanističke saglasnosti …, izuzetno
  d odredbi člana 48. stav (4) ovog zakona i za izgradnju građevina čija je korisna površina preko 10 000 m2, po prethodno
  pribavljenoj saglasnosti Ministarstva, …"

**The collision.** The Assembly's act lists a water main that lies wholly in the Municipality of Hadžići. St. 1 tač. b
sends the request for the urban planning consent to the municipal mayor, st. 4 tač. a to the Ministry. Each paragraph names
the one body that receives the request and is competent for it (st. 6), so no conduct honours both.

**Why nothing in the act decides it.** Neither item is written as an exception from the other. čl. 141 st. 1 tač. c departs
from st. 4 only for buildings with a useful area over 10 000 m2; it is encoded as an exception of st. 4 tač. a. čl. 49 has the
municipal mayor give an opinion 'kada urbanističku saglasnost donosi gradonačelnik ili Ministarstvo': it presupposes that the
other bodies are competent in some cases and does not say in which. The conditions cross, so *lex specialis* does not decide.

**The reconciling reading** (the doubt the finding carries): st. 4 as a list of works reserved to the Canton, to which st. 1
gives way. It adds to st. 1 tač. b a condition the text does not write; with it nothing collides
(`apart_if_st4_reserves`).

**Open term.** 'Od značaja za Kanton' is fixed by the Assembly's act. The theorem takes three determinations as hypotheses:
the water main is listed (the collision), a building that is not infrastructure is listed (st. 4 tač. a is not the narrower
item; st. 5 itself speaks of 'građevine i radove na izgradnji infrastrukture'), and some municipal infrastructure is not
listed (st. 1 tač. b is not the narrower item). `settled_if_all_listed` and `settled_if_only_infrastructure_listed` show what
the other determinations would do.

Not modelled: the location information, which st. 4 does not name; works on existing buildings (st. 4 tač. d); works of
interest for the Grad (st. 2 tač. b).
-/

namespace BihLaw.Findings.Bih0847

open BihLaw

/-- One request for an urban planning consent for new construction in the Canton. -/
structure Request where
  /-- which works (keeps apart requests with the same features) -/
  works : String
  /-- "saobraćajne, komunalne i energetske infrastrukture" -/
  infrastructure : Bool
  /-- the works lie "na području općine", wholly in one municipality -/
  inOneMunicipality : Bool
  /-- the request is for the "dio infrastrukture koji se odnosi na područje općine" -/
  partInMunicipality : Bool
  /-- "korisna površina" in m2; 0 for works that have none -/
  usefulArea : Nat

/-- The body to which the request is submitted and which is competent for it (čl. 48 st. 6). -/
inductive Body where
  | municipalMayor
  | ministry
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article }

/-- čl. 48 st. 4 tač. a 'od značaja za Kanton', fixed by the Assembly's act of st. 5. -/
def cantonSignificance : OpenTerm Request :=
  { term := "od značaja za Kanton",
    source := src "čl. 48 st. 4 tač. a",
    decidedBy := "the Assembly of the Canton, by the special act of čl. 48 st. 5 (not in corpus/)",
    why := "the law leaves the list of buildings and infrastructure works of significance for the Canton to that act" }

/-- čl. 48 st. 1 tač. b (quoted above).

Conditions encoded: transport, communal or energy infrastructure; either on the area of the municipality or the part of it
that relates to the municipality's area. No exception is written. Compliant: the request goes to the municipal mayor. -/
def toMayor : Norm Request Body :=
  { source := src "čl. 48 st. 1 tač. b",
    enacted := 20170630,
    scope := fun r => r.infrastructure = true ∧ (r.inOneMunicipality = true ∨ r.partInMunicipality = true),
    deontic := .duty fun _ b => b = .municipalMayor }

/-- čl. 48 st. 4 tač. a (quoted above).

Conditions encoded: a building or infrastructure of significance for the Canton (the open term). Exception: čl. 141 st. 1
tač. c, a useful area over 10 000 m2. Compliant: the request goes to the Ministry. -/
def toMinistry : Norm Request Body :=
  { source := src "čl. 48 st. 4 tač. a",
    enacted := 20170630,
    scope := fun r => cantonSignificance.Holds r,
    exceptions := [{ source := src "čl. 141 st. 1 tač. c", holds := fun r => 10000 < r.usefulArea }],
    deontic := .duty fun _ b => b = .ministry }

/-- The witness: a cantonal water main wholly in the Municipality of Hadžići. -/
def waterMain : Request :=
  { works := "cantonal water main in Hadžići", infrastructure := true, inOneMunicipality := true,
    partInMunicipality := false, usefulArea := 0 }

/-- A cantonal building that is not infrastructure. -/
def hospital : Request :=
  { works := "cantonal hospital", infrastructure := false, inOneMunicipality := true, partInMunicipality := false,
    usefulArea := 8000 }

/-- Municipal infrastructure the Assembly's act does not list. -/
def localRoad : Request :=
  { works := "local road in Hadžići", infrastructure := true, inOneMunicipality := true, partInMunicipality := false,
    usefulArea := 0 }

/-- Every listed infrastructure in a municipality without a useful area over 10 000 m2 is a collision. -/
theorem collide_of (r : Request) (hm : toMayor.scope r) (hc : cantonSignificance.Holds r) (ha : r.usefulArea ≤ 10000) :
    Collide toMayor toMinistry r := by
  refine ⟨Norm.applies_of_no_exceptions rfl hm, ⟨hc, fun e he => ?_⟩, fun b ⟨h1, h2⟩ => ?_⟩
  · cases List.mem_singleton.mp he
    exact Nat.not_lt.mpr ha
  · have e : Body.municipalMayor = Body.ministry := h1.symm.trans h2
    exact Body.noConfusion e

/-- The witness in words: the Assembly's act lists a water main that lies wholly in Hadžići, and the investor asks for the
urban planning consent. St. 1 tač. b (communal infrastructure on the area of a municipality) sends the request to the
municipal mayor; st. 4 tač. a (infrastructure of significance for the Canton) sends it to the Ministry. One act, so posterior
does not apply; the conditions cross (a listed hospital falls only under st. 4 tač. a, an unlisted local road only under st. 1
tač. b), so specialis does not decide; no clause orders the two. The conflict is genuine if the Assembly's act so
determines. -/
theorem conflict (hw : Determined [cantonSignificance] waterMain)
    (hh : Determined [cantonSignificance] hospital) (hr : ¬ cantonSignificance.Holds localRoad) :
    GenuineConflict toMayor toMinistry :=
  ⟨waterMain, collide_of waterMain ⟨rfl, Or.inl rfl⟩ (hw _ (List.Mem.head _)) (Nat.zero_le _),
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := localRoad) ⟨rfl, Or.inl rfl⟩ hr)
      (not_moreSpecific_of (t := hospital) (hh _ (List.Mem.head _)) (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: infrastructure the Assembly's act does not list goes to the municipal mayor alone. -/
theorem apart_if_not_listed (r : Request) (h : ¬ cantonSignificance.Holds r) : ¬ Collide toMayor toMinistry r :=
  fun hc => h hc.2.1.1

/-- Control: were all infrastructure in a municipality listed, and some other building too, st. 1 tač. b would be strictly
narrower and *lex specialis* would settle the pair for the municipal mayor. -/
theorem settled_if_all_listed (hall : ∀ r, toMayor.scope r → cantonSignificance.Holds r)
    (hh : Determined [cantonSignificance] hospital) : Settled toMayor toMinistry :=
  settled_specialis_within_act rfl rfl rfl
    ⟨hall, hospital, hh _ (List.Mem.head _), fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were only infrastructure in a municipality listed, and not all of it, st. 4 tač. a would be strictly narrower and
*lex specialis* would settle the pair for the Ministry. -/
theorem settled_if_only_infrastructure_listed (hall : ∀ r, cantonSignificance.Holds r → toMayor.scope r)
    (hr : ¬ cantonSignificance.Holds localRoad) : Settled toMinistry toMayor :=
  settled_specialis_within_act rfl rfl rfl
    ⟨hall, localRoad, ⟨rfl, Or.inl rfl⟩, hr⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 1 tač. b on the reading that st. 4 reserves its works to the Ministry: an exception the text does not write. -/
def toMayorReserved : Norm Request Body :=
  { toMayor with
    exceptions := [{ source := src "čl. 48 st. 4 tač. a", holds := fun r => cantonSignificance.Holds r }] }

/-- On that reading nothing collides. -/
theorem apart_if_st4_reserves (r : Request) : ¬ Collide toMayorReserved toMinistry r :=
  fun hc => hc.1.2 _ (List.mem_singleton.mpr rfl) hc.2.1.1

end BihLaw.Findings.Bih0847
