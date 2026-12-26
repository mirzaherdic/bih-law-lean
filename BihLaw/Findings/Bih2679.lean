import BihLaw.Findings.Bih2674

/-!
# BIH-2679: Acting head of a school or preschool institution in Tuzlanski kanton: must be dismissed as soon as an investigation is ordered or an indictment confirmed for a listed offence (Закон о основном одгоју и образовању čl. 115 st. 11, Закон о предшколском одгоју и образовању čl. 72a st. 11, Закон о средњем образовању и одгоју čl. 136 st. 11) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1951, on the model of BIH-2146. Cantonal acts: Закон о основном одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25); Закон о предшколском одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25); Закон о средњем образовању и одгоју (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP",
Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* Закон о основном одгоју и образовању čl. 115 st. 11: 'Ако је за неко од кривичних дјела из члана 87. став (1) овог закона потврђена оптужница или донесена наредба о спровођењу истраге против
  вршиоца дужности директора, школски одбор дужан је истог првог наредног дана разријешити са функције вршиоца дужности директора и на ту функцију именовати друго лице.'
* Закон о средњем образовању и одгоју čl. 136 st. 11: the same, 'из члана 105. став (1)', 'неодложно'.
* Закон о предшколском одгоју и образовању čl. 72a st. 11: the same for the offences 'iz stavka (1) ovog članka'; it adds 'određen pritvor'.
* čl. 87 st. 1 and čl. 105 st. 1: a person finally sentenced to prison for an offence against, among others, 'јавног реда и правног промета' is unfit for work with children.

**Is the measure a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146, 2147 and 2148: it follows from the state of the proceedings alone, without weighing the interest of the
school. On the reading **not** taken, a measure of the employer outside čl. 19, nothing collides (`Bih2674.no_conflict_if_employer_measure`, for every cantonal norm).
Here the measure is the dismissal from the post, which goes further than a suspension: no paragraph gives the post back after an acquittal.

**Is a right limited?** The acting head holds the post, with its rights and duties, until a head is appointed, at most for a fixed time. Losing it before then is read as a 'ograničenje određenih prava'
(`isLimitation`). It may be said that nobody has a right to an acting post; then nothing collides (`Bih2674.no_conflict_if_no_right_limited`).

**The offences.** 'Кривична дјела из члана 87. став (1)' is read as the kinds of offence listed there, not as the final sentence that paragraph also speaks of: with a final sentence
required, a rule for the day of an indictment or an investigation would have no case. Forging a document is an offence against public order and legal transactions (KZ chapter XXX) and is named in čl. 72a st. 1, so it is
a case of all three acts.

**The indictment and the investigation.** The witness of `conflict` has a confirmed indictment, so it does not depend on whether an investigation is already 'pokretanje krivičnog postupka'. The
duty also applies when only an investigation is ordered; that case collides too if it is (`conflict_on_investigation`).

**Other grounds.** An acting head may lose the post for another reason, first of all when a head is appointed. A dismissal on such a ground honours both laws (`Bih2674.no_collision_with_other_ground`), so the
witness has none. The acts give the board no power to dismiss an acting head at will.

**Shared parts.** The person, the measure, the norm of ZKP čl. 19 (quoted there), its exception for detention and court bans, the lemmas and the controls on heavier offences and on detention
are in `BihLaw/Findings/Bih2674.lean`.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2679

open BihLaw Bih2674

def primary (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25", article }

def preschool (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о предшколском одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25", article }

def secondary (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25", article }

/-- Čl. 115 st. 11, čl. 136 st. 11 (quoted above). Conditions: an acting head; an offence of the list; the indictment is confirmed or an investigation is ordered. -/
def ActingHead (s : Person) : Prop :=
  s.post = .actingHead ∧ s.listedOffence = true ∧ (s.indictmentConfirmed = true ∨ s.investigationOrdered = true)

/-- Čl. 72a st. 11 (quoted above). As `ActingHead`, or detention is ordered. -/
def ActingHeadPreschool (s : Person) : Prop :=
  s.post = .actingHead ∧ s.listedOffence = true ∧ (s.indictmentConfirmed = true ∨ s.detained = true ∨ s.investigationOrdered = true)

/-- The witness in words: the indictment of the acting head of a primary school in the canton for forging a document, punishable by a fine or up to three years, is confirmed. There is no detention, no ban by the
court, no judgment and no other ground of dismissal. The school board must dismiss the acting head the next day; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (order (primary "čl. 115 st. 11") ActingHead Other) (notBefore True True) :=
  ⟨forgery .actingHead, collision ⟨rfl, rfl, Or.inl rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The same in a preschool institution. -/
theorem conflict_preschool : GenuineConflict (order (preschool "čl. 72a st. 11") ActingHeadPreschool Other) (notBefore True True) :=
  ⟨forgery .actingHead, collision ⟨rfl, rfl, Or.inl rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The same in a secondary school. -/
theorem conflict_secondary : GenuineConflict (order (secondary "čl. 136 st. 11") ActingHead Other) (notBefore True True) :=
  ⟨forgery .actingHead, collision ⟨rfl, rfl, Or.inl rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- An investigation for forging a document is ordered; there is no indictment yet. -/
def investigated : Person :=
  { forgery .actingHead with investigationClosed := false, indictmentFiled := false, indictmentConfirmed := false }

/-- The dismissal already on the order for an investigation, on the reading that this is a consequence of 'pokretanje krivičnog postupka' too. -/
theorem conflict_on_investigation : GenuineConflict (order (primary "čl. 115 st. 11") ActingHead Other) (notBefore True True) :=
  ⟨investigated, collision ⟨rfl, rfl, Or.inr rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- On that reading an offence punishable by more than five years collides as well until the indictment is confirmed (čl. 19, first sentence). -/
theorem collision_heavier_before_indictment (s : Person) (hs : ActingHead s) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hg : ¬ Other s) :
    Collide (order (primary "čl. 115 st. 11") ActingHead Other) (notBefore True True) s :=
  collision hs (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hg

end BihLaw.Findings.Bih2679
