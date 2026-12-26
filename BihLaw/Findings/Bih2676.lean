import BihLaw.Findings.Bih2674

/-!
# BIH-2676: School worker or office holder in Kanton Sarajevo charged with an offence punishable by six months to five years: must be suspended from teaching when the indictment is confirmed (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 105 st. 3) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1951, on the model of BIH-2146. Cantonal acts: Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo (Službene novine Kantona Sarajevo 27/24). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP",
Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 105 st. 3: 'U slučaju kada je protiv lica iz stava (1) ovog člana potvrđena optužnica za krivična djela za koja se odredbama Krivičnog zakona Federacije Bosne i Hercegovine (…) može
  izreći kazna zatvora u trajanju od šest mjeseci i više, škola je obavezna donijeti odluku o suspenziji tih lica iz nastavnog procesa do okončanja krivičnog postupka.'
* čl. 105 st. 1: 'Nosioci funkcija u organima škole i radnici škole'.
* čl. 105 st. 2: the rulebook on work and the collective agreements regulate the procedure of the suspension.

**Is the measure a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146, 2147 and 2148: it follows from the state of the proceedings alone, without weighing the interest of the
school. On the reading **not** taken, a measure of the employer outside čl. 19, nothing collides (`Bih2674.no_conflict_if_employer_measure`, for every cantonal norm).

**What is limited.** The act takes away the teaching work and says nothing of the pay. Being kept from the work is read as a 'ograničenje određenih prava' (`isLimitation`); without it nothing
collides (`Bih2674.no_conflict_if_no_right_limited`). The witness is a teacher: what a suspension 'iz nastavnog procesa' means for other staff is unclear.

**'Može izreći kazna zatvora u trajanju od šest mjeseci i više'** is read as: the prescribed range reaches six months. On the reading that the lowest prescribed punishment is six months the
conflict stays (`conflict_if_lowest_punishment`).

**Other grounds.** Čl. 105 names none; the rulebook or a collective agreement (st. 2), or the rulebook on heads (čl. 109 st. 5), may. A suspension on such a ground honours both laws (`Bih2674.no_collision_with_other_ground`), so the witness has none.

**Shared parts.** The person, the measure, the norm of ZKP čl. 19 (quoted there), its exception for detention and court bans, the lemmas and the controls on heavier offences and on detention
are in `BihLaw/Findings/Bih2674.lean`.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2676

open BihLaw Bih2674

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- Čl. 105 st. 3 (quoted above). Conditions: a person of st. 1 (every `Person`); the indictment is confirmed; prison of six months or more can be imposed for the offence. -/
def Charged (s : Person) : Prop := s.indictmentConfirmed = true ∧ 6 ≤ s.maxPrisonMonths

/-- The witness in words: the indictment of a teacher in Kanton Sarajevo for a grave bodily injury, punishable by six months to five years, is confirmed. There is no detention, no ban by the court, no
judgment and no other ground of suspension. The school is obliged to suspend the teacher; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (order (ks "čl. 105 st. 3") Charged Other) (notBefore True True) :=
  ⟨injury .worker, collision ⟨rfl, by decide⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The other reading of the threshold: the lowest prescribed punishment is six months or more. -/
theorem conflict_if_lowest_punishment :
    GenuineConflict (order (ks "čl. 105 st. 3") (fun s => s.indictmentConfirmed = true ∧ 6 ≤ s.minPrisonMonths) Other) (notBefore True True) :=
  ⟨injury .worker, collision ⟨rfl, by decide⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

end BihLaw.Findings.Bih2676
