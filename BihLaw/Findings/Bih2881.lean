import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2881: a semi-automatic firearm for civilian use that resembles an automatic weapon, Županija Posavska: category A, prohibited (čl. 7 tač. a item 1, čl. 8 st. 2) vs category B, for which an approval is issued (čl. 7 tač. b item 9, čl. 18 st. 1)

Formalized in MH-2038. Zakon o oružju i streljivu, Narodne novine Županije Posavske 4/18, 11/22, 8/25 (the amendments are applied in `corpus/`).
11/22 wrote čl. 5, 7 and 8 anew, with item 9 of category B; 8/25 čl. 3 put item 1 into category A in the place of mines and explosives and left item 9 alone.
Čl. 18 st. 1 and čl. 11 are of 4/18.

**The text.**
* čl. 7: 'a) kategorija A - zabranjeno oružje: 1) poluautomatsko vatreno oružje za civilnu uporabu koje je slično oružju s automatskim mehanizmom osim onog
  navedenog u točki 8),9) i 10) ovog članka. … b) kategorija B – oružje za koje je potrebno odobrenje: … 9) poluautomatsko vatreno oružje za civilnu uporabu koje
  je slično oružju sa automatskim mehanizmom, osim onog navedenog u točki a) podtočka8), 9) i10) kategorije A ovog članka.'
* čl. 8 st. 2: 'Zabranjeno je nabavljanje i posjedovanje vatrenog oružja, bitnih dijelova i streljiva razvrstanih u kategoriju A.'
* čl. 18 st. 1: 'Odobrenje za nabavku oružja izdaje se fizičkoj osobi koja ispunjava uvjete iz članka 11. Ovog Zakona.'
* čl. 5 tač. c item 1: the approval is the document 'na osnovu koje fizičke i pravne osobe mogu nabaviti i posjedovati vatreno oružje'.

**Modelling choices.**
* The shape of BIH-2783 (Tuzlanski kanton). Situation: a natural person and one firearm. Conduct: what that person does with it. What čl. 18 st. 1 and čl. 5 give the
  person is the right to acquire and possess the weapon under the approval: a permission of the person, whose conduct čl. 8 st. 2 forbids.
* Čl. 18 st. 1 names no category. That it is the approval for category B follows from the title of category B and čl. 8 st. 1 tač. b.
* Open terms: whether a weapon 'je slično' an automatic one, and the circumstances that point to misuse (čl. 11 st. 2 tač. e). The justified reason is a fact
  here: čl. 12 st. 3 gives it to a member of a shooting club. A refusal under čl. 13 st. 1 leaves no approval, so the case is outside the permission.
* **The proviso.** Čl. 8 st. 2 has none. Čl. 6 st. 1, a second ban on category A, ends 'osim ako ovim Zakonom nije drugačije propisano'. Čl. 6 st. 2 and 10 (item 9),
  čl. 25a st. 7 (museums, deactivated pieces) and čl. 65 st. 1 (who comes into possession and hands in) deal with category A by name and are the `Exception`s of the ban. Čl. 18 st. 1 does not name category A. Were
  čl. 8 st. 2 read with the proviso of čl. 6 st. 1 and the proviso taken to reach čl. 18, the approval would prevail (`settled_if_proviso_read_in`). Weaker here
  than in Tuzlanski kanton, where the proviso stands in the ban itself.
* *Specialis*: the rules on the two categories are compared, each a class with other weapons in it, so the conditions cross. Were the ban compared through item 1
  alone, the permission would be the narrower, by the person's conditions (`settled_if_item_1_alone`).
* Within one act a later amendment is no *lex posterior* (`docs/method/formalizing.md`).
-/

namespace BihLaw.Findings.Bih2881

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
  /-- čl. 11 st. 2 tač. a, st. 4, čl. 2 st. 2: of age for the approval; a foreigner with permanent residence in the canton. -/
  ageAndResidence : Bool
  /-- čl. 11 st. 2 tač. b, čl. 12 st. 1 to 3: a justified reason, as membership of a shooting club for a sports weapon. -/
  justifiedReason : Bool
  /-- čl. 11 st. 2 tač. c, d, f: no conviction, proceedings or misdemeanour named there. -/
  cleanRecord : Bool
  /-- čl. 11 st. 3: fit by health, trained, with a safe place to keep the weapon. -/
  specialConditions : Bool
  deriving DecidableEq, Repr

structure Case where
  applicant : Applicant
  firearm : Firearm
  /-- The approval of čl. 18 st. 1 was issued for this firearm. -/
  approvalIssued : Bool
  /-- The act deals with this category A weapon otherwise, by name: čl. 6 st. 2 and 10, čl. 25a st. 7, čl. 65 st. 1. -/
  categoryARule : Bool
  deriving DecidableEq, Repr

/-- What the person does with the firearm. -/
inductive Conduct where
  | acquireAndPossess
  | abstain
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Posavske 4/18, 11/22, 8/25", article }

/-- Whether a weapon resembles an automatic one: the same words in both items. -/
def similar : OpenTerm Firearm :=
  { term := "slično oružju s automatskim mehanizmom"
    source := src "čl. 7 tač. a item 1, tač. b item 9"
    decidedBy := "the commission that decides on the approval (čl. 18 st. 4), under appeal"
    why := "the law gives no test of likeness" }

/-- No circumstances that point to misuse. -/
def noMisuse : OpenTerm Applicant :=
  { term := "da ne postoje druge okolnosti koje ukazuju da bi oružje moglo biti zlorabljeno"
    source := src "čl. 11 st. 2 tač. e"
    decidedBy := "the commission of čl. 18 st. 4, on what the police collect (čl. 12 st. 7)"
    why := "the circumstances named are only examples ('a osobito')" }

/-- The description shared by category A item 1 and category B item 9. -/
def Lookalike (w : Firearm) : Prop :=
  w.semiAutoCivilian = true ∧ w.items8to10 = false ∧ similar.Holds w

/-- Category A, by items 1, 3 and 8 to 10. -/
def CategoryA (w : Firearm) : Prop := w.automatic = true ∨ w.items8to10 = true ∨ Lookalike w

/-- Category B, by items 1 and 9. -/
def CategoryB (w : Firearm) : Prop := w.repeatingShort = true ∨ Lookalike w

/-- The general and special conditions of čl. 11. -/
def MeetsCl11 (a : Applicant) : Prop :=
  a.ageAndResidence = true ∧ a.justifiedReason = true ∧ a.cleanRecord = true ∧ a.specialConditions = true ∧ noMisuse.Holds a

/-- čl. 18 st. 1 with čl. 5 tač. c item 1 (quoted above). Conditions encoded: a category B firearm, a natural person who meets čl. 11, the approval issued.
Allowed: to acquire and possess the firearm. -/
def approval : Norm Case Conduct :=
  { source := src "čl. 18 st. 1, čl. 7 tač. b item 9"
    scope := fun s => CategoryB s.firearm ∧ MeetsCl11 s.applicant ∧ s.approvalIssued = true
    deontic := .permission fun _ c => c = .acquireAndPossess }

/-- What the act provides otherwise for weapons of category A under that name. -/
def categoryAExceptions : Exception Case :=
  { source := src "čl. 6 st. 2, st. 10, čl. 25a st. 7, čl. 65 st. 1"
    holds := fun s => s.categoryARule = true }

/-- čl. 8 st. 2 (quoted above). Conditions encoded: a category A firearm; the rules on category A weapons apart. Compliant: not to acquire or possess it. -/
def ban : Norm Case Conduct :=
  { source := src "čl. 8 st. 2, čl. 7 tač. a item 1"
    scope := fun s => CategoryA s.firearm
    exceptions := [categoryAExceptions]
    deontic := .duty fun _ c => c = .abstain }

/-- A semi-automatic rifle for civilian use built like an automatic one, with a small magazine and a fixed stock. -/
def rifle : Firearm := { automatic := false, semiAutoCivilian := true, items8to10 := false, repeatingShort := false }

/-- A member of a shooting club who meets the formal conditions. -/
def shooter : Applicant := { ageAndResidence := true, justifiedReason := true, cleanRecord := true, specialConditions := true }

def witness : Case := { applicant := shooter, firearm := rifle, approvalIssued := true, categoryARule := false }

/-- The same person with an approval for a revolver or other repeating handgun: category B only. -/
def revolver : Case := { witness with firearm := { rifle with semiAutoCivilian := false, repeatingShort := true } }

/-- The same person with an automatic rifle and no approval: category A only. -/
def automaticRifle : Case :=
  { witness with firearm := { rifle with automatic := true, semiAutoCivilian := false }, approvalIssued := false }

/-- What the commission must have determined: the rifle resembles an automatic weapon, nothing points to misuse. -/
def Assessed : Prop := Determined [similar] rifle ∧ Determined [noMisuse] shooter

theorem lookalike_rifle (h : Assessed) : Lookalike rifle := ⟨rfl, rfl, h.1 _ (List.Mem.head _)⟩

theorem shooter_meets (h : Assessed) : MeetsCl11 shooter := ⟨rfl, rfl, rfl, rfl, h.2 _ (List.Mem.head _)⟩

/-- Category A item 1 and category B item 9 describe the same weapons, whatever 'slično' means. -/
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

/-- The witness in words: a member of a shooting club who meets čl. 11 is given the approval for a semi-automatic rifle built like an automatic one. The rifle is
item 9 of category B, so the approval is issued and the person may acquire and possess it; it is item 1 of category A, by the same description, so čl. 8 st. 2
forbids exactly that. The ban covers other weapons of category A, the approval other weapons of category B, both stand in one act and the ban has no proviso: the
conflict is genuine. -/
theorem conflict (h : Assessed) : GenuineConflict approval ban :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := revolver) ⟨Or.inl rfl, shooter_meets h, rfl⟩ revolver_not_A)
      (not_moreSpecific_of (t := automaticRifle) (Or.inl rfl) (fun hp => Bool.noConfusion hp.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The ban if the proviso of čl. 6 st. 1 were read into čl. 8 st. 2 and took in čl. 18 st. 1. -/
def banYielding : Norm Case Conduct := { ban with yields := fun s => s = approval.source }

/-- On that reading, not taken, the approval prevails and the pair is settled. -/
theorem settled_if_proviso_read_in : Settled approval banYielding := by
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

/-- The ban cut down to item 1. -/
def banItem1 : Norm Case Conduct := { ban with scope := fun s => Lookalike s.firearm }

/-- The approval cut down to item 9. -/
def approvalItem9 : Norm Case Conduct :=
  { approval with scope := fun s => Lookalike s.firearm ∧ MeetsCl11 s.applicant ∧ s.approvalIssued = true }

/-- Compared item against item, the approval would be the narrower rule, by the person's conditions alone. -/
theorem settled_if_item_1_alone (h : Assessed) : Settled approvalItem9 banItem1 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ hs => hs.1, { witness with approvalIssued := false }, lookalike_rifle h, fun hs => Bool.noConfusion hs.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A weapon that is not of category A meets no ban. -/
theorem no_collision_outside_A (s : Case) (h : ¬ CategoryA s.firearm) : ¬ Collide approval ban s :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih2881
