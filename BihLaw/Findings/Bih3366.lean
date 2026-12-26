import BihLaw.Defeasible

/-!
# BIH-3366: successive carriers chosen by the consignor and bound by one contract

FBiH Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11;
the corpus text is ekavian and not a gazette page).

* čl. 677 st. 2: "Ako drugi prevozilac od prvog prevozioca preuzme sa pošiljkom i tovarni list, on postaje ugovorna strana u
  ugovoru o prevozu, sa pravima i dužnostima solidarnog dužnika …"
* čl. 677 st. 3: "Isto važi i kad se za izvršenje prevoza neke pošiljke obaveže jednim istim ugovorom više prevozilaca koji će
  učestvovati u prevozu jedan za drugim."
* čl. 414 st. 1: "Svaki dužnik solidarne obaveze odgovara poveriocu za celu obavezu …"
* čl. 678: "Kad u izvršenju prevoza iste pošiljke učestvuju jedan za drugim nekoliko prevozilaca koje je odredio pošiljalac, svaki
  od njih odgovara samo za svoj deo prevoza."

Čl. 677 st. 3 asks for one contract and not who chose the carriers; čl. 678 asks who chose them and not how many contracts there
are. Neither excepts the other. What `odredio` means is left open by the text: `no_conflict_if_separate_contracts` and
`settled_if_one_contract_is_choice` show the two readings on which nothing remains.
-/

namespace BihLaw.Findings.Bih3366

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- Damage to a consignment for which the carriers are answerable (čl. 671); the entitled person claims all of it from one of
them. The contract itself says nothing on how the carriers' liability is divided. -/
structure Carriage where
  /-- Several carriers take part 'jedan za drugim' (both articles). -/
  successive : Bool
  /-- They bound themselves 'jednim istim ugovorom' (čl. 677 st. 3). -/
  oneContract : Bool
  /-- They are carriers 'koje je odredio pošiljalac' (čl. 678). -/
  chosenByConsignor : Bool
  /-- A law on this kind of carriage provides otherwise (čl. 652). -/
  specialLaw : Bool
  /-- The whole damage, in fening. -/
  damage : Nat
  /-- The damage on the part of the carriage done by the carrier sued, in fening. -/
  ownPart : Nat
  deriving Repr

/-- The sum, in fening, that the carrier sued is held to owe. -/
abbrev Award := Nat

/-- Čl. 652: the chapter applies 'ako zakonom za pojedine vrste nije drukčije određeno'. -/
def specialLawException : Exception Carriage :=
  { source := zoo "čl. 652", holds := fun s => s.specialLaw = true }

/-- Čl. 677 st. 3 with st. 2 and čl. 414 st. 1: successive carriers bound by one contract each owe the whole. -/
def joint : Norm Carriage Award :=
  { source := zoo "čl. 677 st. 3"
    scope := fun s => s.successive = true ∧ s.oneContract = true
    exceptions := [specialLawException]
    deontic := .duty fun s a => a = s.damage }

/-- Čl. 678: successive carriers the consignor chose each answer 'samo za svoj deo prevoza'. -/
def ownPartOnly : Norm Carriage Award :=
  { source := zoo "čl. 678"
    scope := fun s => s.successive = true ∧ s.chosenByConsignor = true
    exceptions := [specialLawException]
    deontic := .duty fun s a => a = s.ownPart }

/-- A consignor picks a carrier for each of three legs and signs one contract with all three. Goods worth 10,000 KM are lost on
the second leg, and the consignor claims them from the first carrier. -/
def witness : Carriage :=
  { successive := true, oneContract := true, chosenByConsignor := true, specialLaw := false, damage := 1000000, ownPart := 0 }

theorem applies_of {n : Norm Carriage Award} {s : Carriage} (hn : n.exceptions = [specialLawException])
    (h : n.scope s) (hl : s.specialLaw = false) : n.applies s := by
  refine ⟨h, ?_⟩
  rw [hn]
  intro e he hs
  cases List.mem_singleton.1 he
  exact Bool.noConfusion (hl.symm.trans hs)

/-- The conditions cross, in one act and without a clause on priority. -/
theorem unsettled : ¬ Settled joint ownPartOnly ∧ ¬ Settled ownPartOnly joint :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with chosenByConsignor := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
    (not_moreSpecific_of (t := { witness with oneContract := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two articles collide for every such carriage in which part of the damage arose with another carrier. -/
theorem genuine_at (s : Carriage) (h1 : s.successive = true) (h2 : s.oneContract = true) (h3 : s.chosenByConsignor = true)
    (hl : s.specialLaw = false) (hd : s.ownPart < s.damage) : GenuineConflictAt joint ownPartOnly s :=
  ⟨⟨applies_of rfl ⟨h1, h2⟩ hl, applies_of rfl ⟨h1, h3⟩ hl,
    fun _ h => Nat.ne_of_lt hd (h.2.symm.trans h.1)⟩, unsettled⟩

/-- In the witness one contract binds all three carriers (čl. 677 st. 3: the first owes 10,000 KM), and the consignor chose them
(čl. 678: the first owes nothing for the second leg). -/
theorem conflict : GenuineConflict joint ownPartOnly :=
  ⟨witness, genuine_at witness rfl rfl rfl rfl (by decide)⟩

/-! ## The readings on which no conflict remains -/

/-- Čl. 678 if 'koje je odredio pošiljalac' meant only carriers engaged by separate contracts. -/
def ownPartSeparate : Norm Carriage Award :=
  { ownPartOnly with scope := fun s => ownPartOnly.scope s ∧ s.oneContract = false }

theorem no_conflict_if_separate_contracts : ¬ GenuineConflict joint ownPartSeparate := by
  intro ⟨_, h⟩
  exact Bool.noConfusion (h.1.1.1.2.symm.trans h.1.2.1.1.2)

/-- Čl. 678 if every consignor who signs one contract with several carriers had thereby chosen them. -/
def ownPartWide : Norm Carriage Award :=
  { ownPartOnly with scope := fun s => s.successive = true ∧ (s.chosenByConsignor = true ∨ s.oneContract = true) }

/-- Then čl. 677 st. 3 would be the narrower rule and prevail. -/
theorem settled_if_one_contract_is_choice : Settled joint ownPartWide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inr h.2⟩, { witness with oneContract := false }, ⟨rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3366
