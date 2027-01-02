import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2922 (rejected): carrying a category B weapon without any document in Bosansko-podrinjski kanton: a fine of 1.000 to 3.000 KM (čl. 74 st. 1 tač. a) vs 500 to 1.000 KM (čl. 75 st. 1 tač. e with čl. 34 st. 1)

Decided in MH-2045: settled by *lex specialis*, čl. 74 st. 1 tač. a prevails.

Zakon o nabavljanju, držanju i nošenju oružja i municije (Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23), printed in
Cyrillic, transliterated here. Čl. 74 st. 1: 'Novčanom kaznom od 1.000,00 do 3.000,00 KM kazniće se za prekršaj: a) ko bez odobrenja nabavi, drži ili
nosi vatreno oružje kategorije B (član 10. ovog Zakona)'. Čl. 75 st. 1: 'Novčanom kaznom od 500,00 do 1.000,00 KM kazniće se za prekršaj: … e) ko
postupi protivno odredbama člana 34. ovog Zakona'. Čl. 34 st. 1: 'Oružje kategorije B se ne smije nositi bez oružnog lista.'

Modelling choices.
* Situation: a natural person (the headings of both articles) who carries a category B weapon. Every item of category B is a firearm (čl. 6 tač. b:
  'vatreno oružje' in items 1 to 12, combined weapons with barrels in item 13), so 'vatreno' adds no condition.
* **'Odobrenje' is the approval to acquire.** Tač. a cites čl. 10, which knows only that approval ('samo na osnovu odobrenja nadležne policijske uprave').
  Čl. 8 st. 1 lists it ('odobrenje za nabavljanje oružja') apart from the 'oružni list', and the penal items write 'oružni list' where they mean
  that document (čl. 74 st. 1 tač. e and o; čl. 75 st. 1 tač. b and g). A natural person gets no other approval for a category B weapon (čl. 26 st. 3).
* **Tač. a does not reach a carrier with a licence.** 'Oružni list' is the document 'na osnovu koje se drži i nosi oružje u skladu s ovim Zakonom' (čl. 5
  tač. b item 24), and the act issues it also to persons who never had an approval to acquire: a second user of a hunting or sports weapon (čl. 27
  st. 4) and an heir (čl. 49 st. 7). On its letters tač. a would punish them for carrying as the act allows. So the absence of a licence is a condition of
  the carrying limb. An inference from those articles; the letters alone are the control `genuine_if_letters_only`.
* So tač. a is the case without approval and without licence, and čl. 34 st. 1 every case without licence. What is left to čl. 75 tač. e is the person
  who acquired the weapon lawfully and carries it before the licence is issued (čl. 26 st. 1): the lighter breach, with the lighter fine.
* The item on čl. 34 covers the breaches of several paragraphs; they are different facts, and the one compared is st. 1.
-/

namespace BihLaw.Findings.Bih2922

structure Case where
  /-- A natural person (headings of čl. 74 and 75). -/
  naturalPerson : Bool
  /-- Carries a category B weapon. -/
  carriesB : Bool
  /-- Was issued the approval to acquire it (čl. 10 st. 1, čl. 20 st. 1). -/
  approval : Bool
  /-- Was issued a licence ('oružni list') for it (čl. 26 st. 3, čl. 27). -/
  licence : Bool
  /-- Carries it under a rule of its own: a guard (čl. 34 st. 7), a member with the certificate of a shooting club (čl. 39 st. 3, 5), or an officer
  outside the act (čl. 2 st. 3). -/
  specialRule : Bool
  /-- The court mitigates the fine (FBiH Zakon o prekršajima čl. 19). -/
  mitigated : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Закон о набављању, држању и ношењу оружја и муниције"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article }

def specialCarriers : Exception Case :=
  { source := src "čl. 2 st. 3, čl. 34 st. 7, čl. 39 st. 3 i 5", holds := fun s => s.specialRule = true }

/-- Čl. 74 st. 1 tač. a, the limb 'nosi': a natural person carries a category B weapon without the approval to acquire it and without a licence. Allowed:
a fine of 1.000 to 3.000 KM. -/
def itemA : Norm Case Nat :=
  { source := src "čl. 74 st. 1 tač. a"
    scope := fun s => s.naturalPerson = true ∧ s.carriesB = true ∧ s.approval = false ∧ s.licence = false
    exceptions := [specialCarriers]
    deontic := .permission fun _ c => 1000 ≤ c ∧ c ≤ 3000 }

/-- Čl. 75 st. 1 tač. e with čl. 34 st. 1: a natural person carries a category B weapon without a licence. Compliant: a fine of 500 to 1.000 KM, or a
mitigated one from 30 KM (Zakon o prekršajima čl. 19, čl. 22 st. 4). -/
def itemE : Norm Case Nat :=
  { source := src "čl. 75 st. 1 tač. e, čl. 34 st. 1"
    scope := fun s => s.naturalPerson = true ∧ s.carriesB = true ∧ s.licence = false
    exceptions := [specialCarriers]
    deontic := .duty fun s c => (500 ≤ c ∨ (s.mitigated = true ∧ 30 ≤ c)) ∧ c ≤ 1000 }

/-- A person stopped in the street with a pistol and no document at all. -/
def witness : Case :=
  { naturalPerson := true, carriesB := true, approval := false, licence := false, specialRule := false, mitigated := false }

theorem witness_ordinary : ∀ e ∈ [specialCarriers], ¬ e.holds witness := by
  intro e he
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.noConfusion

/-- The ranges collide: 2.000 KM is allowed by the first and above the ceiling of the second. (As two duties they would meet at 1.000 KM.) -/
theorem collide : Collide itemA itemE witness :=
  ⟨⟨⟨rfl, rfl, rfl, rfl⟩, witness_ordinary⟩, ⟨⟨rfl, rfl, rfl⟩, witness_ordinary⟩,
    2000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- Who has the approval and no licence yet: under čl. 75 tač. e alone. -/
def approvedOnly : Case := { witness with approval := true }

/-- *Lex specialis*: every case of tač. a is a case of čl. 34 st. 1, and not the reverse. -/
theorem settled : Settled itemA itemE :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, h.2.2.2⟩, approvedOnly, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict itemA itemE :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls: the readings not taken -/

/-- Tač. a by its letters: without the approval, whether or not there is a licence. -/
def itemALetters : Norm Case Nat :=
  { itemA with scope := fun s => s.naturalPerson = true ∧ s.carriesB = true ∧ s.approval = false }

/-- By the letters the conditions cross (an heir with a licence; a buyer with an approval only) and the conflict is genuine. -/
theorem genuine_if_letters_only : GenuineConflict itemALetters itemE :=
  ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, witness_ordinary⟩, collide.2.1, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with licence := true }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := approvedOnly) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Tač. a if 'odobrenje' meant, for carrying, the licence itself. -/
def itemALicence : Norm Case Nat :=
  { itemA with scope := itemE.scope }

/-- Then the two items have the same conditions and the conflict is genuine. -/
theorem genuine_if_approval_means_licence : GenuineConflict itemALicence itemE :=
  ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, witness_ordinary⟩, collide.2.1, collide.2.2⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- One fine for each item, were they two misdemeanours (Zakon o prekršajima čl. 24). -/
structure Fines where
  underA : Nat
  underE : Nat

def itemAOwn : Norm Case Fines :=
  { source := itemA.source, scope := itemA.scope, exceptions := itemA.exceptions
    deontic := .duty fun s f => (1000 ≤ f.underA ∨ (s.mitigated = true ∧ 30 ≤ f.underA)) ∧ f.underA ≤ 3000 }

def itemEOwn : Norm Case Fines :=
  { source := itemE.source, scope := itemE.scope, exceptions := itemE.exceptions
    deontic := .duty fun s f => (500 ≤ f.underE ∨ (s.mitigated = true ∧ 30 ≤ f.underE)) ∧ f.underE ≤ 1000 }

/-- Then each range bounds its own fine and nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide itemAOwn itemEOwn s :=
  fun h => h.2.2 ⟨2000, 500⟩ ⟨⟨Or.inl (by decide), by decide⟩, Or.inl (by decide), by decide⟩

end BihLaw.Findings.Bih2922
