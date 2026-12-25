import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1775, cross-check (MH-1583)

Second formalization, written without reading `BihLaw.Findings.Bih1775` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

* Cantonal law, čl. 87 st. 1: the fine "ako predškolska ustanova započne s obavljanjem djelatnosti predškolskog odgoja
  prije nego što dobije odobrenje za početak rada, ili ukoliko nastavi s radom nakon što se utvrdi da je prestala
  ispunjavati uvjete potrebne za rad"; st. 3: "Za prekršaj propisan ovim člankom uz novčanu kaznu može se izreći i
  određena zaštitna mjera zabrane rada predškolskoj ustanovi do otklanjanja nedostataka."
* FBiH Zakon o prekršajima (ZoP), čl. 32 st. 4: "Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti
  ili narediti zatvaranje poslovnih prostorija ili nametnuti druga ograničenja u vršenju djelatnosti pravnom licu u
  periodu do šest mjeseci …"

**Readings.**

* 'Do otklanjanja nedostataka' fixes the end of the ban by an event, whenever it comes. The article names no other end.
* Čl. 28 st. 3 ZoP lets laws add further kinds of protective measures ('dodatne vrste'). A ban on an institution's work
  is not a further kind: it is the 'zabrana vršenja … djelatnosti' of čl. 28 st. 2 tač. 2, whose length for a legal person
  čl. 32 st. 4 limits.
* Čl. 29 st. 1 ZoP (a measure is revoked when its reasons cease) shortens a ban; it lengthens none.
* The offender must be a legal person. An institution is one once registered: čl. 26 st. 4 ("Upisima u Registre …
  predškolska ustanova stječe pravnu i poslovnu sposobnost"). One that started before any registration may not be, so
  the witness is a registered institution that went on working after it was found to have ceased to meet the
  conditions, the case in which 'nedostaci' are left to remedy.
* The bans of the inspector and the Ministry (čl. 22 and čl. 84) are administrative, not protective measures, and are
  outside.
* Six months are at most 184 days, the reading that leaves the cantonal ban most room.

**Priority.** Čl. 12 st. 2: "Organi ovlašteni za donošenje propisa o prekršajima mogu propisivati samo kazne i zaštitne
mjere predviđene ovim zakonom i u granicama koje određuje ovaj zakon"; st. 1 names the cantons' laws among those
provisions. Čl. 113 st. 2: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se
ovaj zakon." So the limits bind the body that sentences too, not only the assembly that prescribes. The clause names the
norm to apply across two legal orders, which makes the cantonal provision unlawful where it collides; it does not settle
the pair (`docs/method/conflicts.md`). The cantonal law has no clause giving way to it.
-/

namespace BihLaw.Findings.Bih1775CrossCheck

open BihLaw BihLaw.Patterns

def zop (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26", article }

/-- The two ways of committing the misdemeanour of čl. 87 st. 1. -/
inductive Offence where
  /-- 'započne s obavljanjem djelatnosti … prije nego što dobije odobrenje za početak rada' -/
  | startedWithoutApproval
  /-- 'nastavi s radom nakon što se utvrdi da je prestala ispunjavati uvjete potrebne za rad' -/
  | continuedAfterConditionsCeased
  /-- any other misdemeanour -/
  | other
  deriving Repr, DecidableEq

/-- A misdemeanour for which a court sentences an offender and bans its work.

* `preschool`: the offender is a 'predškolska ustanova'.
* `legalPerson`: the offender is a 'pravno lice'.
* `fined`: a fine is imposed too ('uz novčanu kaznu').
* `decidedOn`: the day of the ruling, `YYYYMMDD`.
* `remedyDays`: days from the start of the ban to the day the deficiencies are remedied. -/
structure Case where
  offence : Offence
  preschool : Bool
  legalPerson : Bool
  fined : Bool
  decidedOn : Nat
  remedyDays : Nat
  deriving Repr, DecidableEq

/-- Six months, at their longest. -/
def sixMonths : Qty .calendarDay := days 184

/-- Čl. 87 st. 3 with st. 1. The conduct is the length of the ban imposed as a protective measure: the ban may last until
the deficiencies are remedied. -/
def banUntilRemedied : Norm Case (Qty .calendarDay) :=
  { source := cantonal "čl. 87 st. 3"
    enacted := 20081212
    scope := fun k => k.preschool = true ∧ k.fined = true ∧ 20081212 ≤ k.decidedOn ∧
      (k.offence = .startedWithoutApproval ∨ k.offence = .continuedAfterConditionsCeased)
    deontic := .permission fun k c => c = days k.remedyDays }

/-- Čl. 32 st. 4 ZoP, 'u periodu do šest mjeseci', for any legal person and any misdemeanour, since the law entered into
force (čl. 114). Binding on what a canton prescribes (čl. 12 st. 2) and applied over it (čl. 113 st. 2). -/
def atMostSixMonths : Norm Case (Qty .calendarDay) :=
  { source := zop "čl. 32 st. 4; čl. 12 st. 2; čl. 113 st. 2"
    enacted := 20140814
    scope := fun k => k.legalPerson = true ∧ 20140814 ≤ k.decidedOn
    deontic := atMost fun _ => sixMonths }

theorem unsettled :
    ¬ Settled banUntilRemedied atMostSixMonths ∧ ¬ Settled atMostSixMonths banUntilRemedied :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- In every case both norms govern, they collide exactly when remedying the deficiencies takes longer than six months. -/
theorem collide_iff {k : Case} (hc : banUntilRemedied.scope k) (hf : atMostSixMonths.scope k) :
    Collide banUntilRemedied atMostSixMonths k ↔ 184 < k.remedyDays := by
  constructor
  · rintro ⟨_, _, c, hp, hn⟩
    have e : c = days k.remedyDays := hp
    subst e
    exact Nat.lt_of_not_le hn
  · intro h
    exact ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf,
      days k.remedyDays, rfl, fun hle => Nat.not_le_of_lt h hle⟩

/-- A registered preschool institution, found to have ceased to meet the conditions, went on working. In 2026 the court
fines it and bans its work until it remedies the deficiencies, which takes 240 days (a new building, say). -/
def witness : Case :=
  { offence := .continuedAfterConditionsCeased, preschool := true, legalPerson := true, fined := true,
    decidedOn := 20260901, remedyDays := 240 }

/-- In the witness čl. 87 st. 3 allows a ban of 240 days: the institution committed the misdemeanour of st. 1 and is
fined. It is a legal person sentenced under the ZoP, so čl. 32 st. 4 allows no ban over six months. -/
theorem conflict : GenuineConflict banUntilRemedied atMostSixMonths :=
  ⟨witness, (collide_iff ⟨rfl, rfl, by decide, .inr rfl⟩ ⟨rfl, by decide⟩).2 (by decide), unsettled⟩

end BihLaw.Findings.Bih1775CrossCheck
