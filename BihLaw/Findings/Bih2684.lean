import BihLaw.Findings.Bih2674

/-!
# BIH-2684: School employee in Županija Zapadnohercegovačka charged with a listed offence punishable by up to five years: the school board decides on suspension when the indictment is filed (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 77 st. 10, u srednjoj školi čl. 86 st. 10) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1951, on the model of BIH-2146. Cantonal acts: Zakon o odgoju i obrazovanju u osnovnoj školi (Narodne novine Županije Zapadnohercegovačke 20/17, 11/24); Zakon o odgoju i obrazovanju u srednjoj školi (Narodne novine Županije Zapadnohercegovačke 20/17, 11/24). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP",
Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 77 st. 10 (primary school) and čl. 86 st. 10 (secondary school): 'Ukoliko protiv zaposlenika škole bude podignuta optužnica za kaznena djela protiv života i tijela, kaznena djela protiv spolne slobode i
  ćudoređa i kaznena djela protiv zdravlja ljudi i imovine iz Kaznenog zakona Federacije BiH (…) školski odbor donosi odluku o suspenziji zaposlenika.'
* St. 11 of both articles: 'Za vrijeme suspenzije zaposlenik prima 80% svoje plaće do donošenja pravomoćne presude.'
* St. 9 of both articles: 'Školski odbor je dužan donijeti odluku o prestanku radnog odnosa' after a final conviction for the same offences.

**Is the measure a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146, 2147 and 2148: it follows from the state of the proceedings alone, without weighing the interest of the
school. On the reading **not** taken, a measure of the employer outside čl. 19, nothing collides (`Bih2674.no_conflict_if_employer_measure`, for every cantonal norm).

**'Donosi odluku o suspenziji'** is read as a duty (`isDuty`): the condition is stated in full, nothing speaks of an assessment, and st. 11 takes the suspension for granted from an indictment to the final judgment.
Against it: the paragraph before says 'dužan je donijeti', and this one does not. If the board may also decide not to suspend, it can wait for the judgment and honour both laws
(`no_collision_if_board_may_wait`).

**'Podignuta'** is filed, not confirmed. The witness's indictment is filed and confirmed. For the listed offences punishable by more than five years the pair collides too, between the filing and the confirmation
(`collision_heavier_before_confirmation`).

**Other grounds.** A positive test for psychoactive substances (čl. 85 st. 7, čl. 94 st. 7). A suspension on it honours both laws (`Bih2674.no_collision_with_other_ground`), so the witness has none.

**Shared parts.** The person, the measure, the norm of ZKP čl. 19 (quoted there), its exception for detention and court bans, the lemmas and the controls on heavier offences and on detention
are in `BihLaw/Findings/Bih2674.lean`.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2684

open BihLaw Bih2674

def primary (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u osnovnoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article }

def secondary (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u srednjoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article }

/-- Čl. 77 st. 10, čl. 86 st. 10 (quoted above). Conditions: an employee of the school (every `Person`); an indictment is filed; for an offence of the listed groups. -/
def Charged (s : Person) : Prop := s.indictmentFiled = true ∧ s.listedOffence = true

/-- The witness in words: an indictment of a teacher of a primary school in the canton for a grave bodily injury, punishable by six months to five years, is filed and confirmed. There is no detention, no ban by the
court, no judgment and no other ground of suspension. The school board decides on the suspension; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (order (primary "čl. 77 st. 10") Charged Other) (notBefore True True) :=
  ⟨injury .worker, collision ⟨rfl, rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The same in a secondary school. -/
theorem conflict_secondary : GenuineConflict (order (secondary "čl. 86 st. 10") Charged Other) (notBefore True True) :=
  ⟨injury .worker, collision ⟨rfl, rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- A heavier offence of the list, between the filing and the confirmation of the indictment: the first sentence of čl. 19 is broken. -/
theorem collision_heavier_before_confirmation (s : Person) (hs : Charged s) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hg : ¬ Other s) :
    Collide (order (primary "čl. 77 st. 10") Charged Other) (notBefore True True) s :=
  collision hs (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hg

/-- The paragraph with its reading as a parameter: the suspension is due only if 'donosi odluku' is a duty (`isDuty`). -/
def boardDecides (isDuty : Prop) (src : Source) : Norm Person Decision :=
  { source := src, scope := Charged, deontic := .duty fun s d => isDuty → Taken Other s d }

/-- The reading not taken: the board is free to decide whether to suspend. By not suspending it honours both laws. -/
theorem no_collision_if_board_may_wait (src : Source) (s : Person) : ¬ Collide (boardDecides False src) (notBefore True True) s :=
  fun ⟨_, _, hc⟩ => hc .noMeasure ⟨fun h => h.elim, fun e => Decision.noConfusion e⟩

end BihLaw.Findings.Bih2684
