import BihLaw.Defects

/-!
# BIH-2561 (rejected): voluntary insurance that ends for three unpaid months: deregistration within seven days of the end of insurance (FBiH rulebook on applications for entry in the unified system of contributions čl. 19 st. 1), which the law sets on the last day of the last month paid (pension insurance law čl. 21 st. 3)

Formalized in MH-1898. Rulebook ("R"): Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa
(73/09 to 86/26). Pension insurance law ("PIO"): Zakon o penzijskom i invalidskom osiguranju (13/18, 90/21, 19/22, 47/24, 19/25, 6/26).

* R čl. 19 st. 1: the payer of čl. 10 'dužan je da popunjeni obrazac za odjavu osiguranja dostavi u roku od sedam dana od dana prestanka osnova za osiguranje osiguranika'.
* R čl. 21 st. 1: 'U slučaju odjave sa dobrovoljnog osiguranja … obveznik uplate doprinosa dužan je Poreznoj upravi dostaviti' the form and '2) rješenje nadležnog zavoda o
  prestanku dobrovoljnog osiguranja'.
* R čl. 21 st. 2 to 4: when the payer stops paying, the Tax Administration sends a notice after three missed payments, waits 15 days and then 'o tome obavještava nadležni zavod,
  koji je dužan donijeti i dostaviti Poreznoj upravi rješenje o prestanku dobrovoljnog osiguranja'. St. 5: 'Postupak odjave osiguranja u slučajevima iz ovog člana Porezna uprava
  provodi za svaku vrstu osiguranja posebno.'
* PIO čl. 21 st. 3: 'Dobrovoljno osiguranje prestaje kada Porezna uprava dostavi nosiocu osiguranja obavijest o neuplaćenim doprinosima za tri uzastopna mjeseca, i to zadnjeg dana
  posljednjeg mjeseca za koji je uplaćen doprinos.'

**Arrears have their own route.** R čl. 21 regulates two ways out of voluntary insurance. In the first (st. 1) the insured person deregisters and brings the institute's decision. In
the second (st. 2 to 4) the person has stopped paying: the Tax Administration opens the matter, the institute sends the same decision straight to it, and the Tax Administration carries
out the deregistration (st. 5). Nothing is left for the insured person to bring. St. 2 to 4 are written here as an exception to the general duty of čl. 19 st. 1, so that duty does not
govern the situation of the finding (`not_impossible`). The law on the unified system (42/09 to 96/21) čl. 31 st. 2 agrees: a voluntary payer is not fined for a missing or late deregistration.

**The reading not taken** (`impossible_without_route`): were čl. 19 st. 1 to bind the person here too, with the decision of čl. 21 st. 1 item 2, no conduct could meet it.

Insurance that ends at the person's own request is outside the situation type: PIO čl. 21 st. 2 does not say on which day it ends.
-/

namespace BihLaw.Findings.Bih2561

open BihLaw

/-- Voluntary pension insurance that ended because contributions for three months in a row were not paid (PIO čl. 21 st. 3). Days are counted from the last day of the last month
paid (day 0), on which the insurance ended. -/
structure Lapse where
  /-- Day on which the institute decided that the insurance had ended -/
  decided : Nat
  /-- The institute decides only after the Tax Administration's notice, so after three unpaid months (PIO čl. 21 st. 3, R čl. 21 st. 2 to 4); at least 89 days, the shortest three
  months in a row -/
  afterThreeMonths : 89 ≤ decided

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
    article }

/-- R čl. 19 st. 1 with čl. 21 st. 1 item 2 (quoted above), read alone. Condition: a payer of čl. 10 whose insurance has ended (every situation here). The conduct is the day on which the
person files the form with the decision: not before the decision exists, and by the seventh day. -/
def deregisterAlone : Norm Lapse Nat :=
  { source := rulebookSource "čl. 19 st. 1"
    scope := fun _ => True
    deontic := .duty fun s day => s.decided ≤ day ∧ day ≤ 7 }

/-- R čl. 21 st. 2 to 4 (quoted above): for unpaid contributions the institute delivers the decision to the Tax Administration. It holds in every situation here. -/
def arrearsRoute : Exception Lapse :=
  { source := rulebookSource "čl. 21 st. 2 do 4"
    holds := fun _ => True }

/-- R čl. 19 st. 1 read with čl. 21. -/
def deregister : Norm Lapse Nat :=
  { deregisterAlone with exceptions := [arrearsRoute] }

/-- The insured person's duty governs no case of insurance ended for unpaid contributions. -/
theorem not_applies (s : Lapse) : ¬ deregister.applies s :=
  Norm.not_applies_of_defeated ⟨arrearsRoute, List.mem_singleton.2 rfl, trivial⟩

/-- The rejection. -/
theorem not_impossible : ¬ ImpossibleDuty deregister :=
  fun ⟨s, h⟩ => not_applies s h.1

/-- The reading **not** taken: a person who paid for January, with the institute's decision in June, cannot file it by 7 February. -/
theorem impossible_without_route : ImpossibleDuty deregisterAlone :=
  ⟨⟨140, by decide⟩, Norm.applies_of_no_exceptions rfl trivial, fun d (h : 140 ≤ d ∧ d ≤ 7) => by omega⟩

end BihLaw.Findings.Bih2561
