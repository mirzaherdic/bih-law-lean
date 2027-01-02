import BihLaw.Defeasible

/-!
# BIH-2278, cross-check (MH-2100)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Act: Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine
(49/06, 51/09), čl. 1–23, 33–61.

**Claim.** A municipal budget under arbitration and under review at once: carried out until the arbitral decision
(čl. 19 st. 4), not carried out until the review is done (čl. 20 st. 2).

## Readings

* *The budget is an 'odluka ili akt'* of čl. 20: the council adopts it (čl. 13 st. 2, 18 st. 1), and čl. 20 excepts no
  act. Čl. 13 st. 3 makes the councillors answer for the lawfulness of every act of the council.
* *Two grounds.* Arbitration is asked because an item 'može ugroziti funkcioniranje' of the municipality; review because
  the act is thought unconstitutional or unlawful. One budget can give both grounds, and neither article excludes the
  other. So the conditions cross and *lex specialis* does not order them (`conflict`).
* *What 'budžet se izvršava' says.* Read as a command it collides with 'neće izvršiti'. Read as a rule on the effect of
  the arbitration alone (asking for it stops nothing), it leaves a stay under another article untouched and nothing
  collides (`no_collision_if_only_effect_of_arbitration`).
* *Čl. 19 as the only remedy against a budget.* If čl. 19 took budgets out of čl. 20, nothing would collide either
  (`no_collision_if_budgets_excepted`). No words say so, and čl. 19 does not deal with unlawfulness.
-/

namespace BihLaw.Findings.Bih2278CrossCheck

def zpls (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

/-- Who asks for the arbitration or the review. -/
inductive Podnosilac where
  | nacelnik
  | vijece
  | trecinaVijecnika
  | drugi
  deriving DecidableEq, Repr

/-- A request: who made it, and how many days after the act was passed. -/
structure Zahtjev where
  podnosilac : Podnosilac
  dan : Nat
  deriving DecidableEq, Repr

/-- An act of a municipality on a given day, with the procedures open against it. -/
structure Stanje where
  /-- The act is the budget adopted by the council (čl. 18 st. 1). -/
  usvojeniBudzet : Bool
  /-- Published in the official journal, so in force (čl. 18 st. 4). -/
  objavljen : Bool
  /-- Who passed the act. -/
  donosilac : Podnosilac
  /-- Request for arbitration over an item that may endanger the working of the municipality (čl. 19 st. 1). -/
  arbitraza : Option Zahtjev
  /-- 'Do donošenja arbitražne odluke': the arbitral decision has been made. -/
  arbitraznaOdluka : Bool
  /-- Request for review of an act thought unconstitutional or unlawful (čl. 20 st. 1). -/
  preispitivanje : Option Zahtjev
  /-- The body has reviewed the act and told the other one its decision (čl. 20 st. 2). -/
  odlukaOPreispitivanju : Bool

inductive Postupanje where
  | izvrsava
  | neIzvrsava
  deriving DecidableEq, Repr

/-- Čl. 19 st. 1: "Ukoliko načelnik/ca, vijeće ili jedna trećina vijećnika smatraju da usvojeni budžet u određenoj
poziciji može ugroziti funkcioniranje jedinice lokalne samouprave, mogu u roku od sedam dana tražiti arbitražu." -/
def arbitrazaTrazena (s : Stanje) : Prop :=
  ∃ z, s.arbitraza = some z ∧ z.podnosilac ≠ .drugi ∧ z.dan ≤ 7

/-- Čl. 20 st. 1: "Vijeće, odnosno, načelnik/ca može u roku od tri dana nakon donošenja odluke zatražiti da vijeće,
odnosno načelnik/ca preispita odluku ili akt koji smatra neustavnim ili nezakonitim." The council asks the mayor about
the mayor's act, the mayor the council about the council's. -/
def preispitivanjeTrazeno (s : Stanje) : Prop :=
  ∃ z, s.preispitivanje = some z ∧ z.dan ≤ 3 ∧
    ((z.podnosilac = .nacelnik ∧ s.donosilac = .vijece) ∨ (z.podnosilac = .vijece ∧ s.donosilac = .nacelnik))

/-- Čl. 19 st. 4: "Do donošenja arbitražne odluke budžet se izvršava." Čl. 18 st. 4: "Budžet stupa na snagu nakon
objavljivanja u službenom glasilu jedinice lokalne samouprave." -/
def izvrsavanje : Norm Stanje Postupanje :=
  { source := zpls "čl. 19 st. 4 (with st. 1, čl. 18 st. 4)",
    enacted := 20060907,
    scope := fun s => s.usvojeniBudzet = true ∧ s.objavljen = true ∧ arbitrazaTrazena s ∧ s.arbitraznaOdluka = false,
    deontic := .duty fun _ c => c = .izvrsava }

/-- Čl. 20 st. 2: "U slučaju iz prethodnog stava nadležni organ dužan je preispitati svoju odluku, odnosno akt u roku od
30 dana i obavijestiti vijeće, odnosno načelnika o svojoj odluci do kada se taj akt neće izvršiti." -/
def zastoj : Norm Stanje Postupanje :=
  { source := zpls "čl. 20 st. 2 (with st. 1)",
    enacted := 20060907,
    scope := fun s => preispitivanjeTrazeno s ∧ s.odlukaOPreispitivanju = false,
    deontic := .duty fun _ c => c = .neIzvrsava }

def witness : Stanje :=
  { usvojeniBudzet := true, objavljen := true, donosilac := .vijece,
    arbitraza := some ⟨.trecinaVijecnika, 5⟩, arbitraznaOdluka := false,
    preispitivanje := some ⟨.nacelnik, 2⟩, odlukaOPreispitivanju := false }

theorem witness_izvrsavanje : izvrsavanje.scope witness :=
  ⟨rfl, rfl, ⟨_, rfl, by decide, by decide⟩, rfl⟩

theorem witness_zastoj : zastoj.scope witness :=
  ⟨⟨_, rfl, by decide, Or.inl ⟨rfl, rfl⟩⟩, rfl⟩

/-- A budget under arbitration only. -/
def samoArbitraza : Stanje := { witness with preispitivanje := none }

/-- An act under review that is no budget. -/
def drugiAkt : Stanje := { witness with usvojeniBudzet := false, arbitraza := none }

/-- The council adopts and publishes the budget. Two days later the mayor asks it to review the budget as unlawful; five
days after the adoption a third of the councillors ask for arbitration because an item endangers the municipality's work.
Neither procedure has ended. By čl. 19 st. 4 the budget is carried out, by čl. 20 st. 2 it is not. The conditions cross,
both norms are of one act and no clause orders them. -/
theorem conflict : GenuineConflict izvrsavanje zastoj := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_izvrsavanje,
    Norm.applies_of_no_exceptions rfl witness_zastoj, ?_⟩, ?_⟩
  · intro c ⟨h₁, h₂⟩
    exact Postupanje.noConfusion (Eq.trans (Eq.symm h₁) h₂)
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := samoArbitraza) ⟨rfl, rfl, ⟨_, rfl, by decide, by decide⟩, rfl⟩ ?_)
      (not_moreSpecific_of (t := drugiAkt) ⟨⟨_, rfl, by decide, Or.inl ⟨rfl, rfl⟩⟩, rfl⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro ⟨⟨_, h, _⟩, _⟩
      cases h
    · intro h
      cases h.1

/-! ## Controls: the readings not taken -/

/-- Čl. 19 st. 4 as a rule on the effect of the arbitration only: the budget is carried out unless another provision
stops it. -/
def izvrsavanjeUcinakArbitraze : Norm Stanje Postupanje :=
  { izvrsavanje with exceptions := [{ source := zpls "čl. 20 st. 2", holds := zastoj.scope }] }

theorem no_collision_if_only_effect_of_arbitration (s : Stanje) : ¬ Collide izvrsavanjeUcinakArbitraze zastoj s :=
  fun h => h.1.2 _ (List.mem_cons_self ..) h.2.1.1

/-- Čl. 20 if čl. 19 were the only way to challenge an adopted budget. -/
def zastojBezBudzeta : Norm Stanje Postupanje :=
  { zastoj with exceptions := [{ source := zpls "čl. 19", holds := fun s => s.usvojeniBudzet = true }] }

theorem no_collision_if_budgets_excepted (s : Stanje) : ¬ Collide izvrsavanje zastojBezBudzeta s :=
  fun h => h.2.1.2 _ (List.mem_cons_self ..) h.1.1.1

end BihLaw.Findings.Bih2278CrossCheck
