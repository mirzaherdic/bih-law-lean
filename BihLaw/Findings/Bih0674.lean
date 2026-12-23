import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0674: preschool education "isključivo" in preschool institutions (TK Zakon o predškolskom odgoju i obrazovanju čl. 19 st. 1) vs the integral development programme also in homes for children without parental care (čl. 37 st. 3): settled by *lex specialis*

Rejected in MH-736.

Закон о предшколском одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25,
18/25):
* čl. 19 st. 1 (as 5/22 čl. 2 replaced it): 'Predškolski odgoj i naobrazba realizira se isključivo u javnim i privatnim
  predškolskim ustanovama.'
* čl. 37 st. 1: 'Цјеловити развојни програм предшколског одгоја и образовања утврђује обим и садржај одгојно-образовног
  рада …'; st. 3: 'Цјеловити развојни програм обавезно се остварује у предшколској установи, у установи за дјецу без
  родитељског старања или у другим одгојно-образовним установама у којима се ради са дјецом предшколске доби.'
* čl. 2 st. 3 (inserted by 5/25 čl. 1): a gathering of more than two preschool children with stay, food and organised
  activities 'smatra se predškolskim odgojem i naobrazbom u smislu ovog zakona i realizira se u predškolskim ustanovama'.

Modelling choices.
* `Reading.performer`: čl. 37 st. 3 names who carries the programme out, so the home may do it itself. This is the reading
  the candidate needs. `Reading.place`: it names where a preschool institution may deliver it (čl. 36 st. 1 and 4 and the
  title of chapter V, 'Програми предшколских установа', treat the programmes as those of preschool institutions).
* The integral programme is one of the eight programmes of preschool education (čl. 36 st. 1), so čl. 37 st. 3 governs
  a part of what čl. 19 st. 1 governs.
* Both stand in one act, amendments included, so *lex posterior* does not order them (`docs/method/formalizing.md`), and
  'isključivo' names no other provision over which čl. 19 would prevail. The law that wrote 'isključivo', 5/22, also
  amended čl. 37 (its čl. 4 replaced st. 2 item b) and left st. 3 as it was.
* čl. 2 st. 3 is a definition ('smatra se'): it says what counts as preschool education. Its last words repeat for what it
  so defines the place rule of čl. 19 st. 1, and are read here as that rule, not as another one.
-/

namespace BihLaw.Findings.Bih0674

/-- What is carried out with the children. -/
inductive Programme where
  /-- the integral development programme (čl. 36 st. 1 item a, čl. 37) -/
  | integral
  /-- any other preschool education: the other programmes of čl. 36 st. 1, or a gathering of čl. 2 st. 3 -/
  | other
  deriving Repr, DecidableEq

/-- Preschool education carried out in the canton. -/
structure Activity where
  programme : Programme
  deriving Repr

inductive Body where
  /-- a public or private preschool institution -/
  | preschool
  /-- an institution for children without parental care -/
  | childrensHome
  /-- another educational institution working with preschool children -/
  | otherEducational
  /-- anyone else -/
  | anyoneElse
  deriving Repr, DecidableEq

/-- Who carries the activity out, and on whose premises. -/
structure Conduct where
  performer : Body
  premises : Body
  deriving Repr

inductive Reading where
  | performer
  | place
  deriving Repr, DecidableEq

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25",
    article := article }

/-- čl. 19 st. 1. Conditions encoded: any preschool education (the whole situation type). Compliant: a preschool
institution carries it out. -/
def exclusive : Norm Activity Conduct :=
  { source := tkSource "čl. 19 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ c => c.performer = .preschool }

/-- čl. 37 st. 3. Conditions encoded: the integral development programme. Allowed: on the performer reading, any of the
three kinds of institution carries it out; on the place reading, a preschool institution does, on the premises of any of
the three. -/
def integralProgramme (r : Reading) : Norm Activity Conduct :=
  { source := tkSource "čl. 37 st. 3"
    scope := fun a => a.programme = .integral
    deontic := .permission fun _ c =>
      match r with
      | .performer => c.performer ≠ .anyoneElse
      | .place => c.performer = .preschool ∧ c.premises ≠ .anyoneElse }

/-- On the performer reading the texts do collide: a home for children without parental care carries out the integral
programme itself for the children it houses. -/
theorem collide : Collide (integralProgramme .performer) exclusive { programme := .integral } :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    { performer := .childrensHome, premises := .childrensHome }, fun h => Body.noConfusion h,
    fun h => Body.noConfusion h⟩

/-- čl. 37 st. 3 is strictly narrower: one programme, against all preschool education. -/
theorem more_specific (r : Reading) : MoreSpecific (integralProgramme r) exclusive :=
  ⟨fun _ _ => trivial, { programme := .other }, trivial, fun h => Programme.noConfusion h⟩

/-- *Lex specialis* settles the collision for čl. 37 st. 3: one act, no clause on priority. -/
theorem settled : Settled (integralProgramme .performer) exclusive :=
  settled_specialis_within_act rfl rfl rfl (more_specific .performer) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict (integralProgramme .performer) exclusive :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled) h

/-- On the place reading nothing collides at all. -/
theorem place_no_collision (a : Activity) : ¬ Collide (integralProgramme .place) exclusive a :=
  fun ⟨_, _, _, h, hn⟩ => hn h.1

end BihLaw.Findings.Bih0674
