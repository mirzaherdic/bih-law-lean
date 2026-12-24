import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0751: a building with a completion certificate instead of a use permit (čl. 129 st. 2) and the inspector's duty to ban the use of every building without a use permit (čl. 162 st. 1)

Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog
kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26; the amending laws
applied in MH-190). Čl. 129, 135, 137 and 162 are text of 7/13. Formalized in MH-771; the shape of BIH-0548 (USK).

**The reading taken.** Čl. 129 st. 1 lets a building be used once 'dozvola za njenu upotrebu (u daljem tekstu:
odobrenje za upotrebu)' is issued. St. 2, 'Izuzetno od prethodnog stava', has a completion certificate ('uvjerenje o
završetku objekta') issued instead for the listed buildings, so they may be used on it without a use permit (a
permission); čl. 169 st. 1 agrees, fining only use 'bez odobrenja za upotrebu, odnosno uvjerenja o završetku objekta'.
Čl. 162 st. 1, first indent, gives the inspector 'pravo i dužnost' (a duty) to ban the use of a building where the
'odobrenje za upotrebu' was not obtained, and names one exempt group, the buildings of čl. 135 st. 1 and 2. The conduct
both judge is the use of the building without a use permit: it continues lawfully, or it is banned.

**'Odobrenje za upotrebu' in čl. 162** is read as the act defines it in čl. 129 st. 1, the use permit. The act keeps the
two documents apart and names both where it means both (čl. 129 st. 5, 130 st. 1, 134 st. 9, 140 st. 1, 169 st. 1), and
čl. 137 st. 2 adapts the wording only of čl. 129–136 to the certificate. On the other reading (čl. 162 satisfied by the
certificate) nothing collides: `systematic_no_collision`.

**Priority.** One act, no clause on priority. The conditions cross because of the exempt group: a house entered in the
cadastre in 2005 with a building permit (čl. 135 st. 2) that later obtained the certificate is under čl. 129 st. 2 and
outside the ban; a building with neither document is under the ban only. The proof does not rest on a building that has
both a use permit and a certificate. This is what parts the finding from BIH-0723 (ZDK), where the ban exempts nobody.

Left out: the second indent of čl. 162 st. 1 (use dangerous to life and health) is another ground for a ban; the use of
a part of a building is treated like the whole.
-/

namespace BihLaw.Findings.Bih0751

open BihLaw

/-- The municipalities for which čl. 135 st. 1 sets a date. -/
inductive Municipality where
  | gorazde
  | focaUstikolina
  | palePraca

/-- What the building is, by the classes čl. 129 st. 2 names. -/
inductive Kind where
  /-- 'individualni stambeni objekat' or another building of residential purpose, by its measures below -/
  | residential
  /-- 'građevina stambene i poslovne namjene' -/
  | residentialBusiness
  /-- 'poslovni objekat' -/
  | business
  /-- 'zahvat u prostoru definisan članom 109.' -/
  | work109
  | other

/-- A building, by the facts čl. 129 st. 2, 135 and 162 st. 1 test. -/
structure Building where
  municipality : Municipality
  kind : Kind
  /-- 'na posebnoj građevinskoj parceli' (čl. 2 st. 1 tač. 32 and 33) -/
  ownParcel : Bool
  /-- the number of flats (tač. 32: 'najviše tri stana') -/
  flats : Nat
  /-- floors above the ground floor (tač. 32: 'dvije nadzemne etaže'; tač. 33: 'maksimalno dvije etaže') -/
  upperFloors : Nat
  /-- the useful area, in dm² (400 m² = 40000 dm², 100 m² = 10000 dm²) -/
  usefulAreaDm2 : Nat
  /-- the effects of the business stay 'u dopuštenim granicama za stambena naselja' (tač. 33) -/
  effectsWithinLimits : Bool
  /-- the day it was entered in the cadastre, `YYYYMMDD`, if it was -/
  cadastreEntry : Option Nat
  /-- 'posjeduju odobrenje za građenje' (čl. 135 st. 2) -/
  buildingPermit : Bool
  /-- 'uvjerenje o završetku objekta' issued after the technical inspection (čl. 129 st. 2, čl. 137 st. 1) -/
  certificate : Bool
  /-- 'pribavljeno odobrenje za upotrebu' (čl. 129 st. 1, čl. 162 st. 1) -/
  usePermit : Bool
  /-- its purpose was changed ('promjena namjene', čl. 139 st. 1) -/
  purposeChanged : Bool

/-- What happens to the building's use. -/
structure Use where
  /-- the inspector's decision bans it ('rješenjem narediti zabranu upotrebe') -/
  prohibited : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
    article }

/-- Čl. 135 st. 1: "do 01.09.1975. godine u Općini Goražde, do 01.01.1983. godine u Općini Foča–Ustikolina i do 10.11.
2000. godine u Općini Pale - Prača". -/
def Municipality.oldEntryLimit : Municipality → Nat
  | .gorazde => 19750901
  | .focaUstikolina => 19830101
  | .palePraca => 20001110

/-- The buildings of čl. 135 st. 1 ("građevine upisane u nadležnom katastru do …") and st. 2 ("građevine upisane u
nadležnom katastru nakon datuma navedenih u stavu (1) ovog člana, a do stupanja na snagu ovog Zakona, … ukoliko
posjeduju odobrenje za građenje"). The act (15/09) entered into force on 6. 1. 2010. -/
def Building.clan135 (b : Building) : Prop :=
  ∃ d, b.cadastreEntry = some d ∧
    (d ≤ b.municipality.oldEntryLimit ∨
      (b.municipality.oldEntryLimit < d ∧ d < 20100106 ∧ b.buildingPermit = true))

/-- The buildings of čl. 129 st. 2: "individualne stambene i stambeno-poslovne objekte, poslovne objekte korisne
površine do 100 m², te zahvate u prostoru definisane članom 109.", the first two by čl. 2 st. 1 tač. 32 ("na posebnoj
građevinskoj parceli sa najviše tri stana, koja nema više od podruma, prizemlja i dvije nadzemne etaže … i čija korisna
površina ne prelazi 400 m2") and tač. 33 ("na posebnoj građevinskoj parceli, maksimalne korisne površine do 400 m2 …
sa prizemljem i maksimalno dvije etaže …, pri čemu uticaji na okolinu od poslovne djelatnosti moraju ostati u
dopuštenim granicama za stambena naselja"). -/
def Building.certificateClass (b : Building) : Prop :=
  match b.kind with
  | .residential => b.ownParcel = true ∧ b.flats ≤ 3 ∧ b.upperFloors ≤ 2 ∧ b.usefulAreaDm2 ≤ 40000
  | .residentialBusiness =>
      b.ownParcel = true ∧ b.upperFloors ≤ 2 ∧ b.usefulAreaDm2 ≤ 40000 ∧ b.effectsWithinLimits = true
  | .business => b.usefulAreaDm2 ≤ 10000
  | .work109 => True
  | .other => False

/-- Čl. 129 st. 2, read with st. 1: "Izuzetno od prethodnog stava, za individualne stambene i stambeno-poslovne objekte,
poslovne objekte korisne površine do 100 m², te zahvate u prostoru definisane članom 109. Ovog Zakona, izdaje se
uvjerenje o završetku objekta nakon izvršenog tehničkog pregleda."

Conditions encoded: a building of one of the four classes, with the certificate issued. Allows: the use continues on
the certificate (no ban). Exception, čl. 139 st. 1: "Prije početka korištenja objekta kod promjene namjene potrebno je
pribaviti odobrenje za upotrebu za novu namjenu" (added after the cross-check, MH-1128). -/
def usedOnCertificate : Norm Building Use :=
  { source := src "čl. 129 st. 2"
    scope := fun b => b.certificateClass ∧ b.certificate = true
    exceptions := [{ source := src "čl. 139 st. 1", holds := fun b => b.purposeChanged = true }]
    deontic := .permission fun _ u => u.prohibited = false }

/-- Čl. 162 st. 1, first indent: "Inspektor ima pravo i dužnost rješenjem narediti zabranu upotrebe građevine ili njenog
dijela u slučaju - da nije pribavljeno odobrenje za upotrebu za građevinu ili njen dio, osim za građevine iz člana 135.
stavovi 1. i 2. ovog Zakona".

Conditions encoded: no use permit obtained, and not a building of čl. 135 st. 1 or 2 (the indent's own 'osim').
Compliant: the use is banned. -/
def inspectorBans : Norm Building Use :=
  { source := src "čl. 162 st. 1"
    scope := fun b => b.usePermit = false ∧ ¬ b.clan135
    deontic := .duty fun _ u => u.prohibited = true }

/-- A family house of 150 m² in Goražde, one flat, built on a building permit and entered in the cadastre in 2022,
inspected and given its completion certificate; no use permit, since none is issued for it. -/
def house2022 : Building :=
  { municipality := .gorazde, kind := .residential, ownParcel := true, flats := 1, upperFloors := 1,
    usefulAreaDm2 := 15000, effectsWithinLimits := true, cadastreEntry := some 20220615, buildingPermit := true,
    certificate := true, usePermit := false, purposeChanged := false }

/-- The same house entered in the cadastre in 2005: a building of čl. 135 st. 2. -/
def house2005 : Building := { house2022 with cadastreEntry := some 20050615 }

/-- The same house without a certificate. -/
def houseWithoutPapers : Building := { house2022 with certificate := false }

theorem house2022_class : house2022.certificateClass := ⟨rfl, by decide, by decide, by decide⟩

theorem house2022_not135 : ¬ house2022.clan135 := by
  rintro ⟨d, hd, h⟩
  cases hd
  rcases h with h | ⟨_, h, _⟩ <;> exact absurd h (by decide)

theorem collide : Collide usedOnCertificate inspectorBans house2022 :=
  ⟨⟨⟨house2022_class, rfl⟩, fun e he h => by
      cases List.mem_singleton.1 he
      exact Bool.noConfusion h⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, house2022_not135⟩,
    { prohibited := false }, rfl, fun h => Bool.noConfusion h⟩

/-- The conditions cross, with no building that holds both documents: the house of 2005 is under čl. 129 st. 2 and
exempt from the ban (čl. 135 st. 2); the house without papers is under the ban only. -/
theorem incomparable :
    ¬ MoreSpecific usedOnCertificate inspectorBans ∧ ¬ MoreSpecific inspectorBans usedOnCertificate :=
  ⟨not_moreSpecific_of (t := house2005) ⟨⟨rfl, by decide, by decide, by decide⟩, rfl⟩
      fun h => h.2 ⟨20050615, rfl, Or.inr ⟨by decide, by decide, rfl⟩⟩,
    not_moreSpecific_of (t := houseWithoutPapers) ⟨rfl, house2022_not135⟩ fun h => Bool.noConfusion h.2⟩

/-- The witness in words: a family house of 150 m² in Goražde, built on a building permit and entered in the cadastre in
2022. The commission inspected it and the service issued the completion certificate; the family lives in it. Čl. 129
st. 2 governs it (an individual residential building with its certificate) and lets it be used without a use permit.
Čl. 162 st. 1 governs it too (no use permit was obtained, and it is not a building of čl. 135 st. 1 or 2, having been
entered after 6. 1. 2010) and binds the inspector to ban its use. Leaving the use alone breaches the duty; banning it
takes away what st. 2 allows. One act, crossing conditions, no clause on priority. -/
theorem conflict : GenuineConflict usedOnCertificate inspectorBans :=
  ⟨house2022, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading the module does not take: the certificate that stands in for the use permit satisfies čl. 162 too,
written as an exception for the buildings of čl. 129 st. 2. -/
def inspectorBansSystematic : Norm Building Use :=
  { inspectorBans with
    exceptions := [{ source := src "čl. 129 st. 2", holds := fun b => b.certificateClass ∧ b.certificate = true }] }

/-- Control: on that reading the two never collide. -/
theorem systematic_no_collision (b : Building) : ¬ Collide usedOnCertificate inspectorBansSystematic b := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_singleton_self _) ha.1

end BihLaw.Findings.Bih0751
