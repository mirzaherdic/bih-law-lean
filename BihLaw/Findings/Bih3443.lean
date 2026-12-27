import BihLaw.Findings.Bih3425

/-!
# BIH-3443: Candidate for head of a primary or secondary school in Bosansko-podrinjski kanton Goražde charged with an offence punishable by up to five years: may not be appointed once criminal proceedings run (Zakon o osnovnom odgoju i obrazovanju čl. 89 tač. a, Zakon o srednjem obrazovanju i odgoju čl. 136 tač. b) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2433. Cantonal acts: Закон о основном одгоју и образовању (Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25); Закон о средњем образовању и одгоју
(Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial
consolidation in `corpus/`.

* čl. 89 ('Сметње за именовање директора школе'): 'За директора школе не може бити именовано лице: а) против којег се води кривични поступак, …'
* čl. 136 tač. b: the same for secondary schools.

**Shared parts.** The person, the decision, ZKP čl. 19 and the decision that a bar on a post is a 'ograničenje određenih prava' are in `BihLaw/Findings/Bih3299.lean`; the running proceedings, the witness
and the reading that čl. 19 gives the first day (`Bih3425.no_collision_if_zkp_sets_the_day`, the weakest point: these provisions name no day) in `BihLaw/Findings/Bih3425.lean`. Here the bar is tied to one
act, the appointment, and to the state at that moment.

**Only candidates**: on the reading that čl. 19 covers only rights already held nothing collides (`Bih3425.no_conflict_on_narrow_reading`). An acting head (čl. 91, čl. 139) is not claimed.

**Other grounds** (the other points, the choice between candidates, the Government's consent) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none. Čl. 136 tač. a is about
convictions.
-/

namespace BihLaw.Findings.Bih3443

open BihLaw Bih3299 Bih3425

def primary : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25", article := "čl. 89 tač. a" }

def secondary : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25", article := "čl. 136 tač. b" }

/-- The witness in words: the indictment of a teacher who applies for the post of head of a primary school is confirmed for a light bodily injury, punishable by a fine or up to one year. There is no
detention, no ban by the court, no judgment, and the board would otherwise appoint the teacher. Tač. a forbids the appointment because of the proceedings; under ZKP čl. 19 such a consequence begins only
on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar primary RunningCandidate) (notBefore .anyRight) := conflict_of rfl

/-- The same for a secondary school. -/
theorem conflict_secondary : GenuineConflict (bar secondary RunningCandidate) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3443
