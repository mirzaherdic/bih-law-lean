import BihLaw.Defeasible

/-!
# BIH-2945, cross-check (MH-3978)

Second formalization, made from the claim and the law alone (`docs/method/cross-check.md`).

Weapons law of Srednjobosanski kanton. Čl. 27 st. 8 and čl. 29 st. 12 are one sentence, printed twice: 'Ne smije se osposobljavati
vatreno oružje koje je onesposobljeno za upotrebu.' Čl. 73 st. 1 tač. c fines a natural person who breaks the first with 100 to
500 KM, čl. 74 st. 1 tač. e one who breaks the second with 50 to 500 KM.

One prohibition stated twice is one rule, and its breach one misdemeanour (an inference; `no_collision_if_two`). Tač. e lists
paragraphs of čl. 29 that are different duties (reporting a sale, registering an exchange, reactivation), so the one on
reactivation is compared, not the list (`settled_if_list_whole`). Čl. 27 is headed by old and trophy weapons, but st. 8 names any
deactivated firearm, where st. 5 and 7 of the same article say that they mean the weapons held under its approval
(`settled_if_collections_only`).
-/

namespace BihLaw.Findings.Bih2945CrossCheck

/-- What a natural person did. -/
structure Case where
  /-- A natural person, no legal person, its responsible person or craftsman (those are in čl. 75). -/
  naturalPerson : Bool
  /-- Made a firearm fit for use that had been deactivated. -/
  reactivated : Bool
  /-- The weapon was held under the approval for old or trophy weapons (čl. 27 st. 1). -/
  heldAsCollection : Bool
  /-- Broke another paragraph that čl. 74 st. 1 tač. e names: čl. 29 st. 4, 5, 6, 8, 9 or 11. -/
  brokeOtherParagraphOf29 : Bool
  /-- Mitigating circumstances that let the court go below the least fine (FBiH Zakon o prekršajima čl. 19). -/
  mitigating : Bool

/-- The fine imposed for the act, in fening. -/
abbrev Fine := Nat

def act (article : String) : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .law
  act := "Zakon o nabavci, držanju i nošenju oružja i municije"
  gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22"
  article := article

/-- Čl. 73 st. 1: 'Novčanom kaznom u iznosu od 100,00 KM do 500,00 KM kaznit će se za prekršaj fizičko lice: … c) ako osposobi za
upotrebu vatreno oružje koje je bilo onesposobljeno [stav (8) člana 27. ovoga zakona]'. -/
def heavier : Norm Case Fine where
  source := act "čl. 73 st. 1 tač. c; čl. 27 st. 8"
  scope := fun s => s.naturalPerson = true ∧ s.mitigating = false ∧ s.reactivated = true
  deontic := .duty fun _ f => 10000 ≤ f ∧ f ≤ 50000

/-- Čl. 74 st. 1: 'Novčanom kaznom u iznosu od 50,00 KM do 500,00 KM kaznit će se za prekršaj fizičko lice: … e) ako postupi
protivno odredbama stavova (4), (5), (6), (8), (9), (11) i (12) člana 29.' The court may choose any fine in the range. -/
def lighter : Norm Case Fine where
  source := act "čl. 74 st. 1 tač. e; čl. 29 st. 12"
  scope := fun s => s.naturalPerson = true ∧ s.mitigating = false ∧ s.reactivated = true
  deontic := .permission fun _ f => 5000 ≤ f ∧ f ≤ 50000

/-- Someone makes a deactivated rifle from the family fit to fire again; no mitigating circumstances. -/
def witness : Case := ⟨true, true, false, false, false⟩

/-- The person of `witness` may be fined 60 KM under čl. 74, which čl. 73 does not allow for the same act. The two points punish the
breach of one prohibition by one act of one offender, so their conditions are the same, and no words order them. -/
theorem conflict : GenuineConflict heavier lighter :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      6000, ⟨by decide, by decide⟩, by simp⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-- Control: a fine from 100 KM up is inside both ranges; the collision is about fines of 50 to less than 100 KM. -/
theorem shared_range (f : Fine) (h : 10000 ≤ f ∧ f ≤ 50000) : 5000 ≤ f ∧ f ≤ 50000 :=
  ⟨Nat.le_trans (by decide) h.1, h.2⟩

/-- The reading not taken: tač. e is compared whole, with all the paragraphs it names. The point on reactivation alone is then
narrower, and the 100 KM prevail. -/
def lighterWhole : Norm Case Fine :=
  { lighter with scope := fun s => s.naturalPerson = true ∧ s.mitigating = false ∧
      (s.reactivated = true ∨ s.brokeOtherParagraphOf29 = true) }

theorem settled_if_list_whole : Settled heavier lighterWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, Or.inl h.2.2⟩, ⟨true, false, false, true, false⟩, ⟨rfl, rfl, Or.inr rfl⟩,
      fun h => Bool.noConfusion h.2.2⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

/-- The reading not taken: čl. 27 st. 8 is only about old and trophy weapons held under čl. 27. Its point is then narrower. -/
def heavierCollections : Norm Case Fine :=
  { heavier with scope := fun s => heavier.scope s ∧ s.heldAsCollection = true }

theorem settled_if_collections_only : Settled heavierCollections lighter :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, witness, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

/-- The reading not taken: two misdemeanours, each with a fine of its own before the single one is fixed (FBiH Zakon o
prekršajima čl. 24 st. 1). One fine in each range keeps both. -/
theorem no_collision_if_two : ∃ first second : Fine,
    (10000 ≤ first ∧ first ≤ 50000) ∧ (5000 ≤ second ∧ second ≤ 50000) :=
  ⟨10000, 5000, by decide, by decide⟩

end BihLaw.Findings.Bih2945CrossCheck
