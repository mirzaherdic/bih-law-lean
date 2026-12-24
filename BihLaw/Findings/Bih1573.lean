import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1573 (rejected): candidates for attorney in Zapadnohercegovački kanton: an alphabetical list with an opinion (Zakon o pravobraniteljstvu čl. 25 st. 4, 23) and the ranked list whose first candidate is appointed (ŽZH appointments law čl. 12 st. 1, 3)

Examined in MH-1085, by the reading of BIH-0810. "ZOP" is the law on the attorney's office, "ZIM" the canton's appointments law.

* ZOP čl. 25 st. 4: 'Prijave kandidata sa dokazima i podacima obrađuje nadležno tijelo iz članka 24. ovog Zakona, te utvrđuje listu
  kandidata abecednim redom, koju zajedno s mišljenjem o stručnim sposobnostima kandidata dostavlja ovlaštenom predlagatelju iz članka
  23. ovog Zakona na daljnju proceduru.' Čl. 24 st. 1–3: a public competition, which the Ministry or the mayor announces. Čl. 23: the
  Assembly appoints 'na prijedlog Vlade', the city or municipal council 'na prijedlog gradonačelnika odnosno općinskog načelnika'.
* ZIM čl. 12 st. 1: 'povjerenstvo za izbor će putem pisane preporuke predložiti rang-listu s najboljim kandidatima odgovornom javnom
  službeniku'; st. 3: the official will 'osigurati da se izvrši konačno imenovanje kandidata koji je prvi na rang-listi u skladu s
  postojećim zakonima, pravilima i propisima'. Čl. 17 st. 1: the ZIM does not change who is authorised to appoint.

**Why rejected.** The two laws ask for different papers by different bodies, and both can be made. The ZOP has the Ministry (or the mayor)
list the applicants alphabetically and give an opinion on their abilities; it forbids no ranking, does not say whom the proposer has to
propose and gives the proposer no express freedom to pass over the best. The ZIM has a commission rank the applicants and the first one
appointed, and forbids no alphabetical list. So the applications are listed and assessed as the ZOP says, the commission ranks them, the
proposer proposes the first-ranked and the Assembly or council appoints them (`no_collision`). The candidate's witness, a Government that
proposes the third-best, is something the ZOP does not require: a question of compliance with the ZIM.

`collide_if_free_choice` records the reading not taken, on which čl. 23 with čl. 25 st. 4 lets the proposer choose anyone on the list.
Even then the ZIM may give way: its čl. 9 st. 3 follows the law on which the body is founded where that law prescribes a 'poseban
postupak izbora'. The reach of that clause is open (BIH-0399), and the rejection does not use it. Nor does it decide whether an attorney's
office is a 'regulirano tijelo' (čl. 2 st. 1 tač. 1.5); if it is not, the ZIM asks nothing.

Modelling choices. Situation: a competition for attorney or deputy, with the applicants (numbers) in alphabetical order, and the one the
commission ranks first. The grounds on which ZIM čl. 12 st. 3 lets the official pass over the first-ranked are left out, which only
makes the norm stricter. Conduct: the papers made, who is proposed and who is appointed.
-/

namespace BihLaw.Findings.Bih1573

open BihLaw

structure Competition where
  /-- The applicants whose applications are complete, in alphabetical order. -/
  applicants : List Nat
  /-- The applicant the commission ranks first. -/
  best : Nat
  best_applied : best ∈ applicants

structure Conduct where
  /-- The list the Ministry or the mayor sends to the proposer. -/
  listSent : List Nat
  /-- The opinion on the candidates' professional abilities. -/
  opinion : Bool
  /-- The commission's ranked list was made. -/
  ranked : Bool
  proposed : Nat
  appointed : Nat

def zopSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19",
    article := "čl. 25 st. 4" }

def zimSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 21/12, 17/20",
    article := "čl. 12 st. 3" }

/-- ZOP čl. 25 st. 4 with čl. 23 (quoted above): the alphabetical list and the opinion are sent, the proposed person is on the list, and
only a proposed person is appointed. -/
def alphabetical : Norm Competition Conduct :=
  { source := zopSource
    enacted := 20071013
    scope := fun _ => True
    deontic := .duty fun s c =>
      c.listSent = s.applicants ∧ c.opinion = true ∧ c.proposed ∈ c.listSent ∧ c.appointed = c.proposed }

/-- ZIM čl. 12 st. 1, 3 (quoted above): the ranked list is made and the first-ranked appointed. -/
def firstRanked : Norm Competition Conduct :=
  { source := zimSource
    enacted := 20130108
    scope := fun _ => True
    deontic := .duty fun s c => c.ranked = true ∧ c.appointed = s.best }

/-- Both papers are made; the first-ranked is proposed and appointed. -/
def both (s : Competition) : Conduct :=
  { listSent := s.applicants, opinion := true, ranked := true, proposed := s.best, appointed := s.best }

/-- Whoever is ranked first, one procedure honours both laws. -/
theorem no_collision (s : Competition) : ¬ Collide alphabetical firstRanked s :=
  fun ⟨_, _, h⟩ => h (both s) ⟨⟨rfl, rfl, s.best_applied, rfl⟩, rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict alphabetical firstRanked :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- Both norms govern every competition (the theorems above are not vacuous). -/
theorem both_apply (s : Competition) : alphabetical.applies s ∧ firstRanked.applies s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The reading not taken: the proposer may choose anyone on the alphabetical list. -/
def freeChoice : Norm Competition Conduct :=
  { alphabetical with deontic := .permission fun s c => c.proposed ∈ s.applicants ∧ c.appointed = c.proposed }

/-- On that reading the choice of another applicant than the first-ranked is allowed by one law and barred by the other. -/
theorem collide_if_free_choice (s : Competition) (p : Nat) (hp : p ∈ s.applicants) (hne : p ≠ s.best) :
    Collide freeChoice firstRanked s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    { listSent := s.applicants, opinion := true, ranked := true, proposed := p, appointed := p }, ⟨hp, rfl⟩, fun h => hne h.2⟩

end BihLaw.Findings.Bih1573
