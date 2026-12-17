import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0226: cadastre of real property for part of a cadastral municipality: the Administration decides on it on request where no land register exists (RS cadastre rulebook čl. 2 st. 3) vs established only for the whole cadastral municipality (Zakon o premjeru i katastru RS čl. 71 st. 2, after 62/18)

Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog
suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23; not an official consolidated text, the corpus's consolidation).
čl. 71 st. 2 is the 6/12 text. Its st. 3 was an exception to st. 2 in 6/12 ('Izuzetno od stava 2.'), became a rule for
part of a municipality in 110/16, and was deleted by 62/18 čl. 12 (in force 18 July 2018); st. 3 is now the list of
data the cadastre is established from. The Constitutional Court did not accept the initiative against 62/18 čl. 12
(U-74/18, recorded in the act's meta.json).

Правилник о начину оснивања и одржавања катастра непокретности Републике Српске (Službeni glasnik Republike Srpske
11/14, 25/14, 31/15), made by the director of the Republic Administration with the Government's consent under the
law's čl. 179 tač. ž (its preamble); čl. 2 st. 3 is the 25/14 text. Formalized in MH-466.

Law čl. 71 st. 2: 'Katastar nepokretnosti osniva se za cijelu katastarsku opštinu.' čl. 72 st. 2: 'Odluku o
katastarskom premjeru i osnivanju katastra nepokretnosti donosi Uprava.'

Rulebook čl. 2 st. 3: 'Одлуку о оснивању катастра непокретности за дио катастарске општине, а најмање за једну
парцелу, у складу са чланом 71. став 3. Закона, Управа доноси по захтјеву странке само у случају када за те
непокретности не постоји земљишна књига.'

Modelling choices.
* Situation: a decision of the Uprava (the Republic Administration for Geodetic and Property Affairs) to establish the
  cadastre of real property in a cadastral municipality of law čl. 71 st. 1, with the facts the rulebook tests: a
  party asked for it, and no land register exists for the parcels concerned.
* Conduct: the area the decision covers: the whole cadastral municipality, or a part of it (at least one parcel).
* The rulebook's words 'у складу са чланом 71. став 3. Закона' name the paragraph that allowed this until 62/18. The
  permission is written out in the rulebook itself (who decides, on what, for which area, in which case), so it does
  not fall away with the paragraph it cites; it now has no basis in the law, which is what makes it collide. The
  doubt that the permission 'refers to nothing' is answered so in the finding's explanation.
* No priority clause: neither provision yields to the other. Law čl. 179a st. 2 (110/16) keeps earlier bylaws only
  'ukoliko nisu u suprotnosti sa ovim zakonom', and 90/23 čl. 179v st. 3 keeps existing bylaws in application 'do
  usklađivanja'; neither lets the bylaw prevail over the law (no 'bez obzira na', no yield clause in čl. 71), and the
  second keeps the rulebook governing, so both norms govern today.
* Leftovers of the deleted exception elsewhere in the law (čl. 191 st. 1, 'dio katastarske opštine ili jednu parcelu
  u skladu sa članom 71. stav 3.', čl. 192, the same words with 'članom 76. stav 3.' (corrected in the cross-check,
  MH-470: čl. 192 cites čl. 76, whose st. 3 is the professional exam since 110/16), and čl. 78 st. 2 tač. b, čl. 116
  st. 1, čl. 187) presuppose
  establishment for a part but grant no power to decide it; they are not encoded as exceptions to čl. 71 st. 2.
-/

namespace BihLaw.Findings.Bih0226

/-- A decision of the Uprava to establish the cadastre of real property. -/
structure Decision where
  /-- The cadastral municipality is one of those of law čl. 71 st. 1, where a cadastral record (katastarska
  evidencija) and the land register are in force, so the cadastre of real property is to be established there. -/
  municipalityOfSt1 : Bool
  /-- A party asked for the cadastre to be established ('по захтјеву странке'). -/
  partyRequest : Bool
  /-- No land register exists for the real property concerned ('када за те непокретности не постоји земљишна
  књига'). -/
  noLandRegister : Bool
  deriving Repr

/-- The area for which the decision establishes the cadastre. -/
inductive Area where
  /-- The whole cadastral municipality ('za cijelu katastarsku opštinu'). -/
  | wholeMunicipality
  /-- A part of the cadastral municipality, at least one parcel ('за дио катастарске општине, а најмање за једну
  парцелу'). -/
  | partOfMunicipality
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину оснивања и одржавања катастра непокретности Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 11/14, 25/14, 31/15", article }

/-- Law čl. 71 st. 2: "Katastar nepokretnosti osniva se za cijelu katastarsku opštinu.", read with st. 1 (the
municipalities where it is established) and čl. 72 st. 2 ("Odluku o katastarskom premjeru i osnivanju katastra
nepokretnosti donosi Uprava.").

Conditions encoded: a decision establishing the cadastre in a municipality of st. 1. Compliant: the decision covers
the whole cadastral municipality. No exception: the one in st. 3 was deleted by 62/18. -/
def lawWhole : Norm Decision Area :=
  { source := lawSource "čl. 71 st. 2"
    scope := fun d => d.municipalityOfSt1 = true
    deontic := .duty fun _ a => a = .wholeMunicipality }

/-- Rulebook čl. 2 st. 3: "Одлуку о оснивању катастра непокретности за дио катастарске општине, а најмање за једну
парцелу, у складу са чланом 71. став 3. Закона, Управа доноси по захтјеву странке само у случају када за те
непокретности не постоји земљишна књига.", read with st. 2 (the Uprava decides on establishment 'у складу са чл. 71. и
72. Закона').

Conditions encoded: a decision establishing the cadastre in a municipality of law čl. 71 st. 1; a party's request; no
land register for the real property concerned. Allows: a decision for a part of the municipality. -/
def rulebookPart : Norm Decision Area :=
  { source := rulebookSource "čl. 2 st. 3"
    scope := fun d => d.municipalityOfSt1 = true ∧ d.partyRequest = true ∧ d.noLandRegister = true
    deontic := .permission fun _ a => a = .partOfMunicipality }

/-- Witness: in 2024 the owner of one parcel in a cadastral municipality where the cadastre of real property has not
yet been established asks the Uprava to establish it for his parcel, for which no land register exists. -/
def witness : Decision := { municipalityOfSt1 := true, partyRequest := true, noLandRegister := true }

theorem collide : Collide rulebookPart lawWhole witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.partOfMunicipality, rfl, fun h => Area.noConfusion h⟩⟩

/-- The norms collide wherever the rulebook governs: its every case is one the law reserves to the whole
municipality. -/
theorem collide_iff (d : Decision) : Collide rulebookPart lawWhole d ↔ rulebookPart.applies d := by
  constructor
  · intro ⟨h, _⟩
    exact h
  · intro h
    exact ⟨h, Norm.applies_of_no_exceptions rfl h.1.1, ⟨.partOfMunicipality, rfl, fun h => Area.noConfusion h⟩⟩

/-- The witness in words: after 18 July 2018 (when 62/18 deleted law čl. 71 st. 3 as worded by 110/16) the owner of
one parcel asks the Uprava to establish the cadastre of real property for that parcel alone; no land register exists
for it, and the cadastral municipality is one where the cadastre is still to be established. Rulebook čl. 2 st. 3
allows the Uprava to decide to establish the cadastre for that part of the municipality. Law čl. 71 st. 2 allows it
only for the whole cadastral municipality, and no provision of the law any longer makes an exception. The rulebook
allows what the law forbids. The rulebook is a bylaw of the law; neither yields to the other, and specialis and
posterior do not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict rulebookPart lawWhole :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (d : Decision) (ha : lawWhole.applies d) (hb : rulebookPart.applies d) :
    Prevails lawWhole rulebookPart d :=
  (superior_beats_posterior (a := lawWhole) (b := rulebookPart) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0226
