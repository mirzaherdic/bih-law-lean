import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1654, cross-check (MH-1496)

Second formalization, written without reading `BihLaw.Findings.Bih1654` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1496, the text of both decrees in `corpus/` and the drawings on the
gazette pages (Službene novine Kantona Sarajevo 5/00, pp. 221-233; the annex of Službene novine Federacije BiH 48/09).

**The texts.** KS Prilog tač. 5.1.4: "U javnim prostorijama treba izvesti univerzalnu električnu instalaciju i signalizaciju";
tač. 1.9: it is "- utičnica za svjetiljku, televizor, telefon i dr. na visini od 40 cm; - utičnica u kuhinji iznad radne
plohe na visini od 100 cm; - utičnica iznad kreveta na visini od 80 cm". FBiH čl. 29 st. 1: "Elektro instalacije moraju …
imati: … 3) utičnicu u pristupačnoj kuhinji neposredno iznad radne plohe, 4) ostale utičnice postavljene u rasponu visina od
90 do 120 cm".

**Both decrees govern the works.** The cantonal one covers "planiranja, projektovanja, izgradnje i izvođenja drugih zahvata
na zgradama visokogradnje i svim otvorenim i pristupnim površinama za kretanje invalidnih lica na području Kantona
Sarajevo" (čl. 1) and is kept in application by the Zakon o prostornom uređenju Kantona Sarajevo 24/17 (čl. 67 st. 2,
čl. 180). The federal one covers the buildings of its čl. 5, which must be designed and built with its conditions (čl. 2
st. 1, čl. 44, čl. 51), in all of the Federation. Neither names the other; they are of two legal orders.

**Where čl. 29 reaches.** The entrance (čl. 16 st. 2 tač. 13), the communications (čl. 17 st. 1 tač. 10), WC, bathroom, kitchen,
room, classroom and workroom (čl. 18 to 21) must have installations by čl. 29, and buildings often used by persons with
disabilities must have them throughout (čl. 44 st. 1 tač. 6). The witness is the entrance hall of a health centre
(čl. 44 st. 1 tač. 5: čl. 16, 17, …), a public room of a public building.

**No way to keep both.** A socket at 40 cm and a second one at 90 cm do not help: tač. 4 binds all "ostale utičnice".

**The doubt.** Is a socket at 40 cm a condition "većeg stepena pristupačnosti" (čl. 1 st. 2)? The decree's own measure of reach is
90 to 120 cm throughout (čl. 12, 13, 29), so it hardly is; but since a range is not a minimum, arithmetic does not
decide it. The term is left open and the theorem assumes it does not hold.
-/

namespace BihLaw.Findings.Bih1654CrossCheck

open BihLaw

/-- Works on one building or public surface. -/
structure Works where
  /-- in the territory of Kanton Sarajevo (KS čl. 1) -/
  inKantonSarajevo : Bool
  /-- planned, designed, built or altered now (KS čl. 1; FBiH čl. 2 st. 1, čl. 44, čl. 51) -/
  designedOrBuilt : Bool
  /-- a building of public or business use of FBiH čl. 5 st. 2, whose list includes stops, streets and squares -/
  publicOrBusiness : Bool
  /-- the application with the main project was filed before the federal decree took effect (čl. 64) -/
  filedBeforeDecree : Bool
  /-- reconstruction of cultural heritage, with the heritage body's consent to deviate (čl. 52) -/
  heritageDeviation : Bool
  /-- protected nature area whose aims the conditions would endanger (čl. 53 st. 1) -/
  natureProtection : Bool
  /-- a public room of a public building (KS tač. 5, 5.1.4) -/
  publicRoom : Bool
  /-- a room or space whose installations FBiH čl. 16 to 21 or čl. 44 st. 1 tač. 6 put under čl. 29 -/
  underArticle29 : Bool
  deriving DecidableEq, Repr

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Uredba o urbanističko-tehničkim uvjetima, prostornim standardima i normativima za otklanjanje i sprječavanje stvaranja arhitektonsko-urbanističkih barijera za kretanje invalidnih lica koja koriste tehnička i ortopedska pomagala"
    gazette := "Službene novine Kantona Sarajevo 5/00", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprječavanje stvaranja arhitektonsko-urbanističkih prepreka za osobe sa umanjenim tjelesnim mogućnostima"
    gazette := "Službene novine Federacije BiH 48/09, 99/14", article }

/-- KS čl. 1, with the annex made part of the decree by čl. 2. -/
def KsScope (w : Works) : Prop := w.inKantonSarajevo = true ∧ w.designedOrBuilt = true

/-- FBiH čl. 2 st. 1, čl. 5 st. 1 and 2, čl. 44 st. 1. -/
def FbihScope (w : Works) : Prop := w.designedOrBuilt = true ∧ w.publicOrBusiness = true

/-- FBiH čl. 64: a main project under the earlier decree 10/04, filed before this one took effect. -/
def earlierProject : Exception Works :=
  { source := fbih "čl. 64", holds := fun w => w.filedBeforeDecree = true }

/-- FBiH čl. 52: "dopušteno je iznimno odstupiti od propisanih uvjeta pristupačnosti, uz prethodno pribavljenu saglasnost
nadležne institucije za zaštitu kulturno-historijskog naslijeđa". -/
def heritage : Exception Works :=
  { source := fbih "čl. 52", holds := fun w => w.heritageDeviation = true }

/-- FBiH čl. 53 st. 1: "neće se primijeniti odredbe ove Uredbe, ako bi se njihovom primjenom ugrozili ciljevi propisane
zaštite". -/
def nature : Exception Works :=
  { source := fbih "čl. 53 st. 1", holds := fun w => w.natureProtection = true }

/-- The heights in cm of the room's sockets other than those above a worktop or a bed. -/
abbrev Sockets := List Nat

/-- FBiH čl. 1 st. 2: "Odredbe ove Uredbe ne mogu predstavljati ograničenje za primjenu uvjeta većeg stepena
pristupačnosti". `Holds w`: in `w`, a socket at 40 cm is such a condition. -/
def higherDegree : OpenTerm Works :=
  { term := "uvjeta većeg stepena pristupačnosti"
    source := fbih "čl. 1 st. 2"
    decidedBy := "the body that issues the urbanistic consent and the building permit, the inspection, and the courts"
    why := "the decree sets a range of heights, not a minimum; whether a height outside it serves users of wheelchairs, sticks and crutches better is a judgement" }

/-- FBiH čl. 1 st. 2 as an exception: a condition of a higher degree of accessibility is not limited by the decree. -/
def higherDegreeStands : Exception Works :=
  { source := fbih "čl. 1 st. 2", holds := fun w => higherDegree.Holds w }

/-- KS Prilog tač. 5.1.4 with tač. 1.9: the public room has the universal installation, so a "utičnica za svjetiljku, televizor,
telefon i dr. na visini od 40 cm". One such socket is enough here, the reading easiest to meet. -/
def ksSockets : Norm Works Sockets :=
  { source := ks "Prilog tač. 1.9, 5.1.4"
    scope := fun w => KsScope w ∧ w.publicRoom = true
    deontic := .duty fun _ c => 40 ∈ c }

/-- FBiH čl. 29 st. 1 tač. 4: "ostale utičnice postavljene u rasponu visina od 90 do 120 cm". -/
def fbihSockets : Norm Works Sockets :=
  { source := fbih "čl. 29 st. 1 tač. 4"
    scope := fun w => FbihScope w ∧ w.underArticle29 = true
    exceptions := [earlierProject, heritage, nature, higherDegreeStands]
    deontic := .duty fun _ c => ∀ h ∈ c, 90 ≤ h ∧ h ≤ 120 }

/-- The entrance hall of a new health centre in Sarajevo. -/
def witness : Works :=
  { inKantonSarajevo := true, designedOrBuilt := true, publicOrBusiness := true, filedBeforeDecree := false
    heritageDeviation := false, natureProtection := false
    publicRoom := true, underArticle29 := true }

/-- **The conflict.** The canton wants a socket at 40 cm in the hall; the Federation wants every such socket between 90 and
120 cm, if the competent body does not find 40 cm a condition of a higher degree of accessibility. -/
theorem conflict (h : ¬ higherDegree.Holds witness) : GenuineConflict ksSockets fbihSockets :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl⟩,
    ⟨⟨⟨rfl, rfl⟩, rfl⟩, by
      simpa [fbihSockets, earlierProject, heritage, nature, higherDegreeStands, witness] using h⟩,
    fun _ ⟨h₁, h₂⟩ => absurd (h₂ 40 h₁).1 (by decide)⟩,
    unsettled_of_order_ne (by simp [ksSockets, fbihSockets, ks, fbih]) id id⟩

/-- Control: where 40 cm is a condition of a higher degree of accessibility, the federal decree gives way. -/
theorem no_collision_if_higher_degree {w : Works} (h : higherDegree.Holds w) : ¬ Collide ksSockets fbihSockets w :=
  not_collide_of_defeated_right ⟨higherDegreeStands, by simp [fbihSockets], h⟩

end BihLaw.Findings.Bih1654CrossCheck
