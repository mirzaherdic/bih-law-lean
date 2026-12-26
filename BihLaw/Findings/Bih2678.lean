import BihLaw.Findings.Bih2674

/-!
# BIH-2678: Worker or head of a school or preschool institution in Tuzlanski kanton charged with a listed offence punishable by up to five years: must be suspended when the indictment is confirmed (Закон о основном одгоју и образовању čl. 88 st. 1, čl. 115 st. 1, Закон о предшколском одгоју и образовању čl. 57b st. 1, čl. 72a st. 1, Закон о средњем образовању и одгоју čl. 106 st. 1, čl. 136 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1951, on the model of BIH-2146. Cantonal acts: Закон о основном одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25); Закон о предшколском одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25); Закон о средњем образовању и одгоју (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP",
Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* Закон о основном одгоју и образовању čl. 88 st. 1 (staff): 'U slučaju kada je protiv zaposlenika škole potvrđena optužnica za krivična djela podmićivanja i protiv službene i druge odgovorne
  dužnosti, krivična djela protiv spolne slobode i morala ili za druga krivična djela za koja se može izreći kazna zatvora veća od pet godina direktor škole obavezan je donijeti odluku o
  suspenziji tog zaposlenika, kao i za krivična djela … Krivotvorenje isprave i Posebni slučajevi krivotvorenja isprave, u kojim slučajevima je direktor škole dužan donijeti odluku o suspenziji
  zaposlenika bez obzira na visinu zaprijećene kazne.'
* čl. 115 st. 1 (head; the school board decides), Закон о средњем образовању и одгоју čl. 106 st. 1 and čl. 136 st. 1, Закон о предшколском одгоју и образовању čl. 57b st. 1 and čl. 72a st. 1:
  the same rule and the same list.
* St. 3 of each article: this suspension lasts until the criminal proceedings end finally. 70 % of the basic pay is left (st. 8 or st. 5).

**Is the measure a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146, 2147 and 2148: it follows from the state of the proceedings alone, without weighing the interest of the
school. On the reading **not** taken, a measure of the employer outside čl. 19, nothing collides (`Bih2674.no_conflict_if_employer_measure`, for every cantonal norm).

**The list.** The offences after 'kao i' are covered 'bez obzira na visinu zaprijećene kazne', so also where at most five years are prescribed. Forging a document is one of them.

**Other grounds.** (1) St. 2 of each article *allows* a suspension once an investigation is ordered, weighed 'u svakom konkretnom slučaju', for offences against humanity and international law,
health, life and body, or sexual freedom and morals. (2) St. 5 (staff) allows one during disciplinary proceedings for a grave breach of duty. Both count here as other grounds that honour čl. 19, in
favour of no conflict (`Bih2674.no_collision_with_other_ground`). The witness has neither: forging a document is an offence against public order and legal transactions (KZ chapter XXX), which st. 2 does not name.

**Shared parts.** The person, the measure, the norm of ZKP čl. 19 (quoted there), its exception for detention and court bans, the lemmas and the controls on heavier offences and on detention
are in `BihLaw/Findings/Bih2674.lean`.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2678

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

/-- The case of st. 1 of each article: the indictment is confirmed, for an offence named alone or by group (`listedOffence`), whatever its punishment, or for another one punishable by more than five years. -/
def Charged (s : Person) : Prop := s.indictmentConfirmed = true ∧ (s.listedOffence = true ∨ 60 < s.maxPrisonMonths)

/-- Čl. 88 st. 1, čl. 106 st. 1, čl. 57b st. 1. Conditions: an employee; the case `Charged`. -/
def Employee (s : Person) : Prop := s.post = .worker ∧ Charged s

/-- Čl. 115 st. 1, čl. 136 st. 1, čl. 72a st. 1. Conditions: the head; the case `Charged`. -/
def Head (s : Person) : Prop := s.post = .head ∧ Charged s

/-- The witness in words: the indictment of a teacher of a primary school in the canton for forging a document, punishable by a fine or up to three years, is confirmed. There is no detention, no ban by the
court, no judgment and no other ground of suspension. The head is obliged to suspend the teacher whatever the punishment; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (order (primary "čl. 88 st. 1") Employee Other) (notBefore True True) :=
  ⟨forgery .worker, collision ⟨rfl, rfl, Or.inl rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The head of a primary school, whom the school board must suspend. -/
theorem conflict_head : GenuineConflict (order (primary "čl. 115 st. 1") Head Other) (notBefore True True) :=
  ⟨forgery .head, collision ⟨rfl, rfl, Or.inl rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- An employee of a preschool institution. -/
theorem conflict_preschool : GenuineConflict (order (preschool "čl. 57b st. 1") Employee Other) (notBefore True True) :=
  ⟨forgery .worker, collision ⟨rfl, rfl, Or.inl rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The head of a preschool institution. -/
theorem conflict_preschool_head : GenuineConflict (order (preschool "čl. 72a st. 1") Head Other) (notBefore True True) :=
  ⟨forgery .head, collision ⟨rfl, rfl, Or.inl rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- An employee of a secondary school. -/
theorem conflict_secondary : GenuineConflict (order (secondary "čl. 106 st. 1") Employee Other) (notBefore True True) :=
  ⟨forgery .worker, collision ⟨rfl, rfl, Or.inl rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The head of a secondary school. -/
theorem conflict_secondary_head : GenuineConflict (order (secondary "čl. 136 st. 1") Head Other) (notBefore True True) :=
  ⟨forgery .head, collision ⟨rfl, rfl, Or.inl rfl⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

end BihLaw.Findings.Bih2678
