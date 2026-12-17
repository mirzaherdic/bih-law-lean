import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0226, cross-check (MH-470)

Second formalization, written without reading `BihLaw.Findings.Bih0226` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-470 and the text in
`corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske/` and
`corpus/rs/pravilnik-o-nacinu-osnivanja-i-odrzavanja-katastra-nepokretnosti-republike-srpske/`.

**The law.** Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12,
110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23):

* čl. 71 st. 1: "Katastar nepokretnosti osniva se u katastarskim opštinama u kojima je na snazi
  popisni katastar, katastar zemljišta … (u daljem tekstu: katastarska evidencija) i zemljišna knjiga."
* čl. 71 st. 2: "Katastar nepokretnosti osniva se za cijelu katastarsku opštinu."
* History of čl. 71 (scripts/corpus/amendments/rs-zakon-o-premjeru-i-katastru-republike-srpske.json):
  6/12 had a st. 3 beginning "Izuzetno od stava 2."; 110/16 čl. 10 replaced it with "Katastar
  nepokretnosti može da se osnuje za dio katastarske opštine, a najmanje za jednu parcelu na osnovu
  odluke Uprave, s tim da je podnosilac zahtjeva obavezan da snosi troškove tog postupka."; 62/18
  čl. 12 deleted that paragraph and renumbered the rest. The text in force leaves st. 2 without an
  exception. 62/18 čl. 21 inserted a transitional čl. 185a (procedures begun before 62/18 to be
  completed under this law); U-74/18 (95/19) found it unconstitutional, so no transitional clause of
  62/18 keeps part-municipality establishment alive.
* čl. 75 st. 2: "Izlaganje … vrši se po katastarskim opštinama."
* čl. 179a st. 2 (110/16): "Do usklađivanja podzakonskih akata sa ovim zakonom primjenjivaće se propisi
  doneseni na osnovu važećeg Zakona, ukoliko nisu u suprotnosti sa ovim zakonom."
* čl. 179v st. 3 (90/23): "Do usklađivanja podzakonskih akata iz čl. 179, 179a. i 179b. sa odredbama
  ovog zakona primjenjivaće se važeći podzakonski akti."

**The bylaw.** Правилник о начину оснивања и одржавања катастра непокретности Републике Српске
(Službeni glasnik Republike Srpske 11/14, 25/14, 31/15), of the director of the Administration under
čl. 179 tač. ž of the law; čl. 2 st. 3 replaced and čl. 87a inserted by 25/14, not touched since:

* čl. 2 st. 1: "Катастар непокретности, у складу са чланом 71. Закона …, оснива се у поступку
  излагања …"
* čl. 2 st. 3: "Одлуку о оснивању катастра непокретности за дио катастарске општине, а најмање за
  једну парцелу, у складу са чланом 71. став 3. Закона, Управа доноси по захтјеву странке само у
  случају када за те непокретности не постоји земљишна књига."
* čl. 87a: "Катастар непокретности за дио катастарске општине, а најмање за једну парцелу, основаће
  се и у случају када за те непокретности постоји земљишна књига, уколико је поступак оснивања у
  складу са чланом 71. став 3. Закона покренут прије ступања на снагу овог правилника."

**The collision.** After 62/18 entered into force (published 10 July 2018, in force on the eighth
day: 18 July 2018), a party asks the Administration to establish the cadastre of real property for
part of a cadastral municipality (at least one parcel), in a municipality where the cadastral records
and the land register are in force, for immovables that have no land-register entry. The bylaw
allows the Administration to decide on establishment for that part. The law establishes the
cadastre only for the whole cadastral municipality. A permission the duty does not allow: a
permission conflict, between a law and its bylaw, so genuine (`conflict`); the law is applied
(`law_prevails`).

**Readings.**

* *čl. 71 st. 2 forbids part-municipality establishment.* "osniva se za cijelu katastarsku opštinu"
  is read as binding the extent of every establishment the Administration decides (čl. 72 st. 2,
  bylaw čl. 2 st. 2). The legislator first wrote an exception to it ("Izuzetno od stava 2."), then a
  power for part of a municipality (110/16), then deleted that power (62/18): the deletion makes the
  reading plain. The bylaw's čl. 2 st. 3 now cites a "čl. 71 st. 3" that, since 62/18, is the
  paragraph on the data the cadastre is established from.
* *What the law still says about parts.* čl. 187 and čl. 192 name a cadastre established for "dio
  katastarske opštine"; both are transitional/final provisions describing effects of a cadastre
  already established (čl. 192 by a reference to "člana 76. stav 3", which since 110/16 is the
  paragraph on the professional exam). Neither gives the Administration a power to establish for a
  part. čl. 185 st. 1 concerns procedures begun before 6/12 and is outside the witness.
* *The bylaw's permission.* čl. 2 st. 3 is read as a power ("Управа доноси по захтјеву странке")
  limited to immovables without a land register ("само у случају"). Only the power is encoded; its
  limit is not needed for the collision. čl. 87a widens the power to immovables with a land register
  for procedures begun before 11/14 entered into force (1 March 2014); it is not encoded, and the
  witness is a request after 62/18, so it does not reach it.
* *čl. 71 st. 1.* The bylaw establishes the cadastre "у складу са чланом 71. Закона" (čl. 2 st. 1), so
  both norms carry st. 1's condition on the municipality (cadastral records and land register in
  force). "за те непокретности не постоји земљишна књига" is about the requested immovables, not the
  whole municipality (as law čl. 89a st. 1 tač. g speaks of "određene nepokretnosti" without a land
  register in an establishment procedure).
* *Dates.* The law's norm is čl. 71 st. 2 as it stands since 62/18; the situation carries
  `after6218` and only the law's scope requires it (the bylaw's provision governs since 25/14). The
  ranks differ, so this asymmetry gives no *specialis* (`unsettled_of_rank_ne`).
* *The transitional clauses.* As in BIH-0225's cross-check: čl. 179a st. 2 restates *lex superior* for
  bylaws adopted under the law ("ukoliko nisu u suprotnosti sa ovim zakonom") and čl. 179v st. 3 keeps
  "važeći podzakonski akti" without qualifier; neither is a clause of the bylaw saying it gives way, so
  no `yields` is set. A bylaw left in force with a power the law has since withdrawn is the defect
  recorded (docs/method.md: superior decides but does not settle).
-/

namespace BihLaw.Findings.Bih0226CrossCheck

open BihLaw

/-- A request to establish the cadastre of real property. -/
structure Request where
  /-- the cadastral municipality is one where the cadastral records and the land register are in
  force (law čl. 71 st. 1) -/
  municipalityUnder71 : Bool
  /-- the establishment asked for covers a part of the cadastral municipality, at least one parcel -/
  partOfMunicipality : Bool
  /-- asked for by a party ("по захтјеву странке") -/
  partyRequest : Bool
  /-- a land register exists for the immovables concerned -/
  landRegister : Bool
  /-- the Administration decides on or after 18 July 2018 (62/18 in force) -/
  after6218 : Bool
  deriving Repr, DecidableEq

/-- The Administration's decision on establishment. -/
structure Decision where
  /-- the decision establishes the cadastre -/
  establishes : Bool
  /-- for the whole cadastral municipality (false: for the part requested) -/
  wholeMunicipality : Bool
  deriving Repr, DecidableEq

def zpk (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину оснивања и одржавања катастра непокретности Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 11/14, 25/14, 31/15", article }

/-- Law čl. 71 st. 2 (after 62/18), with st. 1. "Katastar nepokretnosti osniva se za cijelu
katastarsku opštinu." Conditions: a municipality under st. 1 ("u katastarskim opštinama u kojima je na
snazi … katastarska evidencija i zemljišna knjiga"), on or after 62/18 deleted the former st. 3.
Complying: no decision establishes the cadastre for less than the whole municipality. -/
def lawWhole : Norm Request Decision :=
  { source := zpk "čl. 71 st. 2"
    enacted := 20120203
    scope := fun r => r.municipalityUnder71 = true ∧ r.after6218 = true
    deontic := .duty fun _ d => d.establishes = true → d.wholeMunicipality = true }

/-- Bylaw čl. 2 st. 3 (25/14), with st. 1. "Одлуку о оснивању катастра непокретности за дио
катастарске општине, а најмање за једну парцелу, … Управа доноси по захтјеву странке само у случају
када за те непокретности не постоји земљишна књига." Conditions: a municipality under law čl. 71 (st. 1:
"у складу са чланом 71. Закона"), a request for part of it, by a party, no land register for those
immovables. Allows: a decision establishing the cadastre for that part. -/
def bylawPart : Norm Request Decision :=
  { source := pravilnik "čl. 2 st. 3"
    enacted := 20140301
    scope := fun r => r.municipalityUnder71 = true ∧ r.partOfMunicipality = true ∧
      r.partyRequest = true ∧ r.landRegister = false
    deontic := .permission fun _ d => d.establishes = true ∧ d.wholeMunicipality = false }

/-- A party's request, after 62/18, for part of a municipality with cadastral records and a land
register in force, for immovables with no land-register entry. -/
def witness : Request :=
  { municipalityUnder71 := true, partOfMunicipality := true, partyRequest := true,
    landRegister := false, after6218 := true }

theorem collide : Collide lawWhole bylawPart witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    ⟨{ establishes := true, wholeMunicipality := false }, ⟨rfl, rfl⟩, fun h => by cases h rfl⟩⟩

theorem unsettled : ¬ Settled lawWhole bylawPart ∧ ¬ Settled bylawPart lawWhole :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawWhole bylawPart witness :=
  (superior_beats_posterior (a := lawWhole) (b := bylawPart) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- A party asks, after 62/18, for the cadastre of real property to be established for part of a
cadastral municipality (at least one parcel) whose immovables have no land-register entry: the bylaw
lets the Administration decide on establishment for that part (čl. 2 st. 3); the law establishes the
cadastre only for the whole cadastral municipality (čl. 71 st. 2), its exception for a part having
been deleted by 62/18. -/
theorem conflict : GenuineConflict bylawPart lawWhole :=
  ⟨witness, ⟨collide.2.1, collide.1, collide.2.2⟩, ⟨unsettled.2, unsettled.1⟩⟩

/-- Before 62/18 the law's norm, as encoded, does not govern: no collision on a request decided
before 18 July 2018 (the reader's check that the date condition carries the finding). -/
theorem no_collision_before_6218 (r : Request) (h : r.after6218 = false) :
    ¬ Collide lawWhole bylawPart r := by
  intro ⟨⟨⟨_, h'⟩, _⟩, _⟩
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih0226CrossCheck
