import BihLaw.Findings.Bih3306
import BihLaw.Findings.Bih3428

/-!
# BIH-3454: Candidate for director of the police administration, candidate for or member of the independent board or the public complaints board in Tuzlanski kanton charged with an offence punishable by up to five years: not eligible, and a member dismissed, once criminal proceedings run (Zakon o unutarnjim poslovima čl. 25 st. 1 tač. f, čl. 29 st. 1 tač. a, čl. 33 tač. f, čl. 59 st. 2, čl. 60 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2435. Cantonal act: Zakon o unutarnjim poslovima Tuzlanskog kantona (Službene novine Tuzlanskog kantona 4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18, 14/18). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 25 st. 1 tač. f: 'Član Nezavisnog odbora može biti svaka osoba koja: … da se protiv nje ne vodi krivični postupak;'
* čl. 29 st. 1 tač. a: 'Skupština Kantona će smijeniti člana Nezavisnog odbora, ako: a) prestane ispunjavati bilo koji od uvjeta na temelju kojih je imenovan za člana Nezavisnog odbora;'
* čl. 33 tač. f (the director): 'kandidat mora ispunjavati sljedeće uvjete: … da protiv njega nije pokrenut krivični postupak sukladno zakonima o krivičnom postupku u BiH;'
* čl. 59 st. 2: 'Članovi Odbora moraju ispunjavati uvjete predviđene člankom 25. stavak (1) točke b), c), d), e), f) i g) ovog zakona' (the complaints board); čl. 60 st. 1: the commission 'smjenjuje člana Odbora,
  ako taj član više ne ispunjava bilo koji od uvjeta predviđenih za imenovanje'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the witness person is in `BihLaw/Findings/Bih3302.lean`; the conditions, the
lemmas and the controls on this wording are in `BihLaw/Findings/Bih3428.lean`. The condition 'nije pokrenut' (`Started`) is in
`BihLaw/Findings/Bih3306.lean`.

**The director in office** is not claimed: the board or the minister may ('mogu') start the removal on this ground, and the Government decides (čl. 46, 47).

**No day is named** ('ne vodi' or 'nije pokrenut', without a stage), so čl. 19 may be read as giving the first day; then nothing collides (`Bih3428.no_collision_if_zkp_sets_the_day`). Not taken: see `Bih3428`. Čl. 33 tač. f names the criminal procedure
laws ('sukladno zakonima o krivičnom postupku'), which helps that reading there; the words belong to how the proceedings are started.

**Other grounds** honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3454

open BihLaw Bih3299 Bih3302 Bih3428

def tk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o unutarnjim poslovima Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18, 14/18", article }

/-- The witness in words: the indictment of a lawyer who applies for the independent board is confirmed for a grave bodily injury by negligence (KZ čl. 172 st. 5), punishable by up to three years. There is no detention,
no ban by the court, no judgment, and every other condition is met. The condition shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (tk "čl. 25 st. 1 tač. f") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same offence and stage for a police officer who applies for the post of director: proceedings are started. -/
theorem conflict_director : GenuineConflict (bar (tk "čl. 33 tač. f") Bih3306.Started) (notBefore .anyRight) := Bih3306.conflict_of rfl

/-- The same for a candidate for the public complaints board. -/
theorem conflict_complaints_board : GenuineConflict (bar (tk "čl. 59 st. 2") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same person, already a member of the independent board: the proceedings came after the appointment, the condition is no longer met, and the Assembly has to dismiss. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal : GenuineConflict (bar (tk "čl. 29 st. 1 tač. a") MemberRuns) (notBefore .anyRight) := conflict_member rfl trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_on_narrow_reading : GenuineConflict (bar (tk "čl. 29 st. 1 tač. a") MemberRuns) (notBefore .heldRight) := conflict_member rfl rfl

/-- The same person, already a member of the complaints board: the proceedings came after the appointment, the condition is no longer met, and the commission dismisses. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal_complaints_board : GenuineConflict (bar (tk "čl. 60 st. 1") MemberRuns) (notBefore .anyRight) := conflict_member rfl trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_complaints_board_on_narrow_reading : GenuineConflict (bar (tk "čl. 60 st. 1") MemberRuns) (notBefore .heldRight) := conflict_member rfl rfl

end BihLaw.Findings.Bih3454
