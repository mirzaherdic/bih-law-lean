import BihLaw.Defects

/-!
# BIH-2169: no court admonition for military persons 'za krivična djela protiv oružanih snaga Federacije', a chapter that was deleted

FBiH Krivični zakon, čl. 61 st. 5: 'Sudska se opomena ne može izreći vojnim osobama za krivična djela protiv oružanih snaga Federacije.'

Chapter XXXIII of the special part, čl. 399 to 418, bore exactly that name: 'Krivična djela protiv oružanih snaga Federacije'. 42/10 deleted all its articles and left čl. 61
st. 5 as it was. An act is an offence only if a law lays it down (čl. 21), so no offence of the group is left.

**The reading.** 'Krivična djela protiv …' names a chapter: the general part refers to groups of offences by the headings of the chapters (čl. 13 st. 1 item a) even gives
the number beside the name, 'iz glave XV (Krivična djela protiv ustavnog poretka Federacije)'; also čl. 43a st. 4, 49 st. 2, 78a st. 1). On this reading offences laid
down in other laws, to which the general part also applies (čl. 14 st. 1), are not of the group.

**The other reading** takes any offence whose object is the armed forces (`byObject`). Then čl. 155 ('preda trupe neprijatelju'), in the chapter on the constitutional order,
might count and the rule would have a case (`live_by_object`). It would still forbid nothing: čl. 155 is punished by at least three or one to ten years, and an admonition
is open only up to one year, or three (čl. 61 st. 1 and 2).

An offence committed before 42/10 falls under the law of that time or a milder later one (čl. 5); the ban then applies, if at all, as part of the old law.
-/

namespace BihLaw.Findings.Bih2169

open BihLaw

/-- An offence. -/
inductive Offence where
  /-- laid down in article `n` of the special part of this law (an inserted article, such as čl. 210b, counts with its number) -/
  | code (n : Nat)
  /-- laid down in another law in the Federation (čl. 14 st. 1); `military` if its object is the armed forces of the Federation -/
  | otherLaw (military : Bool)
  deriving DecidableEq, Repr

/-- A person to be sentenced. -/
structure Case where
  /-- 'vojna osoba' (čl. 2 st. 4: a member of the Armed Forces of BiH) -/
  military : Bool
  offence : Offence
  deriving Repr

/-- Chapter XXXIII, 'Krivična djela protiv oružanih snaga Federacije': čl. 399 to 418. -/
def ofChapter : Offence → Prop
  | .code n => 399 ≤ n ∧ n ≤ 418
  | .otherLaw _ => False

/-- The reading not taken: offences whose object is the armed forces, wherever laid down. In this law čl. 155, taken widely. -/
def byObject : Offence → Prop
  | .code n => n = 155 ∨ (399 ≤ n ∧ n ≤ 418)
  | .otherLaw m => m = true

/-- čl. 21: an offence is an act 'koje je zakonom propisano kao krivično djelo'. The special part in 36/03 ran from čl. 149 to čl. 418. -/
def laidDownIn2003 : Offence → Prop
  | .code n => 149 ≤ n ∧ n ≤ 418
  | .otherLaw _ => True

/-- The special part since 42/10, which deleted čl. 399 to 418: no offence lies outside čl. 149 to 398. -/
def laidDown : Offence → Prop
  | .code n => 149 ≤ n ∧ n ≤ 398
  | .otherLaw _ => True

/-- The law of 36/03 as amended to 58/25 (amendments applied in `corpus/`, no official consolidated text). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article }

/-- čl. 61 st. 5 (quoted above), for the offences the law lays down (`law`) and the reading `group` of the words 'krivična djela protiv oružanih snaga Federacije'.

Conditions: a military person, an offence laid down by law (čl. 21), of that group. Conduct: whether a court admonition is imposed. -/
def ban (law group : Offence → Prop) : Norm Case Bool :=
  { source := src "čl. 61 st. 5", enacted := 20030801
    scope := fun s => s.military = true ∧ law s.offence ∧ group s.offence
    deontic := .duty fun _ admonished => admonished = false }

/-- No offence that the law lays down belongs to the deleted chapter. -/
theorem defect : DeadRule (ban laidDown ofChapter) := by
  intro ⟨_, o⟩ ⟨_, hl, hg⟩
  cases o with
  | code n =>
    have h1 : 149 ≤ n ∧ n ≤ 398 := hl
    have h2 : 399 ≤ n ∧ n ≤ 418 := hg
    omega
  | otherLaw m => exact hg

/-- Control: before 42/10 the rule lived, for instance for čl. 409 ('Neodazivanje pozivu i izbjegavanje vojne službe'). -/
theorem live_in_2003 : ¬ DeadRule (ban laidDownIn2003 ofChapter) :=
  not_deadRule_of_scope (s := ⟨true, .code 409⟩) ⟨rfl, ⟨by decide, by decide⟩, by decide, by decide⟩

/-- Control, the reading not taken: grouped by their object, offences remain (čl. 155). -/
theorem live_by_object : ¬ DeadRule (ban laidDown byObject) :=
  not_deadRule_of_scope (s := ⟨true, .code 155⟩) ⟨rfl, ⟨by decide, by decide⟩, Or.inl rfl⟩

end BihLaw.Findings.Bih2169
