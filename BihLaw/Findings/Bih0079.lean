import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0079: Brčko concessions: the tender binds the tenderer until the deadline for tenders (čl. 21 st. 4) vs the tenderer may withdraw it within that deadline (čl. 21 st. 6)

Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 39/25, the
law as adopted; the Assembly's register). Formalized in MH-313.

Čl. 21 st. 1: tenderers submit written tenders 'u roku određenom u obavještenju o namjeri davanja
koncesije'; st. 2: 'Rok za dostavljanje ponude ne može biti kraći od 30 dana od dana objave obavještenja
…'; st. 4: 'Ponuda je obavezujuća za ponuđača koji je dostavio ponudu, do isteka roka iz stava 2 ovog
člana.'; st. 6: 'U roku za dostavu ponude ponuđač može izmijeniti svoju ponudu, dopuniti je ili odustati od
ponude, a nakon isteka roka za dostavljanje ponuda, ponuda se može samo pojašnjavati ili dopuniti na
zahtjev Komisije.'

'Rok iz stava 2' is the deadline for tenders: st. 2 speaks of no other period. So st. 4 binds the tenderer
to its tender exactly while st. 6 lets it withdraw the tender, and stops binding it when st. 6 stops
allowing withdrawal. The law elsewhere knows a separate validity period of the tender ('rok važenja
ponude', čl. 16 st. 2 tač. e, čl. 17 st. 5, čl. 21 st. 7), which st. 4 probably meant; as written, the two
paragraphs collide.

Modelling choices.
* Situation: a day on which a tenderer that has submitted its tender wants to withdraw it, in a procedure
  with its notice's publication day and its deadline for tenders (at least 30 days later, st. 2).
* Conduct: whether the tenderer withdraws its tender ('odustati od ponude'). A tender that is
  'obavezujuća za ponuđača' binds the tenderer to it: the tenderer may not withdraw it. St. 6 allows the
  withdrawal.
* Both paragraphs cover the same days: from the submission to the deadline, which is in the period
  ('do isteka roka', 'u roku'). Their conditions are the same, so neither is the special rule, and no
  clause orders them (`unsettled_within_act`).
-/

namespace BihLaw.Findings.Bih0079

/-- A tenderer's tender and a day on which it acts. Days counted from any fixed origin. -/
structure Moment where
  /-- The day the notice of intent was published on the Government's website. -/
  published : Nat
  /-- The deadline for tenders set in the notice (st. 1–2). -/
  deadline : Nat
  /-- The day the tenderer submitted its tender. -/
  submitted : Nat
  /-- The day it wants to withdraw it. -/
  day : Nat
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 39/25", article }

/-- The common conditions: the deadline at least 30 days after publication (st. 2), the tender submitted,
and the day within the deadline for tenders. -/
def withinDeadline (m : Moment) : Prop :=
  m.published + 30 ≤ m.deadline ∧ m.submitted ≤ m.day ∧ m.day ≤ m.deadline

/-- Brčko Zakon o koncesijama čl. 21 st. 4: "Ponuda je obavezujuća za ponuđača koji je dostavio ponudu, do
isteka roka iz stava 2 ovog člana." St. 2: "Rok za dostavljanje ponude ne može biti kraći od 30 dana od
dana objave obavještenja o namjeri davanja koncesije na zvaničnoj internet stranici Vlade."

Conditions encoded: a tender submitted; the day not after the deadline for tenders. Compliant: the
tenderer does not withdraw it. -/
def binding : Norm Moment Bool :=
  { source := lawSource "čl. 21 st. 4"
    scope := withinDeadline
    deontic := .duty fun _ withdraws => withdraws = false }

/-- Brčko Zakon o koncesijama čl. 21 st. 6: "U roku za dostavu ponude ponuđač može izmijeniti svoju
ponudu, dopuniti je ili odustati od ponude, a nakon isteka roka za dostavljanje ponuda, ponuda se može samo
pojašnjavati ili dopuniti na zahtjev Komisije."

Conditions encoded: a tender submitted; the day within the deadline for tenders. Allowed: withdrawing it. -/
def withdrawal : Norm Moment Bool :=
  { source := lawSource "čl. 21 st. 6"
    scope := withinDeadline
    deontic := .permission fun _ withdraws => withdraws = true }

/-- Witness: the notice published on day 0 with a deadline on day 30; the tender submitted on day 20 and
withdrawn on day 25. -/
def witness : Moment := { published := 0, deadline := 30, submitted := 20, day := 25 }

theorem collide : Collide binding withdrawal witness :=
  ⟨Norm.applies_of_no_exceptions rfl (show 0 + 30 ≤ 30 ∧ 20 ≤ 25 ∧ 25 ≤ 30 by decide),
    Norm.applies_of_no_exceptions rfl (show 0 + 30 ≤ 30 ∧ 20 ≤ 25 ∧ 25 ≤ 30 by decide),
    true, rfl, fun h => Bool.noConfusion h⟩

/-- The witness in words: the notice of intent to grant a Brčko concession is published on day 0 with a
deadline for tenders on day 30; a company submits its tender on day 20 and withdraws it on day 25. St. 6
allows the withdrawal ('u roku za dostavu ponude … odustati od ponude'); st. 4 binds the tenderer to its
tender until that same deadline, so the withdrawal is unlawful. Two paragraphs of one article with the same
conditions and no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict binding withdrawal :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The collision is not an edge case: on every day a submitted tender could be withdrawn under st. 6,
st. 4 forbids it. -/
theorem collide_whenever (m : Moment) (h : withinDeadline m) : Collide binding withdrawal m :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
    true, rfl, fun h => Bool.noConfusion h⟩

end BihLaw.Findings.Bih0079
