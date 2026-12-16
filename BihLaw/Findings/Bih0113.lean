import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0113: dividends while the combined capital buffer is unmet: forbidden (ZB RS čl. 38 st. 1 tač. 2, st. 2) vs allowed up to the maximum distributable amount after calculating it and notifying the Agency (Odluka o izračunavanju kapitala banaka RS čl. 44 st. 4, čl. 46 st. 2–4, 8)

Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25; the
corpus's rebuild, no official consolidated text) and the Agency's Одлука о израчунавању капитала банака
(Službeni glasnik Republike Srpske 6/24, 70/26; 70/26 applies from 31. 12. 2026 and changed rates, not the
distribution restrictions). Formalized in MH-326.

The law: 'Zabranjeno je banci da vrši isplatu dividendi po osnovu običnih akcija, kao i isplatu drugih
davanja iz dobiti banke članovima organa upravljanja i zaposlenima u banci, ako: … 2) banka ne ispunjava
propisane stope adekvatnosti kapitala i uslove održavanja zaštitnih slojeva kapitala u skladu sa zakonom
i propisima Agencije' (čl. 38 st. 1); 'Zabrana iz stava 1. ovog člana traje sve dok banka ne otkloni
razloge zabrane' (st. 2); a payment against čl. 38 is an offence (čl. 284 st. 1 tač. 7). The decision: a
bank that does not meet the conservation buffer is under the 'ограничења расподјеле из члана 46. ст. 2. и
3.' (čl. 44 st. 4); a bank that does not meet the combined buffer calculates the maximum distributable
amount (МИР) and notifies the Agency (čl. 46 st. 2), makes no distribution before calculating it (st. 3),
every distribution reduces it (st. 4), and when it 'намјерава расподијелити неку од своје расположиве
добити' it notifies the Agency of the amounts, among them the dividend (st. 8 tač. 4 podtač. 1). A cash
dividend is a distribution relating to CET1 (st. 10 tač. 1). A bank that cannot meet the combined buffer
together with the minimum ratios does not meet the combined buffer (st. 11).

Modelling choices.
* Situation: a bank in Republika Srpska that has profit to distribute and to which none of the other
  grounds of ZB RS čl. 38 st. 1 (tač. 1, 3–6) applies (left out of the type, for both norms alike):
  whether it meets the capital ratios (Odluka čl. 38 st. 1 tač. 1–3), whether it meets the combined buffer
  requirement, whether it calculated the МИР and notified the Agency, and the МИР in KM.
* Conduct: the cash dividend on ordinary shares the bank pays, in KM.
* 'ne ispunjava propisane stope adekvatnosti kapitala i uslove održavanja zaštitnih slojeva' is read as
  failing the ratios or the buffer conditions: by the decision's own čl. 46 st. 11 a bank short of a ratio
  is short of the combined buffer too, so the reading 'failing both' would leave the buffer words without
  effect. 'u skladu sa zakonom i propisima Agencije' says where the ratios and buffer conditions are set
  (ZB RS čl. 37 st. 6, st. 10 tač. 3: 'zahtjeve i visinu stopa za održavanje zaštitnih slojeva'), not that
  the Agency sets the consequence of missing them; the decision itself counts the bank as not meeting the
  combined buffer.
* The decision states no permission in words; it follows from the МИР mechanism, which caps distributions
  at the maximum distributable amount after calculating it and notifying the Agency. That is the
  permission formalized. The law lets the Agency 'razrađuje razloge zabrane isplate dobiti' (čl. 38 st. 5)
  and leaves variable pay to it (st. 4), so the conduct is a dividend; neither is a clause by which
  čl. 38 st. 1 yields to the Agency's acts.
* Priority: the law outranks the decision (`superior`), which decides but does not reconcile. A bylaw
  against its law: genuine (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0113

/-- A bank in Republika Srpska with profit to distribute, none of the other grounds of ZB RS čl. 38
st. 1 applying. -/
structure Bank where
  /-- Meets the capital ratios (Odluka čl. 38 st. 1 tač. 1–3). -/
  meetsRatios : Bool
  /-- Meets the combined buffer requirement (Odluka čl. 45 st. 3, čl. 46 st. 11). -/
  meetsCombinedBuffer : Bool
  /-- Has calculated the maximum distributable amount (Odluka čl. 46 st. 2–6). -/
  mirCalculated : Bool
  /-- Has notified the Agency (Odluka čl. 46 st. 2, 8). -/
  agencyNotified : Bool
  /-- The maximum distributable amount left, KM (Odluka čl. 46 st. 4). -/
  mir : Nat
  /-- The Agency has prescribed stricter distribution rules for this bank (Odluka čl. 47 st. 4 tač. 2; added in
  the cross-check, MH-327). -/
  stricterRules : Bool := false
  deriving Repr

/-- Conduct: the cash dividend on ordinary shares paid, KM. -/
abbrev Dividend := Nat

def zbSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о израчунавању капитала банака",
    gazette := "Službeni glasnik Republike Srpske 6/24, 70/26", article }

/-- ZB RS čl. 38 st. 1 tač. 2, st. 2: "Zabranjeno je banci da vrši isplatu dividendi po osnovu običnih
akcija, … ako: … 2) banka ne ispunjava propisane stope adekvatnosti kapitala i uslove održavanja
zaštitnih slojeva kapitala u skladu sa zakonom i propisima Agencije," "Zabrana iz stava 1. ovog člana
traje sve dok banka ne otkloni razloge zabrane isplate dobiti navedene u tom stavu."

Conditions encoded: the bank fails the capital ratios or the buffer conditions. Compliant: no
dividend. -/
def noDividend : Norm Bank Dividend :=
  { source := zbSource "čl. 38 st. 1 tač. 2, st. 2"
    scope := fun b => b.meetsRatios = false ∨ b.meetsCombinedBuffer = false
    deontic := .duty fun _ d => d = 0 }

/-- Odluka čl. 47 st. 4 tač. 2: where the Agency does not approve the capital conservation plan it may
take this measure: "2) прописује за ту банку строжа правила за расподјелу од утврђених у члану 46. ове одлуке."
Stricter rules replace the distribution permission of čl. 46 for that bank: an exception (added in
the cross-check, MH-327). -/
def stricterRules : Exception Bank :=
  { source := odlukaSource "čl. 47 st. 4 tač. 2", holds := fun b => b.stricterRules = true }

/-- Odluka čl. 44 st. 4: "Уколико банка не испуњава захтјеве из става 1. овог члана, примјењују се
ограничења расподјеле из члана 46. ст. 2. и 3. ове одлуке …" čl. 46 st. 2: "Банка која не испуњава
захтјев за комбиновани заштитни слој дужна је израчунавати максимални износ за расподјелу (МИР) и о томе
обавијестити Агенцију." St. 3: "Банка прије израчунавања МИР-а из става 2. ове одлуке не смије предузети
било коју од сљедећих активности: 1) извршити расподјелу добити везану уз редовни основни капитал, …"
St. 4: "… МИР се умањује за све активности које се односе на став 3. т. 1-3. овог члана." St. 8: "Ако
банка не испуњава захтјев за комбиновани заштитни слој, а намјерава расподијелити неку од своје
расположиве добити … о томе обавјештава Агенцију и доставља сљедеће информације: … 4) износ расположиве
добити коју намјерава распоредити на сљедеће: 1. исплату дивиденди, …"

Conditions encoded: the bank does not meet the combined buffer requirement, has calculated the МИР and
notified the Agency. Allows: a dividend up to the МИР. Exception: stricter rules under čl. 47 st. 4
tač. 2 (`stricterRules`). -/
def withinMir : Norm Bank Dividend :=
  { source := odlukaSource "čl. 44 st. 4, čl. 46 st. 2–4, 8"
    scope := fun b => b.meetsCombinedBuffer = false ∧ b.mirCalculated = true ∧ b.agencyNotified = true
    exceptions := [stricterRules]
    deontic := .permission fun b d => d ≤ b.mir }

/-- Witness: a bank meets the ratios but not the combined buffer, its leftover CET1 in the third quartile
(factor 0,4), 10 000 000 KM of profit: МИР 4 000 000 KM, calculated and notified. It pays a dividend of
3 000 000 KM. -/
def witness : Bank :=
  { meetsRatios := true, meetsCombinedBuffer := false, mirCalculated := true, agencyNotified := true,
    mir := 4000000 }

theorem collide : Collide withinMir noDividend witness :=
  ⟨⟨⟨rfl, rfl, rfl⟩, fun e he hs => by
      have he' : e = stricterRules := List.mem_singleton.mp he
      subst he'
      exact Bool.false_ne_true hs⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr rfl),
    ⟨3000000, by decide, by decide⟩⟩

/-- The witness in words: a bank in Republika Srpska meets its minimum capital ratios but not the
combined buffer requirement on top of them; its CET1 left after the minimum requirements falls in the
third quartile of the combined buffer, so the factor is 0,4, and 10 000 000 KM of profit gives a МИР of
4 000 000 KM, which it calculates and notifies. The Agency's decision lets it pay a cash dividend of
3 000 000 KM, within the МИР (čl. 44 st. 4, čl. 46 st. 2–4, 8); the law forbids any dividend on ordinary
shares while the bank does not meet the buffer conditions (čl. 38 st. 1 tač. 2, st. 2). A bylaw against
its law, neither yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict withinMir noDividend :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0113
