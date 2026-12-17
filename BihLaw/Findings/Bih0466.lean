import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0466: withholding tax the payer bore at its own expense: a non-deductible expense without exception (FBiH Zakon o porezu na dobit čl. 9 st. 1 tač. e) vs a deductible expense where the recipient's state has no double-tax treaty with BiH (Pravilnik o primjeni Zakona o porezu na dobit čl. 27 st. 4)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation, compared with the Government's copies of 15/16 and 15/20; 15/20 changed čl. 16, 18, 19 and 49 only)
and the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH
88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26; the Tax Administration's
consolidation of 3 June 2026, corrected after a comparison with 88/16 and the eleven amending rulebooks), adopted under
čl. 60 st. 1 of the law. The amending rulebooks change none of čl. 27 (`meta.json`: the edits listed touch čl. 4, 26,
47, 89, 105, 107, 110 and 114), so čl. 27 st. 4 is the 88/16 text, in force since the eighth day after its publication
in 2016 (čl. 126). Formalized in MH-553.

Law čl. 8: 'Za utvrđivanje porezne osnovice priznaju se svi rashodi … ukoliko nije drugačije propisano ovim zakonom.'
čl. 9 st. 1: 'Porezno nepriznatim rashodima smatraju se: … e) porez po odbitku koji je obračunat i plaćen na vlastiti
teret isplatioca;'. čl. 38 st. 1 tač. d: withholding tax on 'naknada za upravljačke, tehničke i obrazovne usluge
(uključujući … konzalting usluge)' paid to a non-resident; st. 4: the resident payer computes and withholds it 'uime
nerezidenta'; st. 7: rate 10%, lower only 'u slučaju primjene Ugovora o izbjegavanju dvostrukog oporezivanja'.
Rulebook čl. 27 (title 'Porezi kao porezno nepriznati rashodi'), st. 4: 'Porez po odbitku koji je porezni obveznik
obračunao i platio na svoj teret, a s državom primatelja prihoda ne postoji Ugovor o izbjegavanju dvostrukog
oporezivanja, tako obračunat i plaćen porez po odbitku predstavlja porezno priznat rashod.'

Modelling choices.
* Situation: one payment by an FBiH taxpayer to a non-resident on which withholding tax is due under čl. 38; whether
  the payer computed and paid that tax at its own expense (grossed up, not withheld from the recipient); whether the
  recipient's state has a double-tax treaty with BiH. Conduct: whether the taxpayer treats that tax as a recognised
  (deductible) expense in its tax balance.
* Law čl. 9 st. 1 tač. e is a duty: such tax is not recognised, so the taxpayer must add it back (not deduct it). Its
  words have no condition about treaties, and čl. 8's 'ukoliko nije drugačije propisano ovim zakonom' gives way only to
  the law itself.
* Rulebook čl. 27 st. 4 is a permission: 'predstavlja porezno priznat rashod' lets the taxpayer deduct the tax (čl. 8 of
  the law: recognised expenses enter the base).
* The narrow reading of the law's 'na vlastiti teret isplatioca' as only the tax the payer failed to withhold (the case
  of rulebook čl. 27 st. 3, which the rulebook itself keeps non-deductible) is not followed: the law's words cover any
  withholding tax computed and paid at the payer's expense, and st. 4 describes exactly such tax ('obračunao i platio na
  svoj teret').
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0466

/-- A payment by an FBiH taxpayer to a non-resident, as it appears in the payer's tax balance. -/
structure Payment where
  /-- Withholding tax is due on the payment under law čl. 38 (e.g. a consulting fee, st. 1 tač. d). -/
  withholdingDue : Bool
  /-- The payer computed and paid the withholding tax at its own expense ('na vlastiti teret isplatioca'). -/
  paidAtOwnExpense : Bool
  /-- A double-tax treaty exists between BiH and the recipient's state. -/
  treaty : Bool
  deriving Repr

/-- How the payer treats the withholding tax in its tax balance. -/
structure Treatment where
  /-- It treats the tax as a recognised (deductible) expense. -/
  deducts : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Law čl. 9 st. 1 tač. e: "Porezno nepriznatim rashodima smatraju se: … e) porez po odbitku koji je obračunat i
plaćen na vlastiti teret isplatioca;"

Conditions encoded: withholding tax due on a payment (čl. 38), computed and paid at the payer's own expense. No other
condition. Compliant: the tax is not deducted. -/
def nonDeductible : Norm Payment Treatment :=
  { source := lawSrc "čl. 9 st. 1 tač. e"
    scope := fun p => p.withholdingDue = true ∧ p.paidAtOwnExpense = true
    deontic := .duty fun _ t => t.deducts = false }

/-- Rulebook čl. 27 st. 4: "Porez po odbitku koji je porezni obveznik obračunao i platio na svoj teret, a s državom
primatelja prihoda ne postoji Ugovor o izbjegavanju dvostrukog oporezivanja, tako obračunat i plaćen porez po odbitku
predstavlja porezno priznat rashod."

Conditions encoded: withholding tax due, computed and paid at the taxpayer's own expense, no treaty with the
recipient's state. Allowed: deducting it. -/
def deductibleWithoutTreaty : Norm Payment Treatment :=
  { source := rulebookSrc "čl. 27 st. 4"
    scope := fun p => p.withholdingDue = true ∧ p.paidAtOwnExpense = true ∧ p.treaty = false
    deontic := .permission fun _ t => t.deducts = true }

/-- Witness: a consulting fee paid net to a company resident in a state without a treaty with BiH, the 10 %
withholding tax borne by the FBiH payer. -/
def witness : Payment := { withholdingDue := true, paidAtOwnExpense := true, treaty := false }

theorem collide : Collide deductibleWithoutTreaty nonDeductible witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: an FBiH company pays a consulting fee (law čl. 38 st. 1 tač. d) to a company resident in a
state with which BiH has no double-tax treaty. By contract the fee is paid net; the FBiH company computes the 10 %
withholding tax (čl. 38 st. 7) on the grossed-up amount and pays it at its own expense. Rulebook čl. 27 st. 4 lets it
treat that tax as a recognised expense in its tax balance; law čl. 9 st. 1 tač. e makes it a non-recognised expense,
to be added back. The rulebook allows what the law forbids. It is a bylaw of the law and neither yields, so no
reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict deductibleWithoutTreaty nonDeductible :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: where the recipient's state has a treaty with BiH, the rulebook's paragraph does not govern and nothing
collides; the collision is confined to treaty-less states. -/
theorem no_collision_with_treaty (p : Payment) (h : p.treaty = true) :
    ¬ Collide deductibleWithoutTreaty nonDeductible p := by
  intro ⟨⟨⟨_, _, ht⟩, _⟩, _, _⟩
  rw [h] at ht
  exact Bool.noConfusion ht

/-- Control: tax the payer withheld from the recipient (not borne at its own expense) is under neither provision. -/
theorem no_collision_if_withheld (p : Payment) (h : p.paidAtOwnExpense = false) :
    ¬ Collide deductibleWithoutTreaty nonDeductible p := by
  intro ⟨⟨⟨_, ho, _⟩, _⟩, _, _⟩
  rw [h] at ho
  exact Bool.noConfusion ho

end BihLaw.Findings.Bih0466
