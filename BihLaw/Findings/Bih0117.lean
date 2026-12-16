import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0117 (rejected): loans to shareholders of a bank in Republika Srpska: forbidden only in the bank's first year of operation (ZB RS čl. 110 st. 8; other related-party deals allowed after the supervisory board's written approval, st. 4) vs also forbidden for one year after a related party became a shareholder (Odluka o poslovanju banaka sa licima u posebnom odnosu čl. 3 st. 1 tač. 8)

Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25, as
rebuilt in corpus/) and the Agency's Одлука о пословању банака са лицима у посебном односу са банком
(Službeni glasnik Republike Srpske 109/24, 115/24; applied from 31. 12. 2024, čl. 5 st. 1). Examined in
MH-330.

The law: 'Agencija utvrđuje iznos iznad kojeg je potrebno dobiti prethodno odobrenje nadzornog odbora banke
za zaklјučivanje pravnog posla između banke i lica iz stava 1. ovog člana' (čl. 110 st. 3); 'Banka može
zaklјučiti pravni posao i preduzimati radnje u vezi sa pravnim poslom iz stava 3. ovog člana nakon
dobijanja pismenog odobrenja nadzornog odbora banke' (st. 4); 'Pravni posao koji banka zaklјuči suprotno
uslovima propisanim u st. 2, 3, 4. i 5. ovog člana ništav je pravni posao' (st. 6); 'Zabranjeno je da
banka odobrava kredite akcionarima prije isteka roka od godinu od dana kada je počela da posluje' (st. 8);
'Agencija donosi akt kojim propisuje način obavlјanja poslova banke sa licima iz stava 1. ovog člana'
(st. 9). A holder of a qualifying holding is a person in a special relationship with the bank (čl. 2
st. 1 tač. 25 podtač. 7). The decision: the bank deals with such persons 'у складу са Законом, овом
одлуком и политикама банке' (čl. 2 st. 1), and the policies must include 'да је забрањено да банка
одобрава кредите акционарима прије истека рока од годину дана од дана када је почела да послује као и
прије истека рока од годину дана од када је лице у посебном односу постало акционар банке' (čl. 3 st. 1
tač. 8).

Why rejected. The candidate read čl. 110 st. 4 as a permission: after the board's written approval the
bank may conclude the deal. On that reading it collides with the decision (`permission_reading_collides`)
and, bylaw against law, genuinely. But the same reading makes the law collide with itself: a board-approved
loan to a shareholder in the bank's first year is allowed by st. 4 and forbidden by st. 8
(`permission_reading_breaks_law`), and it would equally free board-approved deals from every other limit
(the 25 % large-exposure limit of čl. 107 among them). St. 4 states a condition, not a right: a deal above
the Agency's amount (st. 3) may be concluded only after written approval, and one concluded 'suprotno
uslovima' of st. 2–5 is void (st. 6). St. 8 forbids loans to shareholders in the first year; that the law
forbids nothing more grants no right to lend. Read so, the law and the decision are honoured together by
not granting the loan, in every situation (`compatible`). Whether a one-year ban on new shareholders is a
'način obavlјanja poslova' the Agency may prescribe under st. 9 (the FBiH law delegates 'bliže uslove i
ograničenja', BIH-0132) is a question of the decision's legality under its delegation; with no right in
the law that the ban takes away, it is no collision of norms this framework records.

Modelling choices.
* Situation: a loan the bank's management proposes to a person; whether the borrower is a person in a
  special relationship (or connected to one, čl. 110 st. 1), whether it is a shareholder, the months since
  the bank began operating and since the borrower became a shareholder, whether the loan is above the
  Agency's amount (st. 3) and whether the supervisory board approved it in writing.
* Conduct: whether the bank grants the loan.
-/

namespace BihLaw.Findings.Bih0117

/-- A proposed loan of a bank with its seat in RS. -/
structure Case where
  /-- The borrower is a person in a special relationship with the bank or connected to one. -/
  relatedParty : Bool
  /-- The borrower is a shareholder of the bank. -/
  shareholder : Bool
  /-- Months since the bank began operating. -/
  monthsOperating : Nat
  /-- Months since the borrower became a shareholder. -/
  monthsAsShareholder : Nat
  /-- The loan is above the amount the Agency set (čl. 110 st. 3). -/
  aboveThreshold : Bool
  /-- The supervisory board approved the loan in writing. -/
  boardApproval : Bool
  deriving Repr

/-- Conduct: the bank grants the loan. -/
abbrev Grants := Bool

def zbSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Одлука о пословању банака са лицима у посебном односу са банком",
    gazette := "Službeni glasnik Republike Srpske 109/24, 115/24", article }

/-- Čl. 110 st. 4 read as a permission (the candidate's reading): "Banka može zaklјučiti pravni posao …
iz stava 3. ovog člana nakon dobijanja pismenog odobrenja nadzornog odbora banke."

Conditions encoded: a related-party loan above the Agency's amount, approved in writing. Allows: granting
it. -/
def approvedDeal : Norm Case Grants :=
  { source := zbSource "čl. 110 st. 4"
    scope := fun s => s.relatedParty = true ∧ s.aboveThreshold = true ∧ s.boardApproval = true
    deontic := .permission fun _ c => c = true }

/-- Čl. 110 st. 4 read as a condition, with st. 3 and st. 6: a related-party deal above the Agency's
amount only after written approval.

Conditions encoded: a related-party loan above the Agency's amount. Compliant: not granted, or approved in
writing. -/
def approvalCondition : Norm Case Grants :=
  { source := zbSource "čl. 110 st. 3, 4, 6"
    scope := fun s => s.relatedParty = true ∧ s.aboveThreshold = true
    deontic := .duty fun s c => c = true → s.boardApproval = true }

/-- Čl. 110 st. 8: "Zabranjeno je da banka odobrava kredite akcionarima prije isteka roka od godinu od
dana kada je počela da posluje."

Conditions encoded: a loan to a shareholder within 12 months of the bank's start. Compliant: not
granted. -/
def firstYearBan : Norm Case Grants :=
  { source := zbSource "čl. 110 st. 8"
    scope := fun s => s.shareholder = true ∧ s.monthsOperating < 12
    deontic := .duty fun _ c => c = false }

/-- Decision čl. 3 st. 1 tač. 8 with čl. 2 st. 1: "забрањено да банка одобрава кредите акционарима прије
истека рока од годину дана од дана када је почела да послује као и прије истека рока од годину дана од
када је лице у посебном односу постало акционар банке".

Conditions encoded: a loan to a shareholder within 12 months of the bank's start, or to a related party
within 12 months of its becoming a shareholder. Compliant: not granted. -/
def decisionBan : Norm Case Grants :=
  { source := odlukaSource "čl. 3 st. 1 tač. 8, čl. 2 st. 1"
    scope := fun s => s.shareholder = true ∧
      (s.monthsOperating < 12 ∨ (s.relatedParty = true ∧ s.monthsAsShareholder < 12))
    deontic := .duty fun _ c => c = false }

/-- The candidate's witness: a bank operating for eight years; six months ago a company acquired a
qualifying holding; the board approves a loan to it above the Agency's amount. -/
def witness : Case :=
  { relatedParty := true, shareholder := true, monthsOperating := 96, monthsAsShareholder := 6,
    aboveThreshold := true, boardApproval := true }

theorem permission_reading_collides : Collide approvedDeal decisionBan witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨rfl, by decide⟩⟩,
    ⟨true, rfl, by decide⟩⟩

/-- A new bank, in its fifth month, whose board approves a loan to its founding shareholder. -/
def newBank : Case :=
  { relatedParty := true, shareholder := true, monthsOperating := 5, monthsAsShareholder := 5,
    aboveThreshold := true, boardApproval := true }

/-- On the candidate's reading st. 4 would collide with st. 8 of the same article: the reading proves too
much. -/
theorem permission_reading_breaks_law : Collide approvedDeal firstYearBan newBank :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    ⟨true, rfl, by decide⟩⟩

/-- Why rejected: read as a condition, čl. 110 st. 4 grants no right to lend; not granting the loan
honours it, st. 8 and the decision's ban together, so in no situation do any two of them collide. -/
theorem compatible (s : Case) :
    ¬ Collide approvalCondition decisionBan s ∧ ¬ Collide firstYearBan decisionBan s ∧
      ¬ Collide approvalCondition firstYearBan s :=
  ⟨fun ⟨_, _, h⟩ => h false ⟨(fun h => nomatch h), rfl⟩,
    fun ⟨_, _, h⟩ => h false ⟨rfl, rfl⟩,
    fun ⟨_, _, h⟩ => h false ⟨(fun h => nomatch h), rfl⟩⟩

end BihLaw.Findings.Bih0117
