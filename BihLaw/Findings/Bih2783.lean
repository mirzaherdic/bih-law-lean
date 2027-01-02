import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2783: a semi-automatic firearm for civilian use that resembles an automatic weapon, Tuzlanski kanton: category A, prohibited (čl. 7 tač. a item 13, čl. 8 st. 1) vs category B, for which an approval is issued (čl. 7 tač. b item 9, čl. 10 st. 1)

Formalized in MH-1987. Zakon o oružju i municiji, Službene novine Tuzlanskog kantona 3/25, 10/26 (the amendments are applied in `corpus/`;
10/26 changed only other items of čl. 7).

**The text.**
* čl. 7: 'Oružje se prema odredbama ovog zakona razvrstava u tri kategorije: a) kategorija A - zabranjeno oružje: … 13) poluautomatsko vatreno
  oružje za civilnu uporabu koje je slično oružju s automatskim mehanizmom, osim onog navedenog u podtočkama 8., 9. i 10. ove točke; … b) kategorija
  B - oružje za koje je potrebno odobrenje: … 9) poluautomatsko vatreno oružje za civilnu uporabu koje je slično oružju s automatskim mehanizmom,
  osim onog navedenog u točki a) podtočke 8), 9) i 10) kategorije A ovog članka'. The same words and the same three exceptions.
* čl. 8 st. 1: 'Zabranjeno je nabavljanje, posjedovanje, držanje ili nošenje … vatrenog oružja … kategorije A, osim ako ovim zakonom nije
  drugačije propisano.'
* čl. 10 st. 1: 'Nadležna policijska uprava izdat će fizičkoj osobi odobrenje za nabavljanje i posjedovanje vatrenog oružja i bitnih dijelova
  kategorije B ukoliko ispunjava opće i posebne uvjete iz stavaka (2) i (3) ovog članka.'

**Modelling choices.**
* Situation: a natural person, whose approval is or is not issued, and one firearm. Conduct: what that person does with it.
* Čl. 10 st. 1 speaks to the police; what it gives the person is the right to acquire and possess the weapon under the approval. So it is a
  permission of the person, whose conduct čl. 8 st. 1 forbids. The approval must be issued when the conditions are met ('izdat će').
* The conditions a body assesses are open terms: whether a weapon 'je slično' an automatic one, the justified reason (čl. 10 st. 2 tač. c, st. 5:
  a commission; čl. 11 st. 2 to 5) and the circumstances that point to misuse (čl. 10 st. 2 tač. f). The other conditions are facts.
* Čl. 4 st. 3 (the weapons of state bodies) is left out of both norms: the situation is a private person's own weapon.
* **The proviso of čl. 8 st. 1.** Read here as referring to the provisions that allow weapons *of category A* under that name: čl. 8 st. 2 (item 9,
  sports shooters: 'može se odobriti'), čl. 19 st. 3 ('Iznimno … može se odobriti nabavljanje i posjedovanje oružja kategorije A') and čl. 31 st. 7
  (collectors, permanently deactivated pieces). They are the `Exception`s of the ban. Čl. 10 st. 1 speaks of category B alone and says nothing of category A.
  Where the act wants category A to go first or item 9 of category B to be narrower, it writes so: item 12 of category B has 'osim onog navedenog u kategoriji A',
  item 9 excepts items 8, 9 and 10 only. This is an inference. On the other reading čl. 10 is itself what 'ovim zakonom' provides otherwise, and the
  ban gives way (`settled_if_proviso_reaches_cl10`): then item 13 would forbid nothing that category B does not already put under approval. Each reading
  leaves one of the two items without effect, so that argument does not decide.
* *Specialis*: the rules compared are those on the two categories, each a class with other weapons in it, so the conditions cross. Were the ban compared
  through item 13 alone, the permission, which also asks for the person's conditions, would be the narrower (`settled_if_item_13_alone`). That
  comparison cuts the ban down to one item and leaves the permission whole; taken on both sides, the description of the weapon is the same.
-/

namespace BihLaw.Findings.Bih2783

/-- A firearm, by the facts the items of čl. 7 used here ask for. -/
structure Firearm where
  /-- 'automatsko vatreno oružje' (category A item 3). -/
  automatic : Bool
  /-- 'poluautomatsko vatreno oružje za civilnu uporabu'. -/
  semiAutoCivilian : Bool
  /-- One of category A items 8, 9 and 10: converted from automatic, with a large magazine, or a long one that folds under 60 cm. -/
  items8to10 : Bool
  /-- 'repetirajuće kratko vatreno oružje' (category B item 1). -/
  repeatingShort : Bool
  deriving DecidableEq, Repr

/-- A natural person who applies for an approval. -/
structure Applicant where
  /-- čl. 10 st. 2 tač. a, b: a citizen or a foreigner with permanent residence in the canton, aged 21 or more. -/
  citizenOrResident21 : Bool
  /-- čl. 10 st. 2 tač. d, e: no conviction or pending criminal proceedings, no misdemeanour named there. -/
  cleanRecord : Bool
  /-- čl. 10 st. 3: fit by health, trained, with a safe place to keep the weapon. -/
  specialConditions : Bool
  deriving DecidableEq, Repr

structure Case where
  applicant : Applicant
  firearm : Firearm
  /-- The police have issued the approval of čl. 10 st. 1 for this firearm. -/
  approvalIssued : Bool
  /-- An approval for a category A weapon under čl. 8 st. 2, čl. 19 st. 3 or čl. 31 st. 7. -/
  categoryAApproval : Bool
  deriving DecidableEq, Repr

/-- What the person does with the firearm. -/
inductive Conduct where
  | acquireAndPossess
  | abstain
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o oružju i municiji",
    gazette := "Službene novine Tuzlanskog kantona 3/25, 10/26", article }

/-- Whether a weapon resembles an automatic one: the same words in both items. -/
def similar : OpenTerm Firearm :=
  { term := "slično oružju s automatskim mehanizmom"
    source := src "čl. 7 tač. a item 13, tač. b item 9"
    decidedBy := "the police department that decides on the approval, under court review"
    why := "the law gives no test of likeness" }

/-- The justified reason. -/
def justifiedReason : OpenTerm Applicant :=
  { term := "opravdani razlog za nabavljanje i posjedovanje oružja"
    source := src "čl. 10 st. 2 tač. c"
    decidedBy := "the commission of čl. 10 st. 5"
    why := "čl. 11 st. 2 to 5 name the purposes; whether the request is justified is assessed by the commission" }

/-- No circumstances that point to misuse. -/
def noMisuse : OpenTerm Applicant :=
  { term := "da ne postoje okolnosti koje negativno utječu na javni red i mir"
    source := src "čl. 10 st. 2 tač. f"
    decidedBy := "the police, by a check on the spot (čl. 11 st. 8)"
    why := "the list of circumstances is open ('i slično')" }

/-- The description shared, word for word, by category A item 13 and category B item 9. -/
def Lookalike (w : Firearm) : Prop :=
  w.semiAutoCivilian = true ∧ w.items8to10 = false ∧ similar.Holds w

/-- Category A, by items 3, 8 to 10 and 13. -/
def CategoryA (w : Firearm) : Prop := w.automatic = true ∨ w.items8to10 = true ∨ Lookalike w

/-- Category B, by items 1 and 9. -/
def CategoryB (w : Firearm) : Prop := w.repeatingShort = true ∨ Lookalike w

/-- The general and special conditions of čl. 10 st. 2 and 3. -/
def MeetsCl10 (a : Applicant) : Prop :=
  a.citizenOrResident21 = true ∧ a.cleanRecord = true ∧ a.specialConditions = true ∧ justifiedReason.Holds a ∧ noMisuse.Holds a

/-- čl. 10 st. 1 (quoted above). Conditions encoded: a category B firearm, a natural person who meets st. 2 and 3, the approval issued.
Allowed: to acquire and possess the firearm. -/
def approval : Norm Case Conduct :=
  { source := src "čl. 10 st. 1, čl. 7 tač. b item 9"
    scope := fun s => CategoryB s.firearm ∧ MeetsCl10 s.applicant ∧ s.approvalIssued = true
    deontic := .permission fun _ c => c = .acquireAndPossess }

/-- čl. 8 st. 2, čl. 19 st. 3, čl. 31 st. 7: what the act provides otherwise for category A weapons. -/
def categoryAExceptions : Exception Case :=
  { source := src "čl. 8 st. 2, čl. 19 st. 3, čl. 31 st. 7"
    holds := fun s => s.categoryAApproval = true }

/-- čl. 8 st. 1 (quoted above). Conditions encoded: a category A firearm; the exceptions for category A apart. Compliant: not to acquire or possess it. -/
def ban : Norm Case Conduct :=
  { source := src "čl. 8 st. 1, čl. 7 tač. a item 13"
    scope := fun s => CategoryA s.firearm
    exceptions := [categoryAExceptions]
    deontic := .duty fun _ c => c = .abstain }

/-- A semi-automatic rifle for civilian use built like an automatic one, with a small magazine and a fixed stock. -/
def rifle : Firearm := { automatic := false, semiAutoCivilian := true, items8to10 := false, repeatingShort := false }

/-- A member of a shooting club who meets the formal conditions. -/
def shooter : Applicant := { citizenOrResident21 := true, cleanRecord := true, specialConditions := true }

def witness : Case := { applicant := shooter, firearm := rifle, approvalIssued := true, categoryAApproval := false }

/-- The same person with an approval for a revolver or other repeating handgun: category B only. -/
def revolver : Case := { witness with firearm := { rifle with semiAutoCivilian := false, repeatingShort := true } }

/-- The same person with an automatic rifle and no approval: category A only. -/
def automaticRifle : Case :=
  { witness with firearm := { rifle with automatic := true, semiAutoCivilian := false }, approvalIssued := false }

/-- What the bodies named must have determined: the rifle resembles an automatic weapon, the reason is justified, nothing points to misuse. -/
def Assessed : Prop := Determined [similar] rifle ∧ Determined [justifiedReason, noMisuse] shooter

theorem lookalike_rifle (h : Assessed) : Lookalike rifle := ⟨rfl, rfl, h.1 _ (List.Mem.head _)⟩

theorem shooter_meets (h : Assessed) : MeetsCl10 shooter :=
  ⟨rfl, rfl, rfl, h.2 _ (List.Mem.head _), h.2 _ (List.Mem.tail _ (List.Mem.head _))⟩

/-- Category A item 13 and category B item 9 describe the same weapons, whatever 'slično' means. -/
theorem same_description (w : Firearm) (h : Lookalike w) : CategoryA w ∧ CategoryB w := ⟨Or.inr (Or.inr h), Or.inr h⟩

theorem ban_applies (h : Assessed) : ban.applies witness := by
  refine ⟨(same_description _ (lookalike_rifle h)).1, ?_⟩
  intro e he
  have : e = categoryAExceptions := by simpa [ban] using he
  subst this
  intro hx
  exact Bool.noConfusion hx

theorem collide (h : Assessed) : Collide approval ban witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨(same_description _ (lookalike_rifle h)).2, shooter_meets h, rfl⟩, ban_applies h,
    ⟨.acquireAndPossess, rfl, fun hc => Conduct.noConfusion hc⟩⟩

theorem revolver_not_A : ¬ CategoryA revolver.firearm := by
  intro h
  rcases h with h | h | h
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h.1

/-- The witness in words: a member of a shooting club, 21 or older and with a clean record, is given the approval for a semi-automatic rifle built like an
automatic one. The rifle is item 9 of category B, so čl. 10 st. 1 has the approval issued and the person may acquire and possess it; it is item 13 of category A,
in the same words, so čl. 8 st. 1 forbids exactly that. The ban covers other weapons of category A, the approval other weapons of category B, both stand
in one act and, on the reading taken of the proviso, neither gives way: the conflict is genuine. -/
theorem conflict (h : Assessed) : GenuineConflict approval ban :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := revolver) ⟨Or.inl rfl, shooter_meets h, rfl⟩ revolver_not_A)
      (not_moreSpecific_of (t := automaticRifle) (Or.inl rfl) (fun hp => Bool.noConfusion hp.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The ban if 'osim ako ovim zakonom nije drugačije propisano' took in čl. 10 st. 1 as well: it yields to that article. -/
def banYielding : Norm Case Conduct := { ban with yields := fun s => s = approval.source }

/-- On the reading of the proviso not taken, the approval prevails and the pair is settled. The main objection. -/
theorem settled_if_proviso_reaches_cl10 : Settled approval banYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have hx := hp.2.2.1 automaticRifle (Or.inl rfl)
    exact Bool.noConfusion hx.2.2
  | posterior => exact hp.2.2.1 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (Nat.lt_irrefl _)
    · cases h
    · exact h

/-- The ban cut down to item 13. -/
def banItem13 : Norm Case Conduct := { ban with scope := fun s => Lookalike s.firearm }

/-- The approval cut down to item 9. -/
def approvalItem9 : Norm Case Conduct :=
  { approval with scope := fun s => Lookalike s.firearm ∧ MeetsCl10 s.applicant ∧ s.approvalIssued = true }

/-- Compared item against item, the approval would be the narrower rule, by the person's conditions alone. -/
theorem settled_if_item_13_alone (h : Assessed) : Settled approvalItem9 banItem13 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ hs => hs.1, { witness with approvalIssued := false }, lookalike_rifle h, fun hs => Bool.noConfusion hs.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A weapon that is not of category A meets no ban. -/
theorem no_collision_outside_A (s : Case) (h : ¬ CategoryA s.firearm) : ¬ Collide approval ban s :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih2783
