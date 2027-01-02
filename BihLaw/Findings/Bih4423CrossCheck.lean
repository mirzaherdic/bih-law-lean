import BihLaw.Defeasible

/-!
# BIH-4423, cross-check (MH-3957): maintenance aid in Kanton 10 for a carer under 65 (60) who is fit for work

Written from the articles, before the first module was opened.

* Zakon o socijalnoj skrbi (NN HBŽ 5/98, 6/23) čl. 19 st. 1: 'Pravo na pomoć za uzdržavanje može ostvariti samac, član obitelji ili obitelj na način i pod
  uvijetima propisanim ovim i Federalnim Zakonom i to ako nemaju sredstava za uzdržavanje …, a nisu ih u mogućnosti ostvariti svojim radom ili prihodom od
  imovine ili na drugi način.' Čl. 25: no right for who can support themself, will not seek support from who owes it, or has it on another basis. Čl. 27: who
  refuses a job or could earn is taken to support themself. Čl. 28: 'Odredbe iz članka 27. ovoga Zakona ne odnose se na: … osobu koja u obitelji čuva
  invalidnu ili teško oboljelu osobu, ukoliko je utvrđeno da je istoj potrebna tuđa pomoć i njega.'
* FBiH Zakon o osnovama socijalne zaštite … čl. 22 st. 1: 'da su nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad', not enough income, no
  relative able to support. Čl. 23 tač. 7: 'lice koje u porodici njeguje lice sa invaliditetom ili teško oboljelo lice, ukoliko je utvrđeno …'. Čl. 24 st. 1
  asks for the commission's finding on unfitness only for 'lica iz člana 23. tačka 1)'.
* Naputak (NN HBŽ 3/21, 8/21) čl. 3 st. 1: 'Za ostvarivanje prava na pomoć za uzdržavanje potrebna je sljedeća dokumentacija: … 7) dokaz o nesposobnosti za rad
  za osobe mlađe od 65 godina (muškarac) i 60 godina (žena), (rješenje, nalaz i mišljenje o nesposobnosti mjerodavnog povjerenstva)'.

**The weak point.** Item 7 names whom it asks: everyone under the age limit, with no 'ukoliko' (items 3 and 10 have one). That is the reading of `conflict`. But
item 8 ('potvrda o redovitom školovanju') has no condition either and can only be meant for pupils, and by its letter item 7 would ask a commission's finding for a
child of ten, unfit by čl. 30 without one (`letter_reaches_child`). So the list may name each paper for those it concerns: item 7 for who relies on unfitness.
Then nothing collides (`no_conflict_if_only_for_the_unfit`). No clause of the Naputak decides.
-/

namespace BihLaw.Findings.Bih4423CrossCheck

/-- An applicant for maintenance aid who is a citizen of BiH with residence in the canton (čl. 15). -/
structure Applicant where
  age : Nat
  woman : Bool
  /-- A commission or the pension insurance has found the person unfit for work (čl. 30, 31). -/
  foundUnfit : Bool
  /-- Nurses in the family a person with a disability or gravely ill. -/
  carer : Bool
  /-- It is established that the nursed person needs another's help and care. -/
  careNeedEstablished : Bool
  /-- Čl. 19, 20: income below the base; federal čl. 22 st. 1 tač. 2. -/
  lacksMeans : Bool
  /-- Čl. 19: cannot obtain the means by their own work, from property or otherwise. -/
  cannotObtainMeans : Bool
  /-- Čl. 25 second to fourth bullet, čl. 26, 32: support from a relative, a contract, property or another basis is open; federal čl. 22 st. 1 tač. 3. -/
  otherSupport : Bool
  /-- Čl. 27: refused a job offered or has a chance to earn. -/
  couldEarn : Bool
  /-- Čl. 38: in prison, hospital, an institution or otherwise provided for. -/
  paymentStopped : Bool

/-- What the centre does with the application. -/
structure Decision where
  /-- It grants the aid. -/
  grants : Bool
  /-- The file holds the commission's proof of unfitness. -/
  proofOfUnfitness : Bool

def ageLimit (s : Applicant) : Nat := if s.woman then 60 else 65

/-- Čl. 28, fifth bullet; federal čl. 23 tač. 7. -/
def ExemptCarer (s : Applicant) : Prop := s.carer = true ∧ s.careNeedEstablished = true

def law : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi"
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article := "čl. 19, 25, 27, 28" }

def federal : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := "čl. 22 st. 1, čl. 23" }

def instruction : Source :=
  { jurisdiction := .canton "10", rank := .bylaw, act := "Naputak za primjenu Zakona o socijalnoj skrbi"
    gazette := "Narodne novine Hercegbosanske županije 3/21, 8/21", article := "čl. 3 st. 1 tač. 7" }

/-- The federal group of persons unfit for work or prevented from it, as far as the situation shows it: found unfit, over 65, or a carer. (Further persons of
čl. 23, such as children and pregnant women, are left out, which only narrows the norms that refer to it.) -/
def UnfitOrPrevented (s : Applicant) : Prop := s.foundUnfit = true ∨ 65 < s.age ∨ ExemptCarer s

/-- Čl. 19 with 25 to 28, 32 and 38, and with the federal conditions čl. 19 refers to: the aid may be granted. Nothing here asks for unfitness of a carer. -/
def right : Norm Applicant Decision :=
  { source := law
    enacted := 19980405
    scope := fun s => s.lacksMeans = true ∧ s.cannotObtainMeans = true ∧ s.otherSupport = false ∧ s.paymentStopped = false ∧
      (s.couldEarn = false ∨ s.foundUnfit = true ∨ ageLimit s < s.age ∨ ExemptCarer s) ∧ UnfitOrPrevented s
    deontic := .permission fun _ d => d.grants = true }

/-- Federal čl. 22 st. 1 with čl. 23. -/
def federalRight : Norm Applicant Decision :=
  { source := federal
    scope := fun s => UnfitOrPrevented s ∧ s.lacksMeans = true ∧ s.otherSupport = false
    deontic := .permission fun _ d => d.grants = true }

/-- Čl. 3 st. 1 tač. 7 by its letter: for every applicant under the limit the aid needs the commission's proof. -/
def proofDuty : Norm Applicant Decision :=
  { source := instruction
    enacted := 20210430
    scope := fun s => s.age < ageLimit s
    deontic := .duty fun _ d => d.grants = true → d.proofOfUnfitness = true }

/-- A man of 45, fit for work, without means, who nurses his gravely ill wife; her need of care is established. -/
def witness : Applicant :=
  { age := 45, woman := false, foundUnfit := false, carer := true, careNeedEstablished := true, lacksMeans := true
    cannotObtainMeans := true, otherSupport := false, couldEarn := false, paymentStopped := false }

theorem witness_right : right.scope witness :=
  ⟨rfl, rfl, rfl, rfl, Or.inl rfl, Or.inr (Or.inr ⟨rfl, rfl⟩)⟩

theorem witness_proof : proofDuty.scope witness := by
  show (45 : Nat) < 65
  omega

/-- The witness: a fit carer of 45. Čl. 19 and 28 let the centre grant him the aid; the Naputak lets it do so only with a finding that he is unfit, which he
cannot have. A bylaw against its law: no rule reconciles them. -/
theorem conflict : GenuineConflict right proofDuty :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl witness_right, Norm.applies_of_no_exceptions rfl witness_proof,
      ⟨true, false⟩, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same against the federal right. -/
theorem conflict_federal : GenuineConflict federalRight proofDuty :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inr ⟨rfl, rfl⟩), rfl, rfl⟩, Norm.applies_of_no_exceptions rfl witness_proof,
      ⟨true, false⟩, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The letter of item 7 also reaches a child of ten, whom čl. 30 treats as unfit without any finding: a sign against the letter. -/
theorem letter_reaches_child : proofDuty.scope { witness with age := 10 } := by
  show (10 : Nat) < 65
  omega

/-! ## Control: the reading not taken -/

/-- Item 7 as the paper of those whose right rests on unfitness: under the limit and not within another ground. -/
def proofDutyOfUnfit : Norm Applicant Decision :=
  { proofDuty with
    exceptions := [{ source := { law with article := "čl. 28; federal čl. 23 tač. 7, čl. 24 st. 1" }, holds := ExemptCarer }] }

/-- On that reading no exempt carer is asked for the proof, and the claim's situation holds no collision. -/
theorem no_conflict_if_only_for_the_unfit (s : Applicant) (h : ExemptCarer s) :
    ¬ GenuineConflictAt right proofDutyOfUnfit s ∧ ¬ GenuineConflictAt federalRight proofDutyOfUnfit s :=
  have hd : proofDutyOfUnfit.Defeated s := ⟨_, List.mem_singleton.mpr rfl, h⟩
  ⟨not_genuine_of_defeated (Or.inr hd), not_genuine_of_defeated (Or.inr hd)⟩

end BihLaw.Findings.Bih4423CrossCheck
