import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0548: a building with the certificate that it is not unlawfully built, used without a use permit (čl. 140 st. 2) and the inspector's duty to prohibit its use (čl. 161 st. 1 tač. a)

Unsko-sanski kanton, Zakon o prostornom uređenju i građenju (Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni
tekst, 8/26; čl. 127, 129, 140 and 161 are text of 8/25, unchanged by 8/26):

* čl. 129 st. 1: "Izgrađena građevina može se početi koristiti, odnosno staviti u pogon, … tek nakon što organ uprave
  nadležan za poslove građenja izda odobrenje za njenu upotrebu (u daljem tekstu: odobrenje za upotrebu)."
* čl. 140 st. 1: "Za građevine izgrađene poslije 23.05.1974. godine, a do 31.12.1991. godine, uz uslov da posjeduju
  odobrenje za građenje, nije potrebno vršiti tehnički pregled, niti donositi odobrenje za upotrebu."
* čl. 140 st. 2: "Za građevine za koje je izdato uvjerenje nadležne službe da se ne smatraju bespravno izgrađenim,
  uz posjedovanje dokaza o pravu građenja za predmetnu parcelu, nije potrebno vršiti tehnički pregled, niti donositi
  odobrenje za upotrebu."
* čl. 140 st. 4: for the buildings of st. 1 and 2 "kod kojih je došlo do odstupanja kod građenja u odnosu na
  odobrenje za građenje, odnosno uvjerenje da se ne smatraju bespravno izgrađenim, potrebno je … provesti postupak u
  skladu sa ovim Zakonom."
* čl. 161 st. 1: "Inspektor ima pravo i dužnost rješenjem narediti zabranu upotrebe građevine ili njenog dijela u
  slučaju: a) da nije pribavljeno odobrenje za upotrebu za građevinu ili njen dio, osim za građevine iz člana 140.
  stav (1) ovog Zakona,"
* čl. 127: "Građevine izgrađene do 23.05.1974. godine bez odobrenja za građenje ne smatraju se bespravno izgrađenim
  građevinama."

**The reading taken.** Čl. 140 st. 2 lifts, for a building with the certificate and the proof of the right to build,
the condition of čl. 129 st. 1 that a building is used only after its use permit, and says no use permit is to be
issued for it: such a building may lawfully be used without one (a permission). Čl. 161 st. 1 tač. a gives the
inspector "pravo i dužnost" (a duty) to order the use of every building without a use permit prohibited, and names
its one exception in its own words, the buildings of čl. 140 st. 1; it names none for those of st. 2, which have the
same exemption in the same words. The conduct both norms judge is the building's use without a use permit: it
continues lawfully, or it is prohibited by the inspector's decision. Čl. 140 st. 4 is written as an `Exception` of
the permission (a building that deviates from its certificate is sent to a procedure under the act); the witness does
not deviate.

**Priority.** One act, one rank, one legal order, and no clause on priority. The conditions cross: a building with
the certificate may also have a use permit (then st. 2 governs it and tač. a does not), and a building without a use
permit need not have the certificate (then tač. a governs it and st. 2 does not); so neither is strictly narrower and
*lex specialis* does not decide on the provisions' own conditions (`unsettled_within_act_of_incomparable`).

**Doubts** (in the finding's `explanation`): a court may read tač. a systematically as reaching only buildings that
need a use permit; the express "osim za građevine iz člana 140. stav (1)" speaks against it. Points b and c of
čl. 161 st. 1 (danger, trial run) are other grounds and are not modelled.
-/

namespace BihLaw.Findings.Bih0548

open BihLaw

/-- A building, by the facts čl. 127, 140 and 161 st. 1 tač. a test. -/
structure Building where
  /-- "izgrađene poslije 23.05.1974. godine, a do 31.12.1991. godine" (čl. 140 st. 1) -/
  built1974to1991 : Bool
  /-- "posjeduju odobrenje za građenje" (čl. 140 st. 1) -/
  buildingPermit : Bool
  /-- "izdato uvjerenje nadležne službe da se ne smatraju bespravno izgrađenim" (čl. 140 st. 2) -/
  certificate : Bool
  /-- "posjedovanje dokaza o pravu građenja za predmetnu parcelu" (čl. 140 st. 2) -/
  proofOfRight : Bool
  /-- "pribavljeno odobrenje za upotrebu" (čl. 161 st. 1 tač. a, čl. 129 st. 1) -/
  usePermit : Bool
  /-- "došlo do odstupanja kod građenja u odnosu na … uvjerenje" (čl. 140 st. 4) -/
  deviates : Bool

/-- What happens to the building's use. -/
structure Use where
  /-- the inspector's decision orders the use prohibited ("narediti zabranu upotrebe") -/
  prohibited : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- A building of čl. 140 st. 1: built after 23. 5. 1974 and up to 31. 12. 1991, with a building permit. -/
def Building.clan1401 (b : Building) : Prop := b.built1974to1991 = true ∧ b.buildingPermit = true

/-- čl. 140 st. 2, read with čl. 129 st. 1: "Za građevine za koje je izdato uvjerenje nadležne službe da se ne
smatraju bespravno izgrađenim, uz posjedovanje dokaza o pravu građenja za predmetnu parcelu, nije potrebno … niti
donositi odobrenje za upotrebu."

Conditions encoded: the certificate and the proof of the right to build. Exception: čl. 140 st. 4 (a building that
deviates from its certificate). Allows: the use continues without a use permit (no prohibition). -/
def noPermitNeeded : Norm Building Use :=
  { source := src "čl. 140 st. 2",
    scope := fun b => b.certificate = true ∧ b.proofOfRight = true,
    exceptions := [{ source := src "čl. 140 st. 4", holds := fun b => b.deviates = true }],
    deontic := .permission fun _ u => u.prohibited = false }

/-- čl. 161 st. 1 tač. a: "Inspektor ima pravo i dužnost rješenjem narediti zabranu upotrebe građevine … u slučaju:
a) da nije pribavljeno odobrenje za upotrebu za građevinu ili njen dio, osim za građevine iz člana 140. stav (1) ovog
Zakona".

Conditions encoded: no use permit obtained, and not a building of čl. 140 st. 1 (the point's own "osim"). Compliant:
the use is prohibited. -/
def inspectorProhibits : Norm Building Use :=
  { source := src "čl. 161 st. 1 tač. a",
    scope := fun b => b.usePermit = false ∧ ¬ b.clan1401,
    deontic := .duty fun _ u => u.prohibited = true }

/-- A family house built in 1965 without a building permit (not unlawfully built, čl. 127), with the municipal
service's certificate and the land-register extract as proof of the right to build, lived in, never given a use
permit, built as the certificate describes. -/
def house1965 : Building :=
  { built1974to1991 := false, buildingPermit := false, certificate := true, proofOfRight := true,
    usePermit := false, deviates := false }

/-- A certificate building that has a use permit: under čl. 140 st. 2, not under tač. a. -/
def certifiedWithPermit : Building := { house1965 with usePermit := true }

/-- A building with no use permit and no certificate: under tač. a, not under čl. 140 st. 2. -/
def plainWithoutPermit : Building := { house1965 with certificate := false }

theorem collide : Collide noPermitNeeded inspectorProhibits house1965 := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Bool.noConfusion h.1⟩,
    ⟨{ prohibited := false }, rfl, fun h => Bool.noConfusion h⟩⟩
  intro e he
  simp [noPermitNeeded] at he
  subst he
  exact Bool.noConfusion

theorem unsettled : ¬ Settled noPermitNeeded inspectorProhibits ∧ ¬ Settled inspectorProhibits noPermitNeeded :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := certifiedWithPermit) ⟨rfl, rfl⟩ fun h => Bool.noConfusion h.1)
    (not_moreSpecific_of (t := plainWithoutPermit) ⟨rfl, fun h => Bool.noConfusion h.1⟩
      fun h => Bool.noConfusion h.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness: a family house built in 1965 without a building permit, which čl. 127 says is not unlawfully built;
the municipal service has issued the certificate and the owner holds the proof of the right to build; it is lived in
and was never given a use permit. Čl. 140 st. 2 governs it (certificate and proof, no deviation) and lets it be used
without a use permit; čl. 161 st. 1 tač. a governs it too (no use permit, and it is not a building of čl. 140 st. 1,
having been built before 1974 and without a building permit) and binds the inspector to order its use prohibited.
Leaving the use alone breaches the duty; prohibiting it takes away what st. 2 allows. One act, conditions that cross,
no clause on priority: neither norm is settled over the other. -/
theorem conflict : GenuineConflict noPermitNeeded inspectorProhibits :=
  ⟨house1965, collide, unsettled⟩

/-- The systematic reading the module does not take: tač. a read as reaching only buildings that need a use permit,
so that the buildings of čl. 140 st. 2 are excepted too. -/
def inspectorProhibitsSystematic : Norm Building Use :=
  { inspectorProhibits with
    exceptions := [{ source := src "čl. 140 st. 2", holds := fun b => b.certificate = true ∧ b.proofOfRight = true }] }

/-- Control: on the systematic reading the two never collide. -/
theorem systematic_no_collision (b : Building) : ¬ Collide noPermitNeeded inspectorProhibitsSystematic b := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_singleton_self _) ha.1

end BihLaw.Findings.Bih0548
