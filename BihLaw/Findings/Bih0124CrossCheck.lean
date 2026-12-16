import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0124, cross-check (MH-331)

Second formalization, written without reading `BihLaw.Findings.Bih0124` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti/`
(Službeni glasnik BiH 13/24, no amendment).

**The provisions.** Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti
(Službeni glasnik BiH 13/24):

* čl. 5: the obliged entities ("obveznici"): banks, microcredit organisations, …, in st. 1 tač. t "pravno
  lice i preduzetnk, koji su registrirani za obavljanje djelatnosti trgovine plovilima, vozilima i
  letjelicama", and under st. 2 traders in precious metals and stones, art traders and real-estate
  agents above set amounts.
* čl. 41 st. 1: "Pravno i fizičko lice koje nije obveznik iz člana 5. ovog zakona, a koje obavlja
  registriranu djelatnost prodaje robe, nepokretnosti ili vršenja usluga u BiH ne smije od klijenta ili
  trećeg lica primiti gotov novac za njihovo plaćanje ako prelazi iznos od 30.000 KM."
* čl. 41 st. 2: the limit "primjenjuje se i kada se plaćanje obavlja u nekoliko povezanih transakcija
  gotovinom i njena ukupna vrijednost prelazi 30.000 KM".
* čl. 41 st. 4: the same persons "postupaju u skladu sa st. (1) i (2) ovog člana i u slučajevima
  primanja i odobravanja pozajmica".
* čl. 41 st. 5: a contract for the sale of real estate with transactions "od 30.000 KM ili više …,
  osim ako nije drugačije regulirano drugim zakonom, svaka transakcija mora biti izvršena putem
  bankovnog naloga za plaćanje ili bankovnog transfera". čl. 41 st. 7: vehicle, vessel and aircraft
  traders, the same 30 000 KM limit. čl. 41 st. 8: the Council of Ministers "može … uvesti dodatna
  ograničenja plaćanja gotovinom na identificiranim tržištima, sektorima ili djelatnostima".
* čl. 100 st. 4: "Kaznom iz stava (1) ovog člana kaznit će se pravno lice navedeno u članu 41. ovog
  zakona koje dopusti plaćanje gotovinom u istom ili većem iznosu iz člana 41. st. (1), (2) i (4) ovog
  zakona." (st. 1: 5 000 to 20 000 KM.)
* čl. 105: in force on the eighth day after publication (19. 2. 2024), so 27. 2. 2024.

**The collision.** A company that is not an obliged entity and sells goods in BiH receives
30 000 KM in cash for them. čl. 41 st. 1–2 forbid only an amount that "prelazi" 30 000 KM, so this one
is lawful; čl. 100 st. 4 fines a legal person that allows a cash payment "u istom ili većem iznosu",
so this one is a misdemeanour.

**Priority.** Two provisions of one act; on the situations modelled their conditions are the same, and
neither says which prevails: genuine (`unsettled_within_act`).

**Readings.**

* čl. 41 st. 1–2 are read as a limit: cash up to and including 30 000 KM (in one payment or several
  linked ones) stays lawful; that is the permission. st. 3 sends only the payments of st. 1–2 (the ones
  above the limit) to the transaction account.
* The situations are cash payments received by a **legal person**: čl. 100 st. 4 reaches no natural
  person (its st. 8 fines only natural persons of čl. 5, which čl. 41 st. 1 excludes), so natural
  persons are left out of the situation type, not added to one norm. Were they modelled, the
  framework's `specialis` would find st. 4 narrower and settle the collision for it; that is not a
  reading of the law: "pravno lice" in st. 4 sorts offenders (legal persons in st. 1–4, responsible
  persons in st. 5–7, natural persons in st. 8), it is no special rule for legal persons' cash, and
  st. 4 itself takes its measure from "iznosu iz člana 41.". A penal provision that names the
  substantive limit as its measure is not a special limit that displaces it.
* "pravno lice navedeno u članu 41." is read through the paragraphs st. 4 cites (st. 1, 2 and 4): a
  legal person that is not an obliged entity and sells goods, real estate or services in BiH. Vehicle
  traders (čl. 41 st. 7) are obliged entities (čl. 5 st. 1 tač. t), and a breach of their limit is fined
  under čl. 100 st. 3 tač. h. Were they read in, st. 4 would reach persons the permission does not, the
  conditions would cross, and the conflict would stay genuine (`unsettled_within_act_of_incomparable`).
* čl. 41 st. 5 (real-estate contracts of 30 000 KM or more: bank transfer only) and st. 8 (an added
  restriction of the Council of Ministers) are `Exception`s to the permission; the witness is a sale of
  goods with no added restriction.
-/

namespace BihLaw.Findings.Bih0124CrossCheck

open BihLaw

/-- What the cash pays for (čl. 41 st. 1 and 4). -/
inductive Purpose where
  /-- payment for goods, real estate or services sold -/
  | sale
  /-- a loan received or granted -/
  | loan
  /-- anything else -/
  | other
  deriving Repr, DecidableEq

/-- A cash payment received by a legal person. -/
structure Situation where
  /-- the legal person is an obliged entity under čl. 5 -/
  obliged : Bool
  /-- it carries on a registered activity of selling goods, real estate or services in BiH -/
  registeredSale : Bool
  purpose : Purpose
  /-- a contract for the sale of real estate with transactions of 30 000 KM or more (čl. 41 st. 5) -/
  realEstateContract : Bool
  /-- the Council of Ministers has added a cash restriction covering this market, sector or
  activity (čl. 41 st. 8) -/
  addedRestriction : Bool
  /-- the cash paid, linked transactions added up (čl. 41 st. 2), in KM -/
  amount : Nat
  deriving Repr, DecidableEq

/-- Whether the legal person takes (allows) the payment in cash. -/
abbrev Conduct := Bool

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

/-- The persons and payments of čl. 41 st. 1, 2 and 4: not an obliged entity, a registered activity of
selling goods, real estate or services in BiH, cash paid for them or as a loan. -/
def cashCase (s : Situation) : Prop :=
  s.obliged = false ∧ s.registeredSale = true ∧ (s.purpose = .sale ∨ s.purpose = .loan)

/-- čl. 41 st. 5: a real-estate sale contract of 30 000 KM or more, payable only by bank transfer. -/
def realEstate : Exception Situation :=
  { source := src "čl. 41 st. 5", holds := fun s => s.realEstateContract = true }

/-- čl. 41 st. 8: an added restriction of the Council of Ministers. -/
def added : Exception Situation :=
  { source := src "čl. 41 st. 8", holds := fun s => s.addedRestriction = true }

/-- čl. 41 st. 1, 2 and 4: such a person "ne smije od klijenta ili trećeg lica primiti gotov novac za
njihovo plaćanje ako prelazi iznos od 30.000 KM", also in "nekoliko povezanih transakcija" and for
"primanja i odobravanja pozajmica". Conditions: `cashCase`. Allows: taking cash up to and including
30 000 KM. Exceptions: st. 5, st. 8. -/
def limit : Norm Situation Conduct :=
  { source := src "čl. 41 st. 1, 2, 4",
    enacted := 20240227,
    scope := cashCase,
    exceptions := [realEstate, added],
    deontic := .permission fun s c => c = true ∧ s.amount ≤ 30000 }

/-- čl. 100 st. 4: "kaznit će se pravno lice navedeno u članu 41. ovog zakona koje dopusti plaćanje
gotovinom u istom ili većem iznosu iz člana 41. st. (1), (2) i (4) ovog zakona." Conditions:
`cashCase` (a legal person, by the situation type). Duty: not to take cash of 30 000 KM or more. -/
def fine : Norm Situation Conduct :=
  { source := src "čl. 100 st. 4",
    enacted := 20240227,
    scope := cashCase,
    deontic := .duty fun s c => c = true → s.amount < 30000 }

/-- The witness: a company that is not an obliged entity sells furniture and is paid 30 000 KM in
cash in one transaction; no real-estate contract, no added restriction. -/
def witness : Situation :=
  { obliged := false, registeredSale := true, purpose := .sale, realEstateContract := false,
    addedRestriction := false, amount := 30000 }

theorem collide : Collide limit fine witness := by
  refine ⟨⟨⟨rfl, rfl, Or.inl rfl⟩, ?_⟩, ⟨⟨rfl, rfl, Or.inl rfl⟩, fun e he => by cases he⟩, true, ?_, ?_⟩
  · intro e he
    simp only [limit, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [realEstate, added, witness]
  · show true = true ∧ 30000 ≤ 30000
    decide
  · show ¬ (true = true → 30000 < 30000)
    decide

theorem unsettled : ¬ Settled limit fine ∧ ¬ Settled fine limit :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A company that is not an obliged entity under čl. 5 sells furniture in BiH and takes 30 000 KM in
cash for it. čl. 41 st. 1–2 forbid such a person to take cash only where it "prelazi" 30 000 KM, so
taking it is lawful; čl. 100 st. 4 fines a legal person of čl. 41 that allows a cash payment "u istom
ili većem iznosu" than the amount of čl. 41 st. 1, 2 and 4, so taking it is a misdemeanour. -/
theorem conflict : GenuineConflict limit fine :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0124CrossCheck
