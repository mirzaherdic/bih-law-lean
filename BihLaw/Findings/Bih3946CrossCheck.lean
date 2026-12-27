import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3946, cross-check (MH-2641)

Second formalization, written without reading `BihLaw.Findings.Bih3946` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law.** Закон о парничном поступку (Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13,
109/21, 27/24, 29/26):

* čl. 337 st. 1: "Писмена се достављају преко поште, преко овлашћеног правног лица … или преко овлашћеног службеног
  лица суда и путем електронске поште, а писмена из члана 347. овог закона се не могу достављати путем електронске
  поште."
* čl. 347 st. 1: "Ако се доставља тужба, а тужени коме се тужба има доставити се не затекне тамо гдје се достављање
  има извршити, …"; st. 3: "Друга писмена, осим тужбе, могу се доставити по одредбама ст. 1. и 2. овог члана, ако је
  то овим законом изричито одређено или ако суд сматра да је приликом достављања потребна већа опрезност."
* čl. 337v st. 4: "Путем електронске поште се писмена (поднесци) увијек достављају органима …, привредним друштвима,
  установама, адвокатима, нотарима, стечајним и ликвидационим управницима, правним лицима која врше јавна овлашћења
  и свим другим правним и физичким лицима који се писменим путем обрате суду ради доставе на овај начин."
* čl. 337v st. 3: "Ако суд утврди да достава путем електронске поште није могућа, писмено се доставља на начин
  прописан одредбама овог закона о достављању."
* čl. 334 st. 1: "Тужба, одговор на тужбу, … (поднесци)": the claim is the first of the "поднесци" of čl. 337v st. 4.

*Readings.*

* "Писмена из члана 347" are the claim (st. 1) and the other documents served in the same way (st. 3): a kind of
  document, whoever receives it. Čl. 347 stands under the heading "Достављање физичким лицима" and speaks of a
  defendant not found. The witness is therefore an advocate, a natural person, and `conflict_if_natural_persons_only`
  and `conflict_if_only_when_not_found` prove the conflict on the narrower readings too.
* "Који се писменим путем обрате суду" can be read with the last persons of the list only, or with all of them (st. 5
  speaks of a "подносилац захтјева"). The duty below takes the first reading; the witness has asked in writing, and
  `conflict_if_all_must_ask` is the second.
* `no_collision_if_ban_is_exception`: the reading that removes the conflict. No words of čl. 337v st. 4 point to
  čl. 337 st. 1, and "увијек" speaks against it.

*Other provisions.* Čl. 337a (an address agreed before the claim), čl. 337b (boxes in the court) and čl. 338 st. 1
(service abroad and on persons with immunity) fix another way of service: exceptions of the duty, an inference.
-/

namespace BihLaw.Findings.Bih3946CrossCheck

open BihLaw

/-- To whom the court serves the document. -/
inductive Recipient where
  /-- an advocate, a notary, a bankruptcy or liquidation trustee: natural persons named in čl. 337v st. 4 -/
  | advocateNotaryTrustee
  /-- an authority, a company, an institution, a legal person with public powers, named in čl. 337v st. 4 -/
  | listedBody
  /-- any other natural person -/
  | otherNatural
  /-- any other legal person -/
  | otherLegal
  deriving Repr, DecidableEq

/-- A court in civil proceedings has a document to serve. -/
structure Situation where
  recipient : Recipient
  /-- the document is the claim (čl. 347 st. 1; a "поднесак", čl. 334 st. 1) -/
  claim : Bool
  /-- another document served under čl. 347 st. 1 and 2, by the law's words or the court's decision (čl. 347 st. 3) -/
  otherUnder347 : Bool
  /-- a "поднесак" of čl. 334 st. 1 other than the claim -/
  otherSubmission : Bool
  /-- the recipient has asked the court in writing for service by e-mail, and the president of the court has granted it
  (čl. 337v st. 4 and 5) -/
  askedForEmail : Bool
  /-- the court has found that service by e-mail is not possible (čl. 337v st. 3) -/
  emailImpossible : Bool
  /-- the defendant was not found where the service was to be made (čl. 347 st. 1) -/
  notFound : Bool
  /-- service at an agreed address (čl. 337a), in a box in the court (čl. 337b) or by diplomatic way (čl. 338) -/
  otherWayFixed : Bool
  deriving Repr, DecidableEq

/-- The way in which the court serves the document. -/
inductive Way where
  | post | authorizedPerson | courtOfficer | email
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о парничном поступку",
    gazette := "Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26",
    article }

/-- Čl. 337 st. 1: "писмена из члана 347. овог закона се не могу достављати путем електронске поште". -/
def noEmail : Norm Situation Way :=
  { source := zakon "čl. 337 st. 1",
    scope := fun s => s.claim = true ∨ s.otherUnder347 = true,
    deontic := .duty fun _ w => w ≠ .email }

/-- Čl. 337v st. 3: "Ако суд утврди да достава путем електронске поште није могућа". -/
def impossible : Exception Situation :=
  { source := zakon "čl. 337v st. 3", holds := fun s => s.emailImpossible = true }

/-- Čl. 337a st. 1, čl. 337b st. 1 and 2, čl. 338 st. 1: another way of service is fixed. -/
def otherWay : Exception Situation :=
  { source := zakon "čl. 337a st. 1", holds := fun s => s.otherWayFixed = true }

/-- The persons of čl. 337v st. 4: those named, and "свим другим правним и физичким лицима који се писменим путем
обрате суду ради доставе на овај начин". -/
def Listed (s : Situation) : Prop :=
  s.recipient = .advocateNotaryTrustee ∨ s.recipient = .listedBody ∨ s.askedForEmail = true

/-- Čl. 337v st. 4: "Путем електронске поште се писмена (поднесци) увијек достављају …". -/
def alwaysEmail : Norm Situation Way :=
  { source := zakon "čl. 337v st. 4",
    scope := fun s => (s.claim = true ∨ s.otherSubmission = true) ∧ Listed s,
    exceptions := [impossible, otherWay],
    deontic := .duty fun _ w => w = .email }

/-- A claim against an advocate who has asked for service by e-mail, which is possible. -/
def witness : Situation :=
  { recipient := .advocateNotaryTrustee, claim := true, otherUnder347 := false, otherSubmission := false,
    askedForEmail := true, emailImpossible := false, notFound := false, otherWayFixed := false }

theorem alwaysEmail_applies (s : Situation) (h : alwaysEmail.scope s) (hi : s.emailImpossible = false)
    (ho : s.otherWayFixed = false) : alwaysEmail.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [alwaysEmail, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [impossible, otherWay, hi, ho]

/-- Wherever the claim goes to a person of the list and no exception holds, the two collide. -/
theorem collide_of (s : Situation) (hc : s.claim = true) (hl : Listed s) (hi : s.emailImpossible = false)
    (ho : s.otherWayFixed = false) : Collide noEmail alwaysEmail s :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl hc), alwaysEmail_applies s ⟨Or.inl hc, hl⟩ hi ho,
    fun _ h => h.1 h.2⟩

/-- A claim against a person outside the list. -/
def privatePerson : Situation := { witness with recipient := .otherNatural, askedForEmail := false }

/-- An answer to the claim, served on an advocate. -/
def answer : Situation := { witness with claim := false, otherSubmission := true }

/-- The conditions cross, so *lex specialis* picks neither: one rule goes by the document, the other by the person. -/
theorem unsettled : ¬ Settled noEmail alwaysEmail ∧ ¬ Settled alwaysEmail noEmail :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := privatePerson) (by simp [noEmail, privatePerson, witness])
      (by simp [alwaysEmail, Listed, privatePerson, witness]))
    (not_moreSpecific_of (t := answer) (by simp [alwaysEmail, Listed, answer, witness])
      (by simp [noEmail, answer, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness: the court has a claim to serve on the defendant, an advocate who has asked for service by e-mail and
whose address works. Čl. 337 st. 1 says that a claim may not be served by e-mail; čl. 337v st. 4 says that submissions
are always served on advocates by e-mail. One act, no clause on priority, neither rule narrower. -/
theorem conflict : GenuineConflict noEmail alwaysEmail :=
  ⟨witness, collide_of witness rfl (Or.inl rfl) rfl rfl, unsettled⟩

/-- The same for a company, which need not have asked. -/
theorem collide_company :
    Collide noEmail alwaysEmail { witness with recipient := .listedBody, askedForEmail := false } :=
  collide_of _ rfl (Or.inr (Or.inl rfl)) rfl rfl

/-- The ban read for natural persons only (the heading above čl. 347). -/
def noEmailNatural : Norm Situation Way :=
  { noEmail with scope := fun s => noEmail.scope s ∧
      (s.recipient = .advocateNotaryTrustee ∨ s.recipient = .otherNatural) }

theorem conflict_if_natural_persons_only : GenuineConflict noEmailNatural alwaysEmail :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inl rfl⟩,
      alwaysEmail_applies witness ⟨Or.inl rfl, Or.inl rfl⟩ rfl rfl, fun _ h => h.1 h.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := privatePerson) (by simp [noEmailNatural, noEmail, privatePerson, witness])
        (by simp [alwaysEmail, Listed, privatePerson, witness]))
      (not_moreSpecific_of (t := answer) (by simp [alwaysEmail, Listed, answer, witness])
        (by simp [noEmailNatural, noEmail, answer, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The ban read only for a claim whose defendant was not found (the condition of čl. 347 st. 1). -/
def noEmailNotFound : Norm Situation Way :=
  { noEmail with scope := fun s => noEmail.scope s ∧ s.notFound = true }

theorem conflict_if_only_when_not_found : GenuineConflict noEmailNotFound alwaysEmail :=
  ⟨{ witness with notFound := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
      alwaysEmail_applies _ ⟨Or.inl rfl, Or.inl rfl⟩ rfl rfl, fun _ h => h.1 h.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { privatePerson with notFound := true })
        (by simp [noEmailNotFound, noEmail, privatePerson, witness])
        (by simp [alwaysEmail, Listed, privatePerson, witness]))
      (not_moreSpecific_of (t := answer) (by simp [alwaysEmail, Listed, answer, witness])
        (by simp [noEmailNotFound, noEmail, answer, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The duty read so that every person of the list must have asked in writing. -/
def alwaysEmailAsked : Norm Situation Way :=
  { alwaysEmail with scope := fun s => alwaysEmail.scope s ∧ s.askedForEmail = true }

theorem conflict_if_all_must_ask : GenuineConflict noEmail alwaysEmailAsked :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      ⟨⟨⟨Or.inl rfl, Or.inl rfl⟩, rfl⟩, (alwaysEmail_applies witness ⟨Or.inl rfl, Or.inl rfl⟩ rfl rfl).2⟩,
      fun _ h => h.1 h.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := privatePerson) (by simp [noEmail, privatePerson, witness])
        (by simp [alwaysEmailAsked, alwaysEmail, Listed, privatePerson, witness]))
      (not_moreSpecific_of (t := answer) (by simp [alwaysEmailAsked, alwaysEmail, Listed, answer, witness])
        (by simp [noEmail, answer, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: if the ban of čl. 337 st. 1 were an exception of čl. 337v st. 4, nothing would collide. -/
theorem no_collision_if_ban_is_exception (s : Situation) :
    ¬ Collide noEmail { alwaysEmail with
        exceptions := [impossible, otherWay, { source := zakon "čl. 337 st. 1", holds := noEmail.scope }] } s :=
  fun h => h.2.1.2 { source := zakon "čl. 337 st. 1", holds := noEmail.scope } (by simp) h.1.1

/-- Control: where e-mail is not possible (čl. 337v st. 3), nothing collides. -/
theorem no_collision_if_impossible (s : Situation) (h : s.emailImpossible = true) :
    ¬ Collide noEmail alwaysEmail s :=
  not_collide_of_defeated_right ⟨impossible, by simp [alwaysEmail], h⟩

end BihLaw.Findings.Bih3946CrossCheck
