import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0848: the urban planning consent for a building of significance for the Canton on two or more municipalities of the Grad: the Gradonačelnik (čl. 48 st. 2 tač. a) and the Ministry (čl. 48 st. 4 tač. a)

Kanton Sarajevo, Zakon o prostornom uređenju Kantona Sarajevo (Službene novine Kantona Sarajevo 24/17, 1/18; the amending
law applied by hand in `corpus/`, not an official consolidation; 1/18 changed neither čl. 48 nor čl. 141). Formalized in
MH-820.

* čl. 48 st. 2: "Zahtjev za donošenje lokacijske informacije i urbanističke saglasnosti podnosi se gradonačelniku za:
  a) izgradnju građevina na području dvije ili više općina u sastavu Grada; …"
* čl. 48 st. 4: "Zahtjev za izdavanje urbanističke saglasnosti podnosi se Ministarstvu za: a) izgradnju građevina i
  infrastrukture od značaja za Kanton; … c) izgradnju građevina čija je korisna površina preko 10.000 m2; …"
* čl. 48 st. 5: "Posebnim aktom Skupština Kantona, na prijedlog Vlade Kantona, po predhodno pribavljenom mišljenju općinskih
  organa, utvrđuje građevine i radove na izgradnji infrastrukture od značaja za Kanton." (the act is not in `corpus/`)
* čl. 48 st. 6: "Organi iz st. (1), (2) i (4) su nadležni organi u smislu ovog zakona."
* čl. 141 st. 1, tasks transferred to the municipal mayor: "c) donošenje urbanističke saglasnosti, odobrenja za građenje i
  upotrebne dozvole, izuzetno d odredbi člana 48. stav (4) ovog zakona i za izgradnju građevina čija je korisna površina preko
  10 000 m2, po prethodno pribavljenoj saglasnosti Ministarstva, …"
* čl. 141 st. 2, tasks transferred to the Gradonačelnik: "donošenje urbanističke saglasnosti, … za izgradnju građevina, … iz
  člana 48. stav 2. ovog zakona."

**The collision.** The Assembly's act lists a cantonal hospital of 8 000 m2 on a site that lies in the Municipalities Centar
and Novo Sarajevo, both in the Grad. St. 2 tač. a sends the request to the Gradonačelnik, st. 4 tač. a to the Ministry. Each
names the one body that receives the request and is competent for it (st. 6), so no conduct honours both.

**Why nothing in the act decides it.** Neither item is an exception from the other. st. 4 tač. b gives the Ministry buildings
on several municipalities only where they are not in the Grad, or on a municipality and the Grad, so it does not reach this
site. čl. 141 st. 1 tač. c departs from st. 4 for buildings over 10 000 m2 and is encoded as an exception of it. The
conditions cross, so *lex specialis* does not decide.

**The reconciling reading** (the doubt the finding carries): st. 4 as a list of works reserved to the Canton, to which st. 2
gives way. The text does not write it; with it nothing collides (`apart_if_st4_reserves`).

**Open term.** 'Od značaja za Kanton' is fixed by the Assembly's act. The theorem takes three determinations as hypotheses:
the witness is listed (the collision), a building within one municipality is listed (st. 4 tač. a is not the narrower item),
and some building on two municipalities of the Grad is not listed (st. 2 tač. a is not the narrower item).

**Over 10 000 m2.** st. 4 tač. c is then removed by its exception, and the clash is between st. 2 tač. a (with čl. 141 st. 2)
and čl. 141 st. 1 tač. c, which departs from st. 4 only: the Gradonačelnik and a municipal mayor (`conflict_large`, with no
open term). It is a secondary result; the finding's claim is the pair of `conflict`.

Situation type: new construction of a building that is not transport, communal or energy infrastructure. The act's 'građevina'
includes such infrastructure (čl. 2 tač. g), but st. 1 tač. b has a rule of its own for it (BIH-0847). Also left out: the
location information, which st. 4 does not name, and works on existing buildings (st. 4 tač. d).
-/

namespace BihLaw.Findings.Bih0848

open BihLaw

/-- The area on which the building stands. -/
inductive Area where
  /-- "na području općine" -/
  | oneMunicipality
  /-- "na području dvije ili više općina u sastavu Grada" -/
  | severalInGrad
  /-- "na područjima dvije ili više općina koje nisu u sastavu Grada ili na području općine i Grada" (st. 4 tač. b) -/
  | severalBeyondGrad
  deriving DecidableEq

/-- One request for an urban planning consent for a new building that is not infrastructure. -/
structure Request where
  /-- which building (keeps apart requests with the same features) -/
  building : String
  area : Area
  /-- "korisna površina" in m2 -/
  usefulArea : Nat

/-- The body to which the request is submitted and which is competent for it (čl. 48 st. 6). -/
inductive Body where
  | municipalMayor
  /-- Gradonačelnik of the Grad Sarajevo -/
  | cityMayor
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

/-- čl. 48 st. 2 tač. a (quoted above).

Conditions encoded: a building on the area of two or more municipalities of the Grad. No exception is written. Compliant: the
request goes to the Gradonačelnik. -/
def toCityMayor : Norm Request Body :=
  { source := src "čl. 48 st. 2 tač. a",
    enacted := 20170630,
    scope := fun r => r.area = .severalInGrad,
    deontic := .duty fun _ b => b = .cityMayor }

/-- čl. 48 st. 4 tač. a (quoted above).

Conditions encoded: a building of significance for the Canton (the open term). Exception: čl. 141 st. 1 tač. c, a useful area
over 10 000 m2. Compliant: the request goes to the Ministry. -/
def toMinistry : Norm Request Body :=
  { source := src "čl. 48 st. 4 tač. a",
    enacted := 20170630,
    scope := fun r => cantonSignificance.Holds r,
    exceptions := [{ source := src "čl. 141 st. 1 tač. c", holds := fun r => 10000 < r.usefulArea }],
    deontic := .duty fun _ b => b = .ministry }

/-- čl. 141 st. 1 tač. c (quoted above).

Conditions encoded: a building with a useful area over 10 000 m2. The Ministry's prior consent is a step before the decision,
not a condition of the competence. The item departs from čl. 48 st. 4 and names no other paragraph, so nothing makes it
override or yield to st. 2. Compliant: a municipal mayor decides. -/
def largeToMunicipalMayor : Norm Request Body :=
  { source := src "čl. 141 st. 1 tač. c",
    enacted := 20170630,
    scope := fun r => 10000 < r.usefulArea,
    deontic := .duty fun _ b => b = .municipalMayor }

/-- The witness: a cantonal hospital on the boundary of Centar and Novo Sarajevo. -/
def hospital : Request :=
  { building := "cantonal hospital, Centar and Novo Sarajevo", area := .severalInGrad, usefulArea := 8000 }

/-- A cantonal building within one municipality. -/
def archive : Request :=
  { building := "cantonal archive, Centar", area := .oneMunicipality, usefulArea := 5000 }

/-- A building on two municipalities of the Grad that the Assembly's act does not list. -/
def housing : Request :=
  { building := "housing block, Centar and Novo Sarajevo", area := .severalInGrad, usefulArea := 3000 }

/-- Every listed building of at most 10 000 m2 on two or more municipalities of the Grad is a collision. -/
theorem collide_of (r : Request) (hg : r.area = .severalInGrad) (hc : cantonSignificance.Holds r)
    (ha : r.usefulArea ≤ 10000) : Collide toCityMayor toMinistry r := by
  refine ⟨Norm.applies_of_no_exceptions rfl hg, ⟨hc, fun e he => ?_⟩, fun b ⟨h1, h2⟩ => ?_⟩
  · cases List.mem_singleton.mp he
    exact Nat.not_lt.mpr ha
  · have e : Body.cityMayor = Body.ministry := h1.symm.trans h2
    exact Body.noConfusion e

/-- The witness in words: the Assembly's act lists a cantonal hospital of 8 000 m2 on a site in Centar and Novo Sarajevo, and
the investor asks for the urban planning consent. St. 2 tač. a (two municipalities of the Grad) sends the request to the
Gradonačelnik; st. 4 tač. a (significance for the Canton) sends it to the Ministry. One act, so posterior does not apply; the
conditions cross (a listed archive in one municipality falls only under st. 4 tač. a, an unlisted housing block on two only
under st. 2 tač. a), so specialis does not decide; no clause orders the two. The conflict is genuine if the Assembly's act so
determines. -/
theorem conflict (hw : Determined [cantonSignificance] hospital)
    (ha : Determined [cantonSignificance] archive) (hr : ¬ cantonSignificance.Holds housing) :
    GenuineConflict toCityMayor toMinistry :=
  ⟨hospital, collide_of hospital rfl (hw _ (List.Mem.head _)) (by decide),
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := housing) rfl hr)
      (not_moreSpecific_of (t := archive) (ha _ (List.Mem.head _)) (fun h => Area.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A building of 12 000 m2 on two municipalities of the Grad. -/
def largeBuilding : Request :=
  { building := "shopping centre, Centar and Novo Sarajevo", area := .severalInGrad, usefulArea := 12000 }

/-- Over 10 000 m2, with no open term: a shopping centre of 12 000 m2 in Centar and Novo Sarajevo goes to the Gradonačelnik
by st. 2 tač. a and to a municipal mayor by čl. 141 st. 1 tač. c. The conditions cross (3 000 m2 on two municipalities;
12 000 m2 in one). -/
theorem conflict_large : GenuineConflict toCityMayor largeToMunicipalMayor :=
  ⟨largeBuilding,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (by decide : 10000 < 12000),
      fun b ⟨h1, h2⟩ => by
        have e : Body.cityMayor = Body.municipalMayor := h1.symm.trans h2
        exact Body.noConfusion e⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := housing) rfl (by decide : ¬ 10000 < 3000))
      (not_moreSpecific_of (t := { building := "shopping centre, Centar", area := .oneMunicipality, usefulArea := 12000 })
        (by decide : 10000 < 12000) (fun h => Area.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: a building the Assembly's act does not list does not go to the Ministry by st. 4 tač. a. -/
theorem apart_if_not_listed (r : Request) (h : ¬ cantonSignificance.Holds r) : ¬ Collide toCityMayor toMinistry r :=
  fun hc => h hc.2.1.1

/-- Control: over 10 000 m2 the exception of čl. 141 st. 1 tač. c takes the building from the Ministry. -/
theorem apart_if_large (r : Request) (h : 10000 < r.usefulArea) : ¬ Collide toCityMayor toMinistry r :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

/-- Control: were every building on several municipalities of the Grad listed, and some other building too, st. 2 tač. a would
be strictly narrower and *lex specialis* would settle the pair for the Gradonačelnik. -/
theorem settled_if_all_listed (hall : ∀ r, toCityMayor.scope r → cantonSignificance.Holds r)
    (ha : Determined [cantonSignificance] archive) : Settled toCityMayor toMinistry :=
  settled_specialis_within_act rfl rfl rfl
    ⟨hall, archive, ha _ (List.Mem.head _), fun h => Area.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 2 tač. a on the reading that st. 4 reserves its works to the Ministry: an exception the text does not write. -/
def toCityMayorReserved : Norm Request Body :=
  { toCityMayor with
    exceptions := [{ source := src "čl. 48 st. 4 tač. a", holds := fun r => cantonSignificance.Holds r }] }

/-- On that reading nothing collides. -/
theorem apart_if_st4_reserves (r : Request) : ¬ Collide toCityMayorReserved toMinistry r :=
  fun hc => hc.1.2 _ (List.mem_singleton.mpr rfl) hc.2.1.1

end BihLaw.Findings.Bih0848
