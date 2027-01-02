import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2956: a semi-automatic firearm for civilian use that resembles an automatic weapon, Kanton 10: category A, prohibited (čl. 6 tač. a item 11, čl. 7 st. 1) vs category B, for which an approval is issued (čl. 6 tač. b item 9, čl. 9 st. 1)

Formalized in MH-3880, on the shape of BIH-2783 (Tuzlanski kanton). Zakon o oružju i streljivu Hercegbosanske županije, Narodne novine
Hercegbosanske županije 7/26 (in force 19. 5. 2026).

**The text.**
* čl. 6: 'Oružje se prema odredbama ovog zakona razvrstava u tri kategorije: a) Kategorija A - zabranjeno vatreno oružje: … 11. Poluautomatsko
  vatreno oružje za civilnu upotrebu koje je slično oružju s automatskim mehanizmom osim onog navedenog u podtočki 6., 7. i 8. ove točke. … b)
  Kategorija B - vatreno oružje za koje je potrebno odobrenje: … 9. Poluautomatsko vatreno oružje za civilnu upotrebu koje je slično oružju s
  automatskim mehanizmom, osim onog navedenog u točki a) podtočka 6., 7. i 8. kategorije A ovog članka.' The same words, the same exceptions.
* čl. 7 st. 1: 'Zabranjeno je nabavljanje, držanje ili nošenje … vatrenog oružja … kategorije A, osim ako ovim zakonom nije drugačije propisano.'
* čl. 9 st. 1: 'Nadležna policijska postaja izdat će fizičkoj osobi odobrenje za nabavljanje vatrenog oružja i bitnih dijelova kategorije B, ukoliko
  ispunjava opće i posebne uvjete.'
* čl. 3 tač. aa: the approval is the document 'na temelju koje fizičke i pravne osobe mogu nabavljati vatreno oružje'.

**Modelling choices.**
* Situation: a natural person, whose approval is or is not issued, and one firearm. Conduct: whether that person acquires it.
* Čl. 9 st. 1 speaks to the police; what it gives the person, with čl. 3 tač. aa, is the right to acquire the weapon under the approval: a permission
  of the person, whose conduct čl. 7 st. 1 forbids.
* Open terms: whether a weapon 'je slično' an automatic one, the justified reason (čl. 9 st. 2 tač. c, st. 5: a commission; čl. 10 st. 2 to 4) and the
  circumstances that point to misuse (čl. 9 st. 2 tač. f). The other conditions are facts. The lower age of st. 4 and the renewal of st. 6 are left out.
* Čl. 5 (members of armed forces and police under their own rules) is left out of both norms: the situation is a private person's own weapon.
* **The proviso of čl. 7 st. 1.** Read here as referring to the provisions that allow weapons *of category A*: čl. 7 st. 2 (item 7, sports shooters),
  čl. 18 st. 3 ('Izuzetno … može se odobriti nabavljanje oružja kategorije A') and čl. 29 st. 7 (collectors, deactivated pieces). They are the
  `Exception`s of the ban. Čl. 9 st. 1 speaks of category B alone. Where the act wants category A to go first it writes so: item 12 of category B has
  'osim onog navedenog u kategoriji A', item 9 excepts items 6, 7 and 8 only. An inference. On the other reading čl. 9 is itself what the act
  provides otherwise, and the ban gives way (`settled_if_proviso_reaches_cl9`). Each reading leaves one of the two items without effect.
* *Specialis*: the rules on the two categories are compared, each a class with other weapons in it, so the conditions cross. Were the ban compared
  through item 11 alone, the permission would be the narrower, by the person's conditions (`settled_if_item_11_alone`).
-/

namespace BihLaw.Findings.Bih2956

/-- A firearm, by the facts the items of čl. 7 used here ask for. -/
structure Firearm where
  /-- 'automatsko vatreno oružje' (category A item 2). -/
  automatic : Bool
  /-- 'poluautomatsko vatreno oružje za civilnu upotrebu'. -/
  semiAutoCivilian : Bool
  /-- One of category A items 6, 7 and 8: converted from automatic, with a large magazine, or a long one that folds under 60 cm. -/
  items6to8 : Bool
  /-- 'repetirajuće kratko vatreno oružje' (category B item 1). -/
  repeatingShort : Bool
  deriving DecidableEq, Repr

/-- A natural person who applies for an approval. -/
structure Applicant where
  /-- čl. 9 st. 2 tač. a, b: a citizen or a foreigner with residence in the canton, aged 21 or more. -/
  citizenOrResident21 : Bool
  /-- čl. 9 st. 2 tač. d, e: no conviction or pending criminal proceedings, no misdemeanour named there. -/
  cleanRecord : Bool
  /-- čl. 9 st. 3: fit by health, trained, with a safe place to keep the weapon. -/
  specialConditions : Bool
  deriving DecidableEq, Repr

structure Case where
  applicant : Applicant
  firearm : Firearm
  /-- The police have issued the approval of čl. 9 st. 1 for this firearm. -/
  approvalIssued : Bool
  /-- An approval for a category A weapon under čl. 7 st. 2, čl. 18 st. 3 or čl. 29 st. 7. -/
  categoryAApproval : Bool
  deriving DecidableEq, Repr

/-- What the person does with the firearm. -/
inductive Conduct where
  | acquire
  | abstain
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o oružju i streljivu Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 7/26", article }

/-- Whether a weapon resembles an automatic one: the same words in both items. -/
def similar : OpenTerm Firearm :=
  { term := "slično oružju s automatskim mehanizmom"
    source := src "čl. 6 tač. a item 11, tač. b item 9"
    decidedBy := "the police station that decides on the approval, under court review"
    why := "the law gives no test of likeness" }

/-- The justified reason. -/
def justifiedReason : OpenTerm Applicant :=
  { term := "opravdani razlog za nabavljanje oružja i bitnih dijelova"
    source := src "čl. 9 st. 2 tač. c"
    decidedBy := "the commission of čl. 9 st. 5"
    why := "čl. 10 st. 2 to 4 name the purposes; whether the request is justified is assessed by the commission" }

/-- No circumstances that point to misuse. -/
def noMisuse : OpenTerm Applicant :=
  { term := "da ne postoje okolnosti koje negativno utječu na javni red i mir, odnosno interese sigurnosti"
    source := src "čl. 9 st. 2 tač. f"
    decidedBy := "the police, by a check on the spot (čl. 10 st. 7)"
    why := "the list of circumstances is open ('i slično')" }

/-- The description shared, word for word, by category A item 11 and category B item 9. -/
def Lookalike (w : Firearm) : Prop :=
  w.semiAutoCivilian = true ∧ w.items6to8 = false ∧ similar.Holds w

/-- Category A, by items 2, 6 to 8 and 11. -/
def CategoryA (w : Firearm) : Prop := w.automatic = true ∨ w.items6to8 = true ∨ Lookalike w

/-- Category B, by items 1 and 9. -/
def CategoryB (w : Firearm) : Prop := w.repeatingShort = true ∨ Lookalike w

/-- The general and special conditions of čl. 9 st. 2 and 3. -/
def MeetsCl9 (a : Applicant) : Prop :=
  a.citizenOrResident21 = true ∧ a.cleanRecord = true ∧ a.specialConditions = true ∧ justifiedReason.Holds a ∧ noMisuse.Holds a

/-- čl. 9 st. 1 (quoted above). Conditions encoded: a category B firearm, a natural person who meets st. 2 and 3, the approval issued.
Allowed: to acquire the firearm. -/
def approval : Norm Case Conduct :=
  { source := src "čl. 9 st. 1, čl. 6 tač. b item 9"
    scope := fun s => CategoryB s.firearm ∧ MeetsCl9 s.applicant ∧ s.approvalIssued = true
    deontic := .permission fun _ c => c = .acquire }

/-- čl. 7 st. 2, čl. 18 st. 3, čl. 29 st. 7: what the act provides otherwise for category A weapons. -/
def categoryAExceptions : Exception Case :=
  { source := src "čl. 7 st. 2, čl. 18 st. 3, čl. 29 st. 7"
    holds := fun s => s.categoryAApproval = true }

/-- čl. 7 st. 1 (quoted above). Conditions encoded: a category A firearm; the exceptions for category A apart. Compliant: not to acquire it. -/
def ban : Norm Case Conduct :=
  { source := src "čl. 7 st. 1, čl. 6 tač. a item 11"
    scope := fun s => CategoryA s.firearm
    exceptions := [categoryAExceptions]
    deontic := .duty fun _ c => c = .abstain }

/-- A semi-automatic rifle for civilian use built like an automatic one, with a small magazine and a fixed stock. -/
def rifle : Firearm := { automatic := false, semiAutoCivilian := true, items6to8 := false, repeatingShort := false }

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

theorem shooter_meets (h : Assessed) : MeetsCl9 shooter :=
  ⟨rfl, rfl, rfl, h.2 _ (List.Mem.head _), h.2 _ (List.Mem.tail _ (List.Mem.head _))⟩

/-- Category A item 11 and category B item 9 describe the same weapons, whatever 'slično' means. -/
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
    ⟨.acquire, rfl, fun hc => Conduct.noConfusion hc⟩⟩

theorem revolver_not_A : ¬ CategoryA revolver.firearm := by
  intro h
  rcases h with h | h | h
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h.1

/-- The witness in words: a member of a shooting club, 21 or older and with a clean record, is given the approval for a semi-automatic rifle built like an
automatic one. The rifle is item 9 of category B, so čl. 9 st. 1 has the approval issued and the person may acquire it; it is item 11 of category A,
in the same words, so čl. 7 st. 1 forbids exactly that. The ban covers other weapons of category A, the approval other weapons of category B, both stand
in one act and, on the reading taken of the proviso, neither gives way: the conflict is genuine. -/
theorem conflict (h : Assessed) : GenuineConflict approval ban :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := revolver) ⟨Or.inl rfl, shooter_meets h, rfl⟩ revolver_not_A)
      (not_moreSpecific_of (t := automaticRifle) (Or.inl rfl) (fun hp => Bool.noConfusion hp.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The ban if 'osim ako ovim zakonom nije drugačije propisano' took in čl. 9 st. 1 as well: it yields to that article. -/
def banYielding : Norm Case Conduct := { ban with yields := fun s => s = approval.source }

/-- On the reading of the proviso not taken, the approval prevails and the pair is settled. The main objection. -/
theorem settled_if_proviso_reaches_cl9 : Settled approval banYielding := by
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

/-- The ban cut down to item 11. -/
def banItem11 : Norm Case Conduct := { ban with scope := fun s => Lookalike s.firearm }

/-- The approval cut down to item 9. -/
def approvalItem9 : Norm Case Conduct :=
  { approval with scope := fun s => Lookalike s.firearm ∧ MeetsCl9 s.applicant ∧ s.approvalIssued = true }

/-- Compared item against item, the approval would be the narrower rule, by the person's conditions alone. -/
theorem settled_if_item_11_alone (h : Assessed) : Settled approvalItem9 banItem11 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ hs => hs.1, { witness with approvalIssued := false }, lookalike_rifle h, fun hs => Bool.noConfusion hs.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A weapon that is not of category A meets no ban. -/
theorem no_collision_outside_A (s : Case) (h : ¬ CategoryA s.firearm) : ¬ Collide approval ban s :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih2956
