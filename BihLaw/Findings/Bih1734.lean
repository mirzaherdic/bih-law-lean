import BihLaw.Defeasible

/-!
# BIH-1734 (rejected): the number of a person who lost citizenship: kept as annulled (čl. 24 st. 1) vs deleted within 15 days (čl. 24 st. 2)

State Zakon o jedinstvenom matičnom broju (Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15), in the same words since 32/01:

* čl. 24 st. 1: "Lični podaci lica koje je iz bilo kojeg razloga izgubilo državljanstvo BiH ili stranog državljanina koji je izgubio svoj status prema
  članu 30. ovog zakona brišu se iz evidencije JMB, s tim što se JMB i dalje vodi u centralnoj i lokalnim evidencijama kao poništen."
* čl. 24 st. 2: "U slučaju iz prethodnog stava organ koji donese rješenje … obavještava nadležni organ koji je izdao JMB u roku od 30 dana …
  Nadležni organ briše JMB u roku od 15 dana od dana prijema rješenja i odmah o tome obavještava organ koji je izdao rješenje i lice čiji se JMB
  briše."

Formalized in MH-1270.

**Why the finding is rejected.** St. 2 says who carries out st. 1, by when and whom they inform; 'briše JMB' names that operation.
* St. 2 opens 'U slučaju iz prethodnog stava' and says nothing of what the records then hold. St. 1 does: the personal data go 'iz evidencije', the
  number stays 'u centralnoj i lokalnim evidencijama kao poništen'. St. 2 deletes the number of a person ('lice čiji se JMB briše'), not an entry
  'iz evidencije', words it does not have.
* An annulled number 'se ne može dodijeliti drugom licu' (čl. 28 st. 7), which presupposes that it stays on record.
* The Ministry's rulebook (39/02, 2/09) repeats the two paragraphs side by side as one operation: 'brišu se iz evidencije JMB i JMB se evidentira kao
  poništen' (čl. 22 st. 1), 'izbrisat će JMB u roku od 15 dana' (st. 2, citing čl. 24 of the law).
So one conduct meets both (`not_genuine`). Were st. 2 read as removing the number itself from the records, no conduct would meet both and nothing would
order the paragraphs (`conflict_if_removed`); the finding should then be reopened. The wording is careless, but the text does not require that reading.
-/

namespace BihLaw.Findings.Bih1734

open BihLaw

/-- A person with a number. -/
structure Person where
  /-- lost the citizenship of BiH, or as a foreigner the status of čl. 30 -/
  lostStatus : Bool
  /-- the authority that issued the number has received the decision -/
  decisionReceived : Bool
  deriving DecidableEq, Repr

/-- What the records hold of the number afterwards. -/
inductive Entry where
  | active
  | annulled
  | removed
  deriving DecidableEq, Repr

/-- What the authority does. -/
structure Act where
  personalDataDeleted : Bool
  entry : Entry
  /-- days from the receipt of the decision -/
  day : Nat
  /-- the deciding body and the person are informed at once -/
  informs : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju",
    gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article }

/-- The case of čl. 24: the status is lost and the decision has reached the authority. St. 1 names only the loss; the authority cannot act before it
learns of it, so the receipt is a condition of both norms here. -/
def Case (p : Person) : Prop := p.lostStatus = true ∧ p.decisionReceived = true

/-- Čl. 24 st. 1 (quoted above). Compliant: the personal data deleted, the number kept as annulled. -/
def keptAnnulled : Norm Person Act :=
  { source := src "čl. 24 st. 1"
    scope := Case
    deontic := .duty fun _ a => a.personalDataDeleted = true ∧ a.entry = .annulled }

/-- Čl. 24 st. 2 (quoted above). `means e`: the entry `e` is what 'briše JMB' leaves. Compliant: that, within 15 days, and the notices. -/
def deleted (means : Entry → Prop) : Norm Person Act :=
  { source := src "čl. 24 st. 2"
    scope := Case
    deontic := .duty fun _ a => means a.entry ∧ a.day ≤ 15 ∧ a.informs = true }

/-- The reading adopted: the number is no longer the person's; what the records keep, st. 1 says. -/
def asInSt1 : Entry → Prop := fun e => e ≠ .active

/-- The reading not taken: the number leaves the records. -/
def fromRecords : Entry → Prop := fun e => e = .removed

/-- On day 10 the authority deletes the personal data, marks the number annulled and informs both. -/
def bothMet : Act := { personalDataDeleted := true, entry := .annulled, day := 10, informs := true }

theorem no_collision (p : Person) : ¬ Collide keptAnnulled (deleted asInSt1) p :=
  fun ⟨_, _, h⟩ => h bothMet ⟨⟨rfl, rfl⟩, Entry.noConfusion, by decide, rfl⟩

/-- **The rejection**: the authority can do what both paragraphs ask. -/
theorem not_genuine : ¬ GenuineConflict keptAnnulled (deleted asInSt1) :=
  fun ⟨p, h, _⟩ => no_collision p h

/-- What the finding depends on: were the number removed from the records, the paragraphs could not both be met. -/
theorem conflict_if_removed : GenuineConflict keptAnnulled (deleted fromRecords) :=
  ⟨⟨true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ => Entry.noConfusion (h1.2.symm.trans h2.1)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1734
