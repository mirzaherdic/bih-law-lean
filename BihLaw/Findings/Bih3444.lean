import BihLaw.Findings.Bih3306
import BihLaw.Findings.Bih3428

/-!
# BIH-3444: Candidate for police commissioner, candidate for or member of the independent board or the public complaints board in Bosansko-podrinjski kanton Goražde charged with an offence punishable by up to five years: not eligible, and a member dismissed, once criminal proceedings run (Zakon o unutrašnjim poslovima čl. 26 tač. g, čl. 30 st. 1 tač. a, čl. 35 tač. f, čl. 58 st. 2, 3) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2435. Cantonal act: Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 6/15). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 26 tač. g: 'Član Nezavisnog odbora može biti svako lice koje: … da se protiv njega ne vodi krivični postupak,'
* čl. 30 st. 1 tač. a: 'Skupština smjenjuje člana Nezavisnog odbora ako: a) prestane ispunjavati bilo koji od uvjeta iz člana 26. ovog Zakona,'
* čl. 35 tač. f: 'Kandidat za policijskog komesara može biti lice koje ispunjava sljedeće uvjete: … da protiv njega nije pokrenut krivični postupak,'
* čl. 58 st. 2: 'Član Odbora mora ispunjavati uvjete propisane članom 26. stav (1) tačke a), c) ,d), e), f), g), h)' (the complaints board); st. 3: the Assembly 'razrješava člana Odbora ako utvrdi da taj član
  više ne ispunjava bilo koji od uvjeta'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the witness person is in `BihLaw/Findings/Bih3302.lean`; the conditions, the
lemmas and the controls on this wording are in `BihLaw/Findings/Bih3428.lean`. The condition 'nije pokrenut' (`Started`) is in
`BihLaw/Findings/Bih3306.lean`.

**The commissioner in office** is not claimed: čl. 45 does not name the condition as a ground for removal.

**No day is named** ('ne vodi' or 'nije pokrenut', without a stage), so čl. 19 may be read as giving the first day; then nothing collides (`Bih3428.no_collision_if_zkp_sets_the_day`). Not taken: see `Bih3428`.

**Other grounds** honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3444

open BihLaw Bih3299 Bih3302 Bih3428

def bpk (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/15", article }

/-- The witness in words: the indictment of a lawyer who applies for the independent board is confirmed for a grave bodily injury by negligence (KZ čl. 172 st. 5), punishable by up to three years. There is no detention,
no ban by the court, no judgment, and every other condition is met. The condition shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (bpk "čl. 26 tač. g") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same offence and stage for a police officer who applies for the post of police commissioner: proceedings are started. -/
theorem conflict_commissioner : GenuineConflict (bar (bpk "čl. 35 tač. f") Bih3306.Started) (notBefore .anyRight) := Bih3306.conflict_of rfl

/-- The same for a candidate for the public complaints board. -/
theorem conflict_complaints_board : GenuineConflict (bar (bpk "čl. 58 st. 2") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same person, already a member of the independent board: the proceedings came after the appointment, the condition is no longer met, and the Assembly dismisses. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal : GenuineConflict (bar (bpk "čl. 30 st. 1 tač. a") MemberRuns) (notBefore .anyRight) := conflict_member rfl trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_on_narrow_reading : GenuineConflict (bar (bpk "čl. 30 st. 1 tač. a") MemberRuns) (notBefore .heldRight) := conflict_member rfl rfl

/-- The same person, already a member of the complaints board: the proceedings came after the appointment, the condition is no longer met, and the Assembly dismisses. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal_complaints_board : GenuineConflict (bar (bpk "čl. 58 st. 3") MemberRuns) (notBefore .anyRight) := conflict_member rfl trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_complaints_board_on_narrow_reading : GenuineConflict (bar (bpk "čl. 58 st. 3") MemberRuns) (notBefore .heldRight) := conflict_member rfl rfl

end BihLaw.Findings.Bih3444
