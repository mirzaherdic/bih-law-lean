import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0188 (rejected): wartime defence injuries deemed injuries at work (FBiH ZPIO čl. 49 st. 1 tač. c, 19/22) vs no injury at work where caused solely by a third person or by force majeure (čl. 49 st. 2 tač. c and d)

Zakon o penzijskom i invalidskom osiguranju (FBiH; Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25,
6/26; not an official consolidated text, the corpus's consolidation). Čl. 49 st. 1 tač. c as inserted by 19/22 čl. 3;
čl. 49 st. 1 tač. a and b, st. 2 and st. 3, čl. 17 and čl. 36 as in 13/18. Formalized in MH-464.

The norms. Čl. 49 (heading '(Povreda na radu)') st. 1 tač. c: 'povredom na radu, u smislu ovog zakona, smatra se i
povreda lica iz člana 36. ovog zakona, odnosno lica iz člana 17. tačka h) ovog zakona, zadobijena u pripremama za
odbranu, odnosno u odbrani BiH u periodu od 18. septembra 1991. godine do 23. decembra 1995. godine.' St. 2: 'Povredom
na radu u smislu ovog zakona, ne smatra se povreda na radu ukoliko je prouzrokovana: … c) isključivom odgovornosti
trećeg lica, d) zbog više sile, …'. St. 3: 'U slučaju spora iz stava (2) ovog člana teret dokazivanja je na
poslodavcu.'

Read literally, st. 2 reaches every injury at work, the deemed ones of st. 1 tač. c included. If the insurer
determines that a shell wound from enemy fire was caused 'isključivom odgovornosti trećeg lica' (or war 'viša sila'),
the wound is and is not an injury at work (`literal_collides`, on that determination).

Why the candidate is rejected. The act itself reads st. 2 as qualifying the injuries at work of st. 1 tač. a and b,
which arise from work, and not the deeming of tač. c:

* St. 2 speaks of work throughout: tač. a of the insured 'koji je obavljao radne obaveze, kao i na redovnom putu od
  stana do mjesta rada i obratno' (the two cases of st. 1 tač. a and b), tač. e of 'aktivnosti koje nisu u vezi s
  obavljanjem radnih aktivnosti', tač. f of the 'radno-pravnom aktivnosti', tač. g of protective equipment and the rules
  on safety at work; st. 3 puts the burden of proof in a dispute under st. 2 on the employer. Tač. c of st. 1 has no
  work, no employer and no workplace: its only conditions are the person (čl. 36, čl. 17 tač. h), the defence of BiH
  and the period 1991 to 1995.
* St. 2 was written in 13/18, when st. 1 had only tač. a and b. 19/22 added tač. c as a deeming of its own, with its
  own 'u smislu ovog zakona, smatra se i', and did not touch st. 2.
* Applied to tač. c, st. 2 would empty it: tač. e alone would take out every defence injury of a person whose defence
  was not his work (a mobilised soldier: čl. 36 counts the defence as poseban staž, not as work), and tač. c and d
  every wound from enemy action or war. The injuries tač. c names, 'zadobijena … u odbrani BiH', are wounds of war.
* The act does not apply 'viša sila' to the risk an insured activity faces: čl. 17 tač. a insures persons 'za vrijeme
  učešća u akciji spašavanja ili odbrane od elementarnih nepogoda (požar, poplava, zemljotres i druge nepogode
  prouzrokovane višom silom)' against injury at work. An injury in such a rescue is caused by the very force the
  rescuer faces; read literally, st. 2 tač. d would empty čl. 17 tač. a in the same way.

Read so (`Reading.workInjuries`), st. 2 takes out injuries counted under st. 1 tač. a and b, and an injury that tač. c
deems an injury at work stays one, whatever the insurer determines about its cause: the two provisions never collide
(`compatible`, `no_genuine`). For a police officer wounded on duty in 1993, an injury both under tač. a and tač. c,
st. 2 may remove the tač. a ground, but tač. c still counts it.

Modelling choices.
* Situation: an injury of an insured person, whether it falls under st. 1 tač. a or b (an injury from work or on the
  way to it), whether it falls under st. 1 tač. c (a person of čl. 36 or čl. 17 tač. h, injured in the preparations for
  or the defence of BiH, 18 September 1991 to 23 December 1995). The open terms of st. 2 tač. c and d are `OpenTerm`s,
  decided by the insurer under court review; the other points of st. 2 are left out, for both readings alike.
* Conduct: whether the insurer treats the injury as an injury at work (for the allowance of čl. 67 st. 2, the
  invalidity pension of čl. 58 st. 1 tač. a, and its amount under čl. 62).
-/

namespace BihLaw.Findings.Bih0188

/-- An injury of an insured person, on which the insurer decides. -/
structure Injury where
  /-- It falls under čl. 49 st. 1 tač. a or b: caused in connection with the work that is the basis of insurance, or
  on the regular way between home and work. -/
  fromWork : Bool
  /-- It falls under čl. 49 st. 1 tač. c: an injury of a person of čl. 36 (or čl. 17 tač. h) sustained in the
  preparations for the defence or in the defence of BiH between 18 September 1991 and 23 December 1995. -/
  defenceInjury : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article }

/-- čl. 49 st. 2 tač. c: "isključivom odgovornosti trećeg lica". -/
def thirdParty : OpenTerm Injury :=
  { term := "isključivom odgovornosti trećeg lica"
    source := src "čl. 49 st. 2 tač. c"
    decidedBy := "the Federal Institute for Pension and Disability Insurance deciding on the right, under court review"
    why := "the act does not define whose 'odgovornost' counts or when a third person's is exclusive; whether enemy fire is one is a judgement on the facts" }

/-- čl. 49 st. 2 tač. d: "zbog više sile". -/
def forceMajeure : OpenTerm Injury :=
  { term := "zbog više sile"
    source := src "čl. 49 st. 2 tač. d"
    decidedBy := "the Federal Institute for Pension and Disability Insurance deciding on the right, under court review"
    why := "the act does not define 'viša sila' (čl. 17 tač. a uses it for natural disasters); whether war is one is a judgement" }

/-- How st. 2 is read: as reaching every injury at work, or as qualifying those of st. 1 tač. a and b. -/
inductive Reading where
  /-- St. 2 on its words alone: every injury at work in the sense of the act, the deemed ones of tač. c included. -/
  | literal
  /-- St. 2 takes out injuries counted under st. 1 tač. a and b; an injury tač. c deems stays an injury at work. -/
  | workInjuries
  deriving Repr, DecidableEq

/-- čl. 49 st. 1 tač. c (19/22): "povredom na radu, u smislu ovog zakona, smatra se i povreda lica iz člana 36. ovog
zakona, odnosno lica iz člana 17. tačka h) ovog zakona, zadobijena u pripremama za odbranu, odnosno u odbrani BiH u
periodu od 18. septembra 1991. godine do 23. decembra 1995. godine."

Conditions encoded: the person, the defence and the period (`defenceInjury`). Compliant: the injury is treated as an
injury at work. -/
def deemed : Norm Injury Bool :=
  { source := src "čl. 49 st. 1 tač. c"
    enacted := 20180301
    scope := fun i => i.defenceInjury = true
    deontic := .duty fun _ atWork => atWork = true }

/-- čl. 49 st. 2: "Povredom na radu u smislu ovog zakona, ne smatra se povreda na radu ukoliko je prouzrokovana: …
c) isključivom odgovornosti trećeg lica, d) zbog više sile, …"

Conditions encoded: an injury that would be an injury at work (under st. 1 tač. a or b, or, on the literal reading,
tač. c); caused solely by a third person or by force majeure (open terms). On the reading `workInjuries`, an injury
tač. c deems stays outside. Compliant: the injury is not treated as an injury at work. -/
def excluded (r : Reading) : Norm Injury Bool :=
  { source := src "čl. 49 st. 2 tač. c, d"
    enacted := 20180301
    scope := fun i =>
      (match r with
        | .literal => i.fromWork = true ∨ i.defenceInjury = true
        | .workInjuries => i.fromWork = true ∧ i.defenceInjury = false) ∧
      (thirdParty.Holds i ∨ forceMajeure.Holds i)
    deontic := .duty fun _ atWork => atWork = false }

/-- The candidate's witness: a mobilised member of the Armija RBiH, wounded by an enemy shell on the front line in
1993; defence was not his work. -/
def witness : Injury := { fromWork := false, defenceInjury := true }

/-- Read literally, st. 2 collides with st. 1 tač. c on the witness, if the insurer determines that the enemy's fire
was the exclusive responsibility of a third person. -/
theorem literal_collides (h : Determined [thirdParty] witness) :
    Collide deemed (excluded .literal) witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨.inr rfl, .inl (h thirdParty (List.mem_singleton.2 rfl))⟩,
    fun atWork ⟨h₁, h₂⟩ => by
      have h₁' : atWork = true := h₁
      have h₂' : atWork = false := h₂
      rw [h₁'] at h₂'; exact Bool.noConfusion h₂'⟩

/-- On the act's reading, st. 2 never governs an injury tač. c deems, whatever the insurer determines about its cause:
the two provisions never collide. -/
theorem compatible (i : Injury) : ¬ Collide deemed (excluded .workInjuries) i := by
  intro ⟨⟨hd, _⟩, ⟨⟨⟨_, hnd⟩, _⟩, _⟩, _⟩
  have hd' : i.defenceInjury = true := hd
  rw [hd'] at hnd; exact Bool.noConfusion hnd

/-- So, on the act's reading, there is no genuine conflict in any situation. -/
theorem no_genuine (i : Injury) : ¬ GenuineConflictAt deemed (excluded .workInjuries) i :=
  fun h => compatible i h.1

end BihLaw.Findings.Bih0188
