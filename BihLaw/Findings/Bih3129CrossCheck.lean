import BihLaw.Defeasible

/-!
# BIH-3129, second formalization (MH-2391)

Written from the claim and the articles alone. Release with unsettled employment or family obligations: RS law čl. 20 tač. v and g bar it, BiH law čl. 21 tač. c
bars it only for debts set by a final decision.
-/

namespace BihLaw.Findings.Bih3129CrossCheck

/-- Where the applicant lives. -/
inductive Territory where
  | rs
  | federation
  | brcko
  | abroad
  deriving Repr, DecidableEq

/-- Another state's citizenship: acquired, only guaranteed, or neither. -/
inductive OtherCitizenship where
  | acquired
  | guaranteed
  | none
  deriving Repr, DecidableEq

/-- A person applies for release from citizenship. The fields hold every condition of čl. 20 of the RS law and
čl. 21 of the BiH law. -/
structure Situation where
  /-- The applicant is a citizen of Republika Srpska, and so of BiH (RS law čl. 2 st. 1, BiH law čl. 2 st. 1). -/
  rsCitizen : Bool
  /-- The applicant asks for their own release. A child released on a parent's request (čl. 22 of both laws) is
  another case. -/
  ownRequest : Bool
  /-- The applicant acquires the citizenship of the Federation instead. Then BiH citizenship goes on (RS law čl. 2
  st. 2, BiH law čl. 27) and the BiH law's release is not at stake. -/
  acquiresFbih : Bool
  livesIn : Territory
  age : Nat
  /-- Gained legal capacity by emancipation on reaching 16. -/
  emancipated : Bool
  /-- Unpaid contributions, taxes or other legal obligations for which an enforceable title exists (RS tač. b). -/
  titledDebt : Bool
  /-- Unpaid necessary contributions, taxes or other legal payment obligations set by a final decision (BiH tač. c). -/
  finalDecisionDebt : Bool
  /-- Unpaid contributions or taxes that no decision has set yet. -/
  undecidedContributionsOrTaxes : Bool
  /-- Unsettled obligations from social insurance (RS tač. v). -/
  socialInsuranceDebt : Bool
  /-- Unsettled obligations from an employment relationship (RS tač. v). -/
  employmentDebt : Bool
  /-- Unsettled property obligations from marriage or parenthood to persons residing in RS (RS tač. g). -/
  familyDebt : Bool
  /-- Criminal proceedings in RS for an offence under the RS criminal law (RS tač. d). -/
  prosecutedInRs : Bool
  /-- Criminal proceedings, before any court, for an offence prosecuted ex officio (BiH tač. b). -/
  prosecutedExOfficio : Bool
  /-- Sentenced to prison in RS, with the sentence not served (RS tač. d). -/
  unservedRsSentence : Bool
  /-- Sentenced to prison in BiH, RS included, and neither serving the sentence nor done with it (BiH tač. b). -/
  evadedBihSentence : Bool
  other : OtherCitizenship
  /-- Has military obligations that are not fulfilled (BiH tač. e). -/
  militaryUnfulfilled : Bool
  deriving Repr, DecidableEq

/-- What the competent RS authority does with the request. It decides on release under both laws (RS law čl. 31
st. 1; BiH law čl. 31 st. 2: decisions under čl. 21 are made by the entities' authorities). -/
inductive Decision where
  | grant
  | refuse
  deriving Repr, DecidableEq

def Situation.livesInBih (s : Situation) : Prop :=
  s.livesIn = .rs ∨ s.livesIn = .federation ∨ s.livesIn = .brcko

/-- RS law čl. 20 tač. a to đ, all of which the applicant has to prove:
"a) da je napunio 18 godina života ili da je navršenjem 16 godina života stekao poslovnu sposobnost emancipacijom,
b) da je izmirio sve doprinose, poreze i druge zakonske obaveze prema fizičkim i pravnim licima za koje postoji
izvršna isprava, v) da je izmirio obaveze iz socijalnog osiguranja i radnog odnosa, g) da je izmirio
imovinsko-pravne obaveze iz bračnih i roditeljskih odnosa prema licima koja imaju prebivalište na teritoriji
Republike Srpske, d) da se protiv njega u Republici Srpskoj ne vodi krivični postupak za krivična djela u skladu sa
Krivičnim zakonom Republike Srpske ili, ako je osuđen na kaznu zatvora u Republici Srpskoj, da je tu kaznu izdržao i
đ) da je stekao ili mu je garantovano državljanstvo druge države." -/
def Situation.rsConditions (s : Situation) : Prop :=
  (18 ≤ s.age ∨ (16 ≤ s.age ∧ s.emancipated = true)) ∧ s.titledDebt = false ∧
  (s.socialInsuranceDebt = false ∧ s.employmentDebt = false) ∧ s.familyDebt = false ∧
  (s.prosecutedInRs = false ∧ s.unservedRsSentence = false) ∧ s.other ≠ .none

/-- BiH law čl. 21 tač. a to e: "a) da ima 18 godina; b) da se protiv njega ne vodi krivični postupak zbog učinjenog
krivičnog djela koje se goni po službenoj dužnosti, ili ako je osuđen na kaznu zatvora u Bosni i Hercegovini, da tu
kaznu izdržava; c) da je izmirio sve nužne doprinose, poreze ili druge zakonske obaveze plaćanja utvrđene
pravosnažnim odlukama nadležnih organa; d) da je stekao ili mu je garantirano državljanstvo druge države; e) da je
ispunio svoje vojne obaveze."
Tač. b prints 'izdržava' (is serving). Someone serving and someone who has served both pass here, the reading least
apt to invent a conflict. In tač. c the final decision may qualify all the debts or only the last kind, so unpaid
contributions and taxes bar release here even without a decision, again the cautious reading. -/
def Situation.bihConditions (s : Situation) : Prop :=
  18 ≤ s.age ∧ (s.prosecutedExOfficio = false ∧ s.evadedBihSentence = false) ∧
  (s.finalDecisionDebt = false ∧ s.undecidedContributionsOrTaxes = false) ∧ s.other ≠ .none ∧
  s.militaryUnfulfilled = false

def rsSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := "čl. 20 tač. v, g" }

def bihSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := "čl. 21 tač. c" }

/-- BiH law čl. 21: "Otpust iz državljanstva BiH može biti odobren na osnovu zahtjeva lica koje živi na teritoriji
Bosne i Hercegovine, koje ispunjava slijedeće uslove: …". Where all conditions are met, the entity's authority
(čl. 31 st. 2) may grant the release. BiH citizenship ends with RS citizenship, unless the applicant acquires the
citizenship of the Federation (čl. 27). Čl. 1 st. 2 requires the entities' laws to accord with this law; nothing in
it lets an entity add conditions. Exception, čl. 17: "Državljanstvo BiH se ne može izgubiti ako bi lice koje je u
pitanju time ostalo bez državljanstva (apatrid), …"; a person with only a guarantee is left stateless meanwhile. (The
exception was added after the comparison with the first module.) -/
def bihMayGrant : Norm Situation Decision :=
  { source := bihSource
    enacted := 19980101
    scope := fun s => s.rsCitizen = true ∧ s.ownRequest = true ∧ s.acquiresFbih = false ∧ s.livesInBih ∧
      s.bihConditions
    exceptions := [{ source := { bihSource with article := "čl. 17" }, holds := fun s => s.other ≠ .acquired }]
    deontic := .permission fun _ d => d = .grant }

/-- RS law čl. 20: "Državljaninu Republike Srpske koji živi na teritoriji Republike Srpske može biti odobren otpust iz
državljanstva Republike Srpske na osnovu zahtjeva za otpust, uz odgovarajuće priložene dokumente kojima dokazuje: …".
Without the residence or any one of the conditions the release may not be granted: čl. 19 lists the ways citizenship
ends, and no other article gives release on one's own request. -/
def rsGrantOnlyIf : Norm Situation Decision :=
  { source := rsSource
    enacted := 20140719
    scope := fun s => s.rsCitizen = true ∧ s.ownRequest = true
    deontic := .duty fun s d => d = .grant → s.livesIn = .rs ∧ s.rsConditions }

/-- The applicant still owes a former employer compensation. No decision has set it and no enforceable title exists. -/
def employmentWitness : Situation :=
  { rsCitizen := true, ownRequest := true, acquiresFbih := false, livesIn := .rs
    age := 30, emancipated := false, titledDebt := false, finalDecisionDebt := false
    undecidedContributionsOrTaxes := false, socialInsuranceDebt := false, employmentDebt := true, familyDebt := false
    prosecutedInRs := false, prosecutedExOfficio := false, unservedRsSentence := false, evadedBihSentence := false
    other := .acquired, militaryUnfulfilled := false }

/-- The applicant has not settled the division of marital property with a former spouse residing in RS. There is no decision
and no enforceable title. -/
def familyWitness : Situation :=
  { rsCitizen := true, ownRequest := true, acquiresFbih := false, livesIn := .rs
    age := 30, emancipated := false, titledDebt := false, finalDecisionDebt := false
    undecidedContributionsOrTaxes := false, socialInsuranceDebt := false, employmentDebt := false, familyDebt := true
    prosecutedInRs := false, prosecutedExOfficio := false, unservedRsSentence := false, evadedBihSentence := false
    other := .acquired, militaryUnfulfilled := false }

/-- **BIH-3129**, tač. v. The debt to the employer is no contribution or tax, and no final decision sets it, so čl. 21 tač. c
of the BiH law is met and the release may be granted. The RS law bars it until the debt is settled. The laws belong to two legal orders, and neither yields to the other. -/
theorem conflict : GenuineConflict bihMayGrant rsGrantOnlyIf := by
  refine ⟨employmentWitness, ⟨⟨?_, by simp [bihMayGrant, employmentWitness]⟩, Norm.applies_of_no_exceptions rfl ?_, .grant, rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [bihMayGrant, employmentWitness, Situation.livesInBih, Situation.rsConditions, Situation.bihConditions]
  · simp [rsGrantOnlyIf, employmentWitness]
  · simp [employmentWitness, Situation.livesInBih, Situation.rsConditions, Situation.bihConditions]

/-- **BIH-3129**, tač. g. The same for the property obligation to the former spouse. -/
theorem conflict_family : GenuineConflict bihMayGrant rsGrantOnlyIf := by
  refine ⟨familyWitness, ⟨⟨?_, by simp [bihMayGrant, familyWitness]⟩, Norm.applies_of_no_exceptions rfl ?_, .grant, rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [bihMayGrant, familyWitness, Situation.livesInBih, Situation.rsConditions, Situation.bihConditions]
  · simp [rsGrantOnlyIf, familyWitness]
  · simp [familyWitness, Situation.livesInBih, Situation.rsConditions, Situation.bihConditions]

end BihLaw.Findings.Bih3129CrossCheck
