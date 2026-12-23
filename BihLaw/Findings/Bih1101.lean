import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1101: primary education compulsory from six to eighteen (HNK Zakon o osnovnom odgoju i obrazovanju čl. 5 st. 2) vs the obligation of a pupil who turns fifteen ends, as a rule, with the current school year (čl. 56 st. 2): settled for čl. 56 st. 2

Formalized in MH-926. Text: unofficial. No gazette page of the law was found; the two consolidations known (the Zavod za školstvo's,
in the corpus, and the one two schools post) have both provisions with the same content.

* čl. 5 st. 2: 'Osnovno obrazovanje i odgoj obvezno je za svu djecu od navršenih šest (6) do navršenih osamnaest (18) godina života.'
* čl. 56 st. 1: 'Učenik osnovne škole za vrijeme trajanja obveznog osnovnog školovanja ne može biti isključen …'
* čl. 56 st. 2: 'Učeniku koji navrši petnaest (15) godina života, u pravilu, prestaje obveza osnovnog školovanja istekom tekuće
  školske godine.'

Modelling choices.
* Situation: a person at the start of a school year. Conduct: she goes on with primary education, or stops.
* 'prestaje obveza' (čl. 56 st. 2) needs an obligation that could still run: the rule ends the one čl. 5 st. 2 imposes. The condition
  `Obliged` in its scope is that word, not a restriction made to keep the model small. `literal_unsettled` shows what the
  result rests on: with this condition dropped, čl. 56 st. 2 would also 'govern' persons over eighteen, for whom no
  obligation is left and nothing collides (`no_collision_adult`), and only those empty cases would stop *lex specialis*.
* 'u pravilu' is an open term: the law does not say which cases fall outside the rule. In those čl. 56 st. 2 does not govern and
  čl. 5 st. 2 applies up to eighteen (`no_collision_outside_rule`), so its upper limit is not left without effect.
-/

namespace BihLaw.Findings.Bih1101

/-- A person at the start of a school year. -/
structure Person where
  /-- Full years of age ('navršenih … godina života'). -/
  age : Nat
  /-- She has finished primary school. -/
  finished : Bool
  /-- She is a primary school pupil ('učenik'). -/
  pupil : Bool
  /-- The school year in which she turned fifteen has ended ('istekom tekuće školske godine'). -/
  yearEnded : Bool
  deriving Repr

inductive Conduct where
  | continues
  | stops
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22", article }

/-- The persons čl. 5 st. 2 obliges: from six to under eighteen, primary education not finished. -/
def Obliged (s : Person) : Prop := 6 ≤ s.age ∧ s.age < 18 ∧ s.finished = false

/-- 'u pravilu' in čl. 56 st. 2: the case is one for the rule, not one outside it. -/
def asARule : OpenTerm Person :=
  { term := "u pravilu"
    source := src "čl. 56 st. 2"
    decidedBy := "the school and the canton's education authorities, under court review"
    why := "the law gives no criteria for the cases in which the obligation does not end" }

/-- čl. 5 st. 2: 'Osnovno obrazovanje i odgoj obvezno je za svu djecu od navršenih šest (6) do navršenih osamnaest (18) godina
života.'

Conditions encoded: age from six to under eighteen; primary education not finished (what is finished cannot be continued).
Compliant: the child goes on with primary education. -/
def compulsory : Norm Person Conduct :=
  { source := src "čl. 5 st. 2"
    scope := Obliged
    deontic := .duty fun _ c => c = .continues }

/-- čl. 56 st. 2 without the condition that an obligation is still running: a primary school pupil, fifteen or older, the school year
of the fifteenth birthday over, and the case one for the rule ('u pravilu'). Allowed: to stop. -/
def endsLiteral : Norm Person Conduct :=
  { source := src "čl. 56 st. 2"
    scope := fun s => s.pupil = true ∧ 15 ≤ s.age ∧ s.yearEnded = true ∧ asARule.Holds s
    deontic := .permission fun _ c => c = .stops }

/-- čl. 56 st. 2: 'Učeniku koji navrši petnaest (15) godina života, u pravilu, prestaje obveza osnovnog školovanja istekom tekuće
školske godine.'

Conditions encoded: those of `endsLiteral`, and an obligation that could still run ('prestaje obveza'). -/
def ends : Norm Person Conduct :=
  { endsLiteral with scope := fun s => Obliged s ∧ endsLiteral.scope s }

/-- A pupil who repeated a grade, turned fifteen in February and finished the eighth grade in June. -/
def witness : Person := { age := 15, finished := false, pupil := true, yearEnded := true }

/-- Taken alone, the two do collide in the witness, if the case is one for the rule: čl. 56 st. 2 lets her stop, čl. 5 st. 2 does not. -/
theorem collide (h : asARule.Holds witness) : Collide ends compulsory witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by decide, rfl⟩, rfl, by decide, rfl, h⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl⟩,
    ⟨.stops, rfl, Conduct.noConfusion⟩⟩

/-- The rejection: čl. 56 st. 2 is the special rule. Every case of it is one of čl. 5 st. 2, which also covers, for example, an
eight-year-old; one act, no clause on priority. -/
theorem settled : Settled ends compulsory :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1,
      ⟨{ age := 8, finished := false, pupil := true, yearEnded := false },
        ⟨by decide, by decide, rfl⟩, fun h => absurd h.2.2.1 (by decide)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict ends compulsory :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled) h

/-- Outside the rule of 'u pravilu' čl. 56 st. 2 does not govern: čl. 5 st. 2 alone applies. -/
theorem no_collision_outside_rule {s : Person} (h : ¬ asARule.Holds s) : ¬ Collide ends compulsory s :=
  fun hc => h hc.1.1.2.2.2.2

/-- From eighteen on nothing collides, also with the literal scope: čl. 5 st. 2 no longer applies. -/
theorem no_collision_adult {s : Person} (h : 18 ≤ s.age) : ¬ Collide endsLiteral compulsory s :=
  fun hc => Nat.not_lt.2 h hc.2.1.1.2.1

/-- What the result rests on: without 'prestaje obveza' as a condition, a nineteen-year-old pupil would fall under čl. 56 st. 2 and
not čl. 5 st. 2, and the special rule would no longer be strictly narrower. -/
theorem literal_unsettled
    (h : asARule.Holds { age := 19, finished := false, pupil := true, yearEnded := true }) :
    ¬ Settled endsLiteral compulsory ∧ ¬ Settled compulsory endsLiteral :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { age := 19, finished := false, pupil := true, yearEnded := true })
      ⟨rfl, by decide, rfl, h⟩ (fun ho => absurd ho.2.1 (by decide)))
    (not_moreSpecific_of (t := { age := 8, finished := false, pupil := true, yearEnded := false })
      ⟨by decide, by decide, rfl⟩ (fun hl => absurd hl.2.1 (by decide)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1101
