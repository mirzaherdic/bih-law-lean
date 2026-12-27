import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3215, cross-check (MH-2410)

Second formalization, written without reading `BihLaw.Findings.Bih3215` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2410 and the texts in
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/` ("the law") and
`corpus/state/pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost/` ("the rulebook").

**The texts.**

* Law čl. 54 st. 1: "Fizička lica koja nemaju stalno mjesto prebivališta u Bosni i Hercegovini imaju pravo na povrat PDV-a na
  robu koju kupe u Bosni i Hercegovini i iznesu je izvan Bosne i Hercegovine,osim na: mineralna ulja, alkohol i alkoholna pića i
  prerađevine od duhana." No lowest value. St. 2: "Propise kojima će se bliže regulirati uslovi i način povrata PDV-a donosi UIO."
* Rulebook čl. 100 st. 1: before certifying the form the Authority establishes whether a) the identity data match, b) the goods
  shown are those on the form and unused, "c) je ukupna vrijednost dobara sa PDV iskazana na obrascu "PDV-SL-2" veća od 200
  (dvjesto) KM", d) they leave within three months of the purchase, e) the seller certified the form. St. 2: "Ako su ispunjeni uslovi iz stava 1.
  ovog člana Uprava ovjerava original".
* Rulebook čl. 102 st. 1: the VAT is returned if, within three months of the invoice, the certified form reaches the seller, "na kome je
  potvrđeno da su ispunjeni uslovi iz člana 100. stav 1. ovog pravilnika."

**Reading.** St. 2 of čl. 54 lets the Authority regulate the conditions and manner "bliže", in more detail: how a right given by st. 1 is
proved and exercised. A lowest value takes the right itself away from purchases st. 1 covers, with no way to exercise it.
`settled_if_law_yields` shows what the opposite reading would change.
-/

namespace BihLaw.Findings.Bih3215CrossCheck

open BihLaw

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25"
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26"
    article }

/-- One purchase, on one PDV-SL-2 form, whose refund is asked for. -/
structure Situation where
  naturalPerson : Bool
  /-- permanent residence in BiH (law čl. 54 st. 1; rulebook čl. 96 st. 1 and 2) -/
  residentInBih : Bool
  /-- bought in BiH, with VAT charged -/
  boughtInBihWithVat : Bool
  /-- carried out of BiH in passenger traffic -/
  takenOut : Bool
  /-- mineral oils, alcohol, alcoholic drinks or tobacco products -/
  excludedGoods : Bool
  /-- total value of the goods with VAT on the form, in fening -/
  valueWithVat : Nat
  /-- rulebook čl. 100 st. 1 tač. a, b and e: identity, the same unused goods, the seller's certification -/
  formInOrder : Bool
  /-- rulebook čl. 100 st. 1 tač. d: taken out within three months of the purchase -/
  outWithinThreeMonths : Bool
  /-- rulebook čl. 102 st. 1: the form reaches the seller within three months of the invoice -/
  formReturnedInTime : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | refund
  | noRefund
  deriving DecidableEq, Repr

/-- Law čl. 54 st. 1, with all its conditions. The excluded goods stand in the same sentence, so they are part of the scope. -/
def lawRefund : Norm Situation Conduct :=
  { source := zpdv "čl. 54 st. 1"
    scope := fun s => s.naturalPerson = true ∧ s.residentInBih = false ∧ s.boughtInBihWithVat = true ∧ s.takenOut = true ∧
      s.excludedGoods = false
    deontic := .permission fun _ c => c = .refund }

/-- Rulebook čl. 100 st. 1 and 2 with čl. 102 st. 1. -/
def RulebookConditions (s : Situation) : Prop :=
  s.formInOrder = true ∧ 20000 < s.valueWithVat ∧ s.outWithinThreeMonths = true ∧ s.formReturnedInTime = true

/-- Rulebook čl. 96 st. 1, 100 and 102: for a person resident abroad who takes the goods out, a refund only if every condition is met. -/
def rulebookThreshold : Norm Situation Conduct :=
  { source := pravilnik "čl. 100 st. 1 tač. c i st. 2; čl. 102 st. 1"
    scope := fun s => s.naturalPerson = true ∧ s.residentInBih = false ∧ s.boughtInBihWithVat = true ∧ s.takenOut = true
    deontic := .duty fun s c => c = .refund → RulebookConditions s }

/-- Every purchase of at most 200 KM that the law covers collides, however complete the papers. -/
theorem collide_up_to_200 (s : Situation) (h : lawRefund.applies s) (hv : s.valueWithVat ≤ 20000) :
    Collide lawRefund rulebookThreshold s := by
  refine ⟨h, Norm.applies_of_no_exceptions rfl ⟨h.1.1, h.1.2.1, h.1.2.2.1, h.1.2.2.2.1⟩, .refund, rfl, ?_⟩
  intro hc
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (hc rfl).2.1 hv)

/-- A visitor living in Austria buys shoes for 150 KM with VAT, takes them home unused the next week, with a form in order,
and sends it back in time. Only the value is missing. -/
def witness : Situation :=
  { naturalPerson := true, residentInBih := false, boughtInBihWithVat := true, takenOut := true, excludedGoods := false
    valueWithVat := 15000, formInOrder := true, outWithinThreeMonths := true, formReturnedInTime := true }

theorem witness_law : lawRefund.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- The value alone decides: the same purchase for 200,01 KM meets the rulebook. -/
theorem only_the_value_fails : RulebookConditions { witness with valueWithVat := 20001 } := by
  simp [RulebookConditions, witness]

theorem unsettled : ¬ Settled lawRefund rulebookThreshold ∧ ¬ Settled rulebookThreshold lawRefund :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-3215.** The witness is a natural person without residence in BiH who bought goods there and took them out, so the law gives the
refund; the goods are worth 150 KM, so the rulebook refuses it. A bylaw does not displace its law. -/
theorem conflict : GenuineConflict lawRefund rulebookThreshold :=
  ⟨witness, collide_up_to_200 witness witness_law (by decide), unsettled⟩

/-- Control: čl. 54 st. 2 read as making the right of st. 1 give way to whatever the Authority prescribes. -/
def ifLawYields : Norm Situation Conduct :=
  { lawRefund with yields := fun src => src.rank = .bylaw }

theorem settled_if_law_yields : Settled rulebookThreshold ifLawYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.law = Rank.bylaw)
  | posterior => cases (h.2.1 : Rank.law = Rank.bylaw)
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3215CrossCheck
