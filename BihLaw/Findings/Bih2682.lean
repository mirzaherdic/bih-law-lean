import BihLaw.Findings.Bih2674

/-!
# BIH-2682: School worker in Zeničko-dobojski kanton prosecuted for a listed offence punishable by up to five years: must be suspended while the criminal proceedings run (Zakon o osnovnoj školi čl. 77 st. 1, Zakon o srednjoj školi čl. 121 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1951, on the model of BIH-2146. Cantonal acts: Zakon o osnovnoj školi (Službene novine Zeničko-dobojskog kantona 3/18); Zakon o srednjoj školi (Službene novine Zeničko-dobojskog kantona 9/17). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP",
Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* Zakon o osnovnoj školi čl. 77 st. 1: 'Radnik škole privremeno se suspenduje sa poslova i radnih zadataka koje vrši ako je protiv njega pokrenut krivični postupak za djela iz člana 76. stav (1) ovog
  zakona, do okončanja krivičnog postupka.' Zakon o srednjoj školi čl. 121 st. 1: the same, 'iz člana 120. stav (1)'.
* čl. 76 st. 1 and čl. 120 st. 1: unfit is 'radnik škole koji je pravosnažnom presudom osuđen na kaznu zatvora za krivično djelo … protiv života i tijela, …'.
* St. 2 of both articles: 'Radnik škole može se privremeno suspendovati ako postoje osnovi sumnje da je učinio krivično djelo iz člana 76. stav (1) ovog zakona, ili je protiv njega pokrenut disciplinski
  postupak za težu povredu radne dužnosti, do okončanja istražnog, odnosno disciplenskog postupka.'
* St. 4 and 5: the pay during the suspension follows the regulations; the difference to the full pay is returned after an acquittal, a discontinuance or a rejected charge.

**Is the measure a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146, 2147 and 2148: it follows from the state of the proceedings alone, without weighing the interest of the
school. On the reading **not** taken, a measure of the employer outside čl. 19, nothing collides (`Bih2674.no_conflict_if_employer_measure`, for every cantonal norm).
The condition even uses the words of čl. 19 ('pokrenut krivični postupak').

**The offences.** 'Djela iz člana 76. stav (1)' is read as the kinds of offence listed there, not as the final prison sentence: with a final sentence the proceedings would be over and the suspension 'do okončanja
krivičnog postupka' would have no case. The witness's offence is one against life and body, so the open end of the list ('kao i drugih krivičnih djela koji zbog svoje prirode …') is not needed.

**The suspension on suspicion (st. 2)** lasts 'do okončanja istražnog … postupka'. The investigation ends before the indictment is filed (ZKP čl. 240 st. 1, čl. 241 st. 1), so once the indictment is confirmed
this ground is spent and cannot carry the suspension that st. 1 orders. Until then it counts here as another ground, in favour of no conflict (`no_collision_during_investigation`).

**When the suspension begins** (cross-check, MH-2363). St. 1 names no day and does not say 'odmah'. Čl. 19 is written for rules of just this kind and gives the day, so st. 1 can also be read with it:
suspended, but from the convicting judgment. Then nothing collides (`Bih2682CrossCheck.no_collision_if_zkp_sets_the_day`). `conflict` rests on the other reading, that st. 1 applies from the start of the proceedings.

**Other grounds.** Disciplinary proceedings for a grave breach of duty (st. 2). A suspension on them honours both laws (`Bih2674.no_collision_with_other_ground`), so the witness has none.

**Shared parts.** The person, the measure, the norm of ZKP čl. 19 (quoted there), its exception for detention and court bans, the lemmas and the controls on heavier offences and on detention
are in `BihLaw/Findings/Bih2674.lean`.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2682

open BihLaw Bih2674

def primary (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18", article }

def secondary (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/17", article }

/-- Čl. 77 st. 1, čl. 121 st. 1 (quoted above). Conditions: a worker of the school (every `Person`); criminal proceedings are started and still run
('do okončanja krivičnog postupka'); for an offence of the list. -/
def Prosecuted (s : Person) : Prop := s.started = true ∧ s.listedOffence = true

/-- St. 2 of both articles: disciplinary proceedings (`otherGround`), or suspicion of an offence of the list while the investigation is not completed. -/
def Ground (s : Person) : Prop :=
  s.otherGround = true ∨ (s.suspected = true ∧ s.listedOffence = true ∧ s.investigationClosed = false)

theorem no_ground (p : Post) : ¬ Ground (injury p) :=
  fun h => h.elim Bool.false_ne_true fun h => Bool.false_ne_true h.2.2.symm

/-- The witness in words: the indictment of a teacher of a primary school in the canton for a grave bodily injury, punishable by six months to five years, is confirmed. There is no detention, no ban by the court,
no judgment and no disciplinary proceedings. The teacher is to be suspended until the proceedings end; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (order (primary "čl. 77 st. 1") Prosecuted Ground) (notBefore True True) :=
  ⟨injury .worker, collision ⟨rfl, rfl⟩ rfl rfl rfl (no_ground _), unsettled rfl _ _ True True⟩

/-- The same in a secondary school. -/
theorem conflict_secondary : GenuineConflict (order (secondary "čl. 121 st. 1") Prosecuted Ground) (notBefore True True) :=
  ⟨injury .worker, collision ⟨rfl, rfl⟩ rfl rfl rfl (no_ground _), unsettled rfl _ _ True True⟩

/-- While the investigation runs, a suspension on suspicion (st. 2) is counted as honouring both laws. -/
theorem no_collision_during_investigation (src : Source) (s : Person) (hs : s.suspected = true) (hl : s.listedOffence = true)
    (hi : s.investigationClosed = false) : ¬ Collide (order src Prosecuted Ground) (notBefore True True) s :=
  no_collision_with_other_ground src _ _ s (Or.inr ⟨hs, hl, hi⟩)

end BihLaw.Findings.Bih2682
