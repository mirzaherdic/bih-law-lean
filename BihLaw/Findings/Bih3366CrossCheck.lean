import BihLaw.Defeasible

/-!
# BIH-3366, cross-check (MH-2490): successive carriers chosen by the consignor and bound by one contract

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Zakon o obligacionim odnosima (FBiH; the ekavian text of the corpus, not a gazette page):

* čl. 677 st. 2: "Ako drugi prevozilac od prvog prevozioca preuzme sa pošiljkom i tovarni list, on postaje ugovorna strana u ugovoru o prevozu,
  sa pravima i dužnostima solidarnog dužnika i solidarnog poverioca, čiji su udeli srazmerni njegovom učešću u prevozu."
* čl. 677 st. 3: "Isto važi i kad se za izvršenje prevoza neke pošiljke obaveže jednim istim ugovorom više prevozilaca koji će učestvovati u
  prevozu jedan za drugim."
* čl. 678: "Kad u izvršenju prevoza iste pošiljke učestvuju jedan za drugim nekoliko prevozilaca koje je odredio pošiljalac, svaki od njih
  odgovara samo za svoj deo prevoza."
* čl. 414 st. 1: "Svaki dužnik solidarne obaveze odgovara poveriocu za celu obavezu i poverilac može zahtevati njeno ispunjenje od koga hoće sve
  dok ne bude potpuno ispunjena, …"

**'Isto važi'** in čl. 677 st. 3 takes over the effect of st. 2 (joint and several debtors), not its condition: the consignment note is what
makes a carrier a party in st. 2, the one contract is what does so in st. 3.

**Conditions that cross.** St. 3 asks how the carriers bound themselves (one contract), čl. 678 who chose them (the consignor). Carriers may be
bound by one contract though the first of them picked the others, and a consignor may pick carriers and contract with each apart.

**The other reading.** The two articles stand side by side under the titles 'Kad oni odgovaraju solidarno' and 'Podeljena odgovornost
prevozilaca', so čl. 678 can be read as meant for separate contracts only. Its text has no such condition. `Reading` carries both;
`no_collision_if_separate` shows that the conflict rests on the text as written.

**Not modelled.** An agreement of the parties on the carriers' liability; the situation is one in which the contract is silent.
The internal shares (čl. 677 st. 5) concern the carriers among themselves, not the creditor.
-/

namespace BihLaw.Findings.Bih3366CrossCheck

/-- Which carriers čl. 678 is about. -/
inductive Reading where
  /-- all successive carriers chosen by the consignor -/
  | asWritten
  /-- only those not bound by one and the same contract -/
  | separateContracts
  deriving Repr, DecidableEq

/-- The loss of or damage to one consignment, and one of the carriers from whom the creditor claims. Amounts in fening. -/
structure Claim where
  /-- number of carriers ('više prevozilaca', 'nekoliko prevozilaca') -/
  carriers : Nat
  /-- 'obaveže jednim istim ugovorom' -/
  oneContract : Bool
  /-- 'koji će učestvovati u prevozu jedan za drugim': what the contract provides -/
  agreedSuccessive : Bool
  /-- 'u izvršenju prevoza … učestvuju jedan za drugim': what happens -/
  carrySuccessively : Bool
  /-- 'koje je odredio pošiljalac' -/
  chosenByConsignor : Bool
  /-- the whole damage to the consignment for which the carriage is answerable -/
  damage : Nat
  /-- the damage that arose on this carrier's part of the carriage -/
  damageOnOwnPart : Nat
  /-- what any of the carriers has already paid of it -/
  alreadyPaid : Nat
  /-- čl. 671 st. 1: caused by the entitled person, the consignment's properties or an unforeseeable, unavoidable outside cause -/
  excludedCause : Bool
  /-- čl. 652: a law on this kind of carriage has its own rule -/
  specialCarriageLaw : Bool
  deriving Repr

/-- The amount this carrier answers for to the creditor. -/
abbrev Liability := Nat

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima"
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11"
    article }

/-- Čl. 652 (special rules for single kinds of carriage) and čl. 671 st. 1 (no liability for these causes) limit both articles alike. -/
def common : List (Exception Claim) :=
  [{ source := law "čl. 652", holds := fun s => s.specialCarriageLaw = true },
   { source := law "čl. 671 st. 1", holds := fun s => s.excludedCause = true }]

/-- Čl. 677 st. 3 with st. 2 and čl. 414 st. 1: several carriers, bound by one contract, who will carry one after another; each answers for the
whole obligation until it is met, so for no less than what is still unpaid. -/
def solidary : Norm Claim Liability :=
  { source := law "čl. 677 st. 3"
    scope := fun s => 2 ≤ s.carriers ∧ s.oneContract = true ∧ s.agreedSuccessive = true
    exceptions := common
    deontic := .duty fun s amount => s.damage - s.alreadyPaid ≤ amount }

/-- Čl. 678: several carriers, chosen by the consignor, who carry the same consignment one after another; each answers 'samo za svoj deo
prevoza', so for no more than the damage on its own part. -/
def divided (r : Reading) : Norm Claim Liability :=
  { source := law "čl. 678"
    scope := fun s => 2 ≤ s.carriers ∧ s.carrySuccessively = true ∧ s.chosenByConsignor = true ∧
      (r = .separateContracts → s.oneContract = false)
    exceptions := common
    deontic := .duty fun s amount => amount ≤ s.damageOnOwnPart }

/-- The consignor chooses two carriers and concludes one contract with both; they carry the goods one after the other as agreed. Damage of
10.000 KM arises on the second one's part, nothing is paid yet, and the creditor claims it from the first. -/
def witness : Claim :=
  { carriers := 2, oneContract := true, agreedSuccessive := true, carrySuccessively := true, chosenByConsignor := true
    damage := 1000000, damageOnOwnPart := 0, alreadyPaid := 0, excludedCause := false, specialCarriageLaw := false }

/-- Wherever both articles govern and more is unpaid than arose on this carrier's part, no amount meets both. -/
theorem collide_of (s : Claim) (ha : solidary.applies s) (hb : (divided .asWritten).applies s)
    (h : s.damageOnOwnPart < s.damage - s.alreadyPaid) : Collide solidary (divided .asWritten) s := by
  refine ⟨ha, hb, ?_⟩
  intro amount hc
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h (Nat.le_trans hc.1 hc.2))

theorem collide : Collide solidary (divided .asWritten) witness := by
  refine collide_of witness ⟨⟨by decide, rfl, rfl⟩, ?_⟩ ⟨⟨by decide, rfl, rfl, fun h => by cases h⟩, ?_⟩ (by decide)
  · simp [solidary, common, witness]
  · simp [divided, common, witness]

/-- Neither set of conditions is narrower: carriers bound by one contract but not chosen by the consignor fall only under čl. 677 st. 3, chosen
carriers with a contract each only under čl. 678. -/
theorem crossing : ¬ MoreSpecific solidary (divided .asWritten) ∧ ¬ MoreSpecific (divided .asWritten) solidary := by
  constructor
  · refine not_moreSpecific_of (t := { witness with chosenByConsignor := false }) ⟨by decide, rfl, rfl⟩ ?_
    simp [divided, witness]
  · refine not_moreSpecific_of (t := { witness with oneContract := false }) ⟨by decide, rfl, rfl, fun h => by cases h⟩ ?_
    simp [solidary, witness]

/-- **The conflict.** In `witness` the first carrier is one of several bound by one contract to carry in succession (čl. 677 st. 3), so it answers
for the whole 10.000 KM; it is also one of several successive carriers the consignor chose (čl. 678), so it answers for nothing that arose on the
other's part. -/
theorem conflict : GenuineConflict solidary (divided .asWritten) :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl crossing.1 crossing.2
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: if čl. 678 is only about carriers with separate contracts, the two articles never govern one situation. -/
theorem no_collision_if_separate (s : Claim) : ¬ Collide solidary (divided .separateContracts) s := by
  intro hc
  have h1 : s.oneContract = true := hc.1.1.2.1
  have h2 : s.oneContract = false := hc.2.1.1.2.2.2 rfl
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3366CrossCheck
