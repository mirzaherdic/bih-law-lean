import BihLaw.Findings.Bih1774

/-!
# BIH-1775: ban on the work of a preschool institution 'do otklanjanja nedostataka' (Posavina, Zakon o predškolskom odgoju i obrazovanju čl. 87 st. 3) vs a ban on a legal person's activity of at most six months (FBiH Zakon o prekršajima čl. 32 st. 4)

Formalized in MH-1285, with its twin BIH-1774, whose module holds the federal limit (čl. 32 st. 4 with 12 st. 2, 28, 29 and 113 st. 2, quoted
there), the situation type, the general theorems, the modelling choices, the priority question and the readings not taken (the limit read into
the cantonal words; the ban as an additional kind of measure; the six months for the other restrictions only).

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj, Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26
(amendments applied in `corpus/`; none touches čl. 87), in force 12. 12. 2008.
* čl. 87 st. 1: 'Ako predškolska ustanova započne s obavljanjem djelatnosti predškolskog odgoja prije nego što dobije odobrenje za početak rada, ili
  ukoliko nastavi s radom nakon što se utvrdi da je prestala ispunjavati uvjete potrebne za rad, kaznit će se za prekršaj …'
* čl. 87 st. 3: 'Za prekršaj propisan ovim člankom uz novčanu kaznu može se izreći i određena zaštitna mjera zabrane rada predškolskoj ustanovi do
  otklanjanja nedostataka.'
* čl. 2 st. 3: 'Predškolske ustanove su javne ustanove …'; čl. 21 st. 1: work begins only after the entry in the court register of institutions, by
  which an institution becomes a legal person (Uredba sa zakonskom snagom o ustanovama čl. 1 st. 2, 46 st. 3).
The inspector's and the Ministry's own bans (čl. 22, 84 st. 2) are administrative acts, not this measure.
-/

namespace BihLaw.Findings.Bih1775

open BihLaw Bih1774

def cantonalSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26", article := "čl. 87 st. 3" }

/-- Posavina, čl. 87 st. 3 (quoted above). Conditions: a preschool institution, one of the two offences of st. 1, a fine. Allowed: no ban, or a
ban until the defects are removed. -/
def cantonal : Norm Case Decision := openBan cantonalSource 20081212

/-- The witness in words: a preschool institution, a legal person, went on working after it was found to lack the required rooms; the court fines
it and bans its work until the defects are removed, and seven months later they are not. Čl. 87 st. 3 allows the ban to run on; ZP čl. 32
st. 4 allows at most six months. -/
theorem conflict : GenuineConflict cantonal limit :=
  genuine_of_canton "Posavski" rfl

end BihLaw.Findings.Bih1775
