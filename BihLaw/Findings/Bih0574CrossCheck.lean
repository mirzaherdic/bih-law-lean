import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0574, cross-check (MH-631)

Second formalization, written without reading `BihLaw.Findings.Bih0574` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-631 and the text in
`corpus/canton-posavski/zakon-o-zdravstvenoj-zastiti/` (Narodne novine Županije Posavske 6/03 with 1/13, 13/19 and
7/26 applied by the project) and
`corpus/canton-posavski/pravilnik-o-pripravnickom-stazu-i-strucnom-ispitu-zdravstvenih-djelatnika-vise-i-srednje-strucne-spreme/`
(Narodne novine Županije Posavske 3/25).

**The texts.**

* Zakon čl. 77 st. 2: "Nakon obavljenog obveznog pripravničkog staža, zdravstveni djelatnici više i srednje stručne
  spreme polažu stručni ispit pred ispitnom komisijom Županijskog ministarstva zdravstva." So the law's
  "pripravnički staž" covers health workers of higher (viša) and secondary education, the class the Pravilnik governs.
* Zakon čl. 81 st. 2: "Pripravnički staž ili njegov dio može se obavljati i u obliku volontiranja, sukladno zakonu."
  The same article tells the whole internship ("staž") from a part of it ("njegov dio").
* Zakon čl. 81 st. 3: "Pripravnički staž obavlja se u zdravstvenim ustanovama."
* Zakon čl. 81 st. 5: "Dio pripravničkog staža zdravstveni djelatnici mogu obavljati kod zdravstvenog djelatnika
  visoke stručne spreme koji obavlja privatnu praksu, najmanje pet godina."
* Zakon čl. 5 st. 1 and čl. 2 st. 2 keep health institutions ("zdravstvene ustanove") apart from private practice
  ("zdravstveni djelatnici u privatnoj zdravstvenoj djelatnosti (u daljnjem tekstu: privatna praksa)"; "u okviru
  zdravstvenih ustanova i privatnih praksi"): a private practitioner is not a health institution.
* Pravilnik čl. 1: it governs "pripravničkog staža zdravstvenih djelatnika više i srednje stručne spreme (u daljnjem
  tekstu: zdravstveni djelatnici)"; čl. 2 st. 2: the internship lasts six months.
* Pravilnik čl. 6: "Pripravnički staž ili njegov dio, pripravnici mogu obavljati kod zdravstvenog djelatnika visoke
  stručne spreme koji obavlja privatnu praksu (u daljnjem tekstu:nositelj privatne prakse ) najmanje pet godina , a
  koji ispunjava uvjete iz članka 5. ovog Pravilnika."
* Pravilnik čl. 4 (for graduates of the higher schools, "Do rješavanja statusa viših škola") likewise names "kod
  nositelja privatne prakse" among the places of the whole six-month internship; it is not needed for the collision.

**Reading.** čl. 81 st. 3 and st. 5 are read together as one rule on where the internship is done: in health
institutions, of which a part ("Dio", as opposed to "staž ili njegov dio" in st. 2) may be done with a private
practitioner of higher education with at least five years of private practice. "najmanje pet godina" is read in
both texts as the length of the practitioner's private practice (the six-month internship cannot be meant). The
law's duty is met when some part of the six months is done in a health institution and any part done in private
practice is with such a practitioner. Pravilnik čl. 6 allows the whole six months with such a practitioner (who
also meets čl. 5). The practitioner's data are facts of the situation; the conduct is how many months are done in
private practice.

**The collision.** A nurse with secondary education does the whole six-month internship with a doctor of medicine
who has been in private practice for seven years and meets the conditions of Pravilnik čl. 5. Pravilnik čl. 6
allows it; čl. 81 st. 3 and 5 of the law require at least part of the internship in a health institution.

**Priority.** A law against its bylaw: specialis and posterior do not reach across ranks, neither text yields
(`unsettled_of_rank_ne`). The law prevails (superior), which decides but does not reconcile.
-/

namespace BihLaw.Findings.Bih0574CrossCheck

open BihLaw

/-- Level of professional education ("stručna sprema"). -/
inductive Education where
  | visoka
  | visa
  | srednja
  deriving Repr, DecidableEq

/-- An intern starting the internship, and the private practitioner available to take them. -/
structure Situation where
  /-- a health worker ("zdravstveni djelatnik") who is to do the internship (čl. 81, čl. 77) -/
  intern : Bool
  /-- the intern's education -/
  education : Education
  /-- the length of the internship in months (Pravilnik čl. 2 st. 2: six) -/
  months : Nat
  /-- the practitioner is a health worker of higher education ("visoke stručne spreme") in private practice -/
  practitionerHigherEd : Bool
  /-- the years the practitioner has been in private practice -/
  practitionerYears : Nat
  /-- the practitioner meets the conditions of Pravilnik čl. 5 -/
  practitionerMeetsCl5 : Bool
  deriving Repr, DecidableEq

/-- How the internship is done: the months done with the private practitioner; the rest in health institutions. -/
structure Conduct where
  privateMonths : Nat
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw,
    act := "Pravilnik o pripravničkom stažu i stručnom ispitu zdravstvenih djelatnika više i srednje stručne spreme",
    gazette := "Narodne novine Županije Posavske 3/25", article }

/-- Zakon čl. 81 st. 3 and 5. Conditions: a health worker doing the "pripravnički staž" (čl. 81 st. 1, čl. 77
st. 1-2: all levels of education). Duty: "Pripravnički staž obavlja se u zdravstvenim ustanovama"; only "Dio
pripravničkog staža" may be done "kod zdravstvenog djelatnika visoke stručne spreme koji obavlja privatnu praksu,
najmanje pet godina". -/
def lawPlace : Norm Situation Conduct :=
  { source := zakon "čl. 81 st. 3, st. 5"
    scope := fun s => s.intern = true
    deontic := .duty fun s c =>
      c.privateMonths < s.months ∧
        (0 < c.privateMonths → s.practitionerHigherEd = true ∧ 5 ≤ s.practitionerYears) }

/-- Pravilnik čl. 6. Conditions: an intern of higher (viša) or secondary education (čl. 1). Permission:
"Pripravnički staž ili njegov dio, pripravnici mogu obavljati kod zdravstvenog djelatnika visoke stručne spreme koji
obavlja privatnu praksu … najmanje pet godina, a koji ispunjava uvjete iz članka 5." -/
def bylawPlace : Norm Situation Conduct :=
  { source := pravilnik "čl. 6"
    scope := fun s => s.intern = true ∧ (s.education = .visa ∨ s.education = .srednja)
    deontic := .permission fun s c =>
      c.privateMonths ≤ s.months ∧
        (0 < c.privateMonths →
          s.practitionerHigherEd = true ∧ 5 ≤ s.practitionerYears ∧ s.practitionerMeetsCl5 = true) }

/-- The witness: a nurse with secondary education, a six-month internship, a practitioner of higher education in
private practice for seven years who meets Pravilnik čl. 5. -/
def witness : Situation :=
  { intern := true, education := .srednja, months := 6, practitionerHigherEd := true, practitionerYears := 7,
    practitionerMeetsCl5 := true }

/-- The whole internship in private practice. -/
def allPrivate : Conduct := ⟨6⟩

theorem collide : Collide bylawPlace lawPlace witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    allPrivate, ?_, ?_⟩
  · show allPrivate.privateMonths ≤ 6 ∧ (0 < allPrivate.privateMonths → true = true ∧ 5 ≤ 7 ∧ true = true)
    decide
  · show ¬ (allPrivate.privateMonths < 6 ∧ (0 < allPrivate.privateMonths → true = true ∧ 5 ≤ 7))
    decide

theorem unsettled : ¬ Settled bylawPlace lawPlace ∧ ¬ Settled lawPlace bylawPlace :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Control: a part of the internship (five of six months) with the same practitioner meets both texts. -/
theorem part_meets_both :
    (5 ≤ witness.months ∧ (0 < 5 → witness.practitionerHigherEd = true ∧ 5 ≤ witness.practitionerYears ∧
        witness.practitionerMeetsCl5 = true)) ∧
      (5 < witness.months ∧ (0 < 5 → witness.practitionerHigherEd = true ∧ 5 ≤ witness.practitionerYears)) := by
  decide

/-- A nurse with secondary education does the whole six-month internship with a doctor in private practice for
seven years who meets Pravilnik čl. 5: Pravilnik čl. 6 ("Pripravnički staž ili njegov dio") allows it, Zakon čl. 81
st. 3 and 5 allow only a part outside health institutions. A bylaw against its law; neither yields. -/
theorem conflict : GenuineConflict bylawPlace lawPlace :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0574CrossCheck
