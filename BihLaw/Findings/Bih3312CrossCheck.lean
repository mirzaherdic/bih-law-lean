import BihLaw.Defeasible

/-!
# BIH-3312, cross-check (MH-2420)

Second formalization, written from the articles alone. FBiH Zakon o državnoj službi čl. 59 st. 1 tač. a orders the
head of the body to suspend a civil servant at once when criminal proceedings are opened for an offence committed in
office. FBiH Zakon o krivičnom postupku čl. 19 says when a restriction of rights that a regulation attaches to the
opening of criminal proceedings may begin: on confirmation of the indictment, and for offences punishable by up to
five years or a fine only on the day of the convicting judgment.

The situation, the conduct and čl. 19 are shared by the cross-checks of BIH-3313 to 3315.
-/

namespace BihLaw.Findings.Bih3312CrossCheck

/-- The body the civil servant works in. -/
inductive Body where
  /-- A body of state administration of the Federation (ZDS čl. 1 st. 1, as amended by 4/12). -/
  | federal
  /-- A civil service body of a canton. -/
  | cantonal (canton : String)
  /-- A civil service body of a municipality in a canton. -/
  | municipal (canton : String)
  deriving DecidableEq

/-- A person against whom something is or is not pending, at one moment. -/
structure Case where
  body : Body
  /-- 'lice postavljeno rješenjem na radno mjesto u organ državne službe' (ZDS čl. 1 st. 2), and none of the office
  holders and their advisers whom čl. 5 st. 1 to 5 says are not civil servants. -/
  civilServant : Bool
  /-- An auditor of the Audit Office, a police officer or a member of the armed forces (ZDS čl. 5 st. 6). -/
  auditorPoliceArmy : Bool
  /-- Criminal proceedings have been opened against the person. -/
  proceedingsOpened : Bool
  /-- They rest on the facts considered in disciplinary proceedings (ZDS čl. 58 st. 1). -/
  factsOfDisciplinaryCase : Bool
  /-- The offence was committed 'u vršenju službene dužnosti'. -/
  offenceInOffice : Bool
  /-- The highest prison sentence prescribed for the offence, in years. -/
  maxPrisonYears : Nat
  /-- A fine is prescribed as the principal penalty. -/
  fineAsPrincipal : Bool
  indictmentConfirmed : Bool
  /-- A convicting judgment was given, final or not. -/
  convicted : Bool
  /-- Some regulation other than the civil service rules attaches a restriction of the person's rights to the opening
  of the proceedings. -/
  otherRestrictionPrescribed : Bool
  /-- A provision of the ZKP itself fixes another moment ('ako ovim zakonom nije drugačije određeno'). -/
  zkpProvidesOtherwise : Bool
  /-- The canton has adopted its own law on the civil service, which ends the application of the federal one there. -/
  cantonalCivilServiceLaw : Bool

/-- Whether, at that moment, the restriction attached to the opening of the proceedings (for a civil servant: the
preventive suspension on that ground) is in effect. A suspension for detention (ZDS čl. 59 st. 1 tač. b) is another
ground and not this conduct. -/
inductive Conduct where
  | inEffect
  | notInEffect
  deriving DecidableEq

/-- The personal and factual conditions of ZDS čl. 59 st. 1 tač. a, whatever the body. St. 1 opens with 'Ako se
pokrene postupak u skladu sa članom 58.', and čl. 58 st. 1 speaks of criminal proceedings 'na osnovu istih činjenica
koje su razmatrane u disciplinskom postupku'; tač. a adds 'protiv državnog službenika pokrene krivični postupak za
krivično djelo počinjeno u vršenju službene dužnosti'. No penalty is named. -/
def SuspensionPrescribed (s : Case) : Prop :=
  s.civilServant = true ∧ s.proceedingsOpened = true ∧ s.factsOfDisciplinaryCase = true ∧ s.offenceInOffice = true

/-- ZDS čl. 5 st. 6: 'Ovaj zakon se ne primjenjuje na revizore zaposlene u Uredu za reviziju Federacije Bosne i
Hercegovine, pripadnike policije i oružanih snaga.' -/
def excludedPersons : Exception Case where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o državnoj službi u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 29/03, 23/04, 39/04, 54/04, 67/05, 8/06, 4/12"
      article := "čl. 5 st. 6" }
  holds s := s.auditorPoliceArmy = true

/-- ZDS čl. 59 st. 1 tač. a: 'rukovodilac organa državne službe dužan je državnog službenika odmah suspendirati'.
In force on the day after publication in 29/03 of 30 June 2003 (čl. 77); no amendment touched čl. 58 or 59. Since 4/12
the law itself covers the bodies of the Federation only (čl. 1 st. 1). -/
def suspend : Norm Case Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o državnoj službi u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 29/03, 23/04, 39/04, 54/04, 67/05, 8/06, 4/12"
      article := "čl. 59 st. 1 tač. a" }
  enacted := 20030701
  scope s := s.body = .federal ∧ SuspensionPrescribed s
  exceptions := [excludedPersons]
  deontic := .duty fun _ c => c = .inEffect

/-- The offences of the second sentence of ZKP čl. 19: 's propisanom kaznom zatvora do pet godina ili novčanom kaznom
kao glavnom kaznom'. -/
def Lighter (s : Case) : Prop := s.maxPrisonYears ≤ 5 ∨ s.fineAsPrincipal = true

/-- The moment from which čl. 19 lets the consequences begin: for the lighter offences 'od dana kad je donesena
osuđujuća presuda, bez obzira na to je li postala pravomoćna', for the others 'potvrđivanjem optužnice'. -/
def MomentReached (s : Case) : Prop :=
  (Lighter s ∧ s.convicted = true) ∨ (¬ Lighter s ∧ s.indictmentConfirmed = true)

/-- 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava': the civil
service rules prescribe it for their cases (the suspended servant may not perform the duties of the post, whatever the
pay), other regulations for others. -/
def RestrictionPrescribed (s : Case) : Prop :=
  s.proceedingsOpened = true ∧ (SuspensionPrescribed s ∨ s.otherRestrictionPrescribed = true)

/-- 'ako ovim zakonom nije drugačije određeno': only the ZKP itself can set another moment, not another law. -/
def zkpOtherwise : Exception Case where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
      article := "čl. 19" }
  holds s := s.zkpProvidesOtherwise = true

/-- ZKP čl. 19, read whole: one rule on when such consequences begin, with the moment depending on the penalty.
Before that moment the restriction is not in effect. In force on 1 August 2003 (čl. 459); not amended since. -/
def consequencesBegin : Norm Case Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
      article := "čl. 19" }
  enacted := 20030801
  scope := RestrictionPrescribed
  exceptions := [zkpOtherwise]
  deontic := .duty fun s c => MomentReached s ∨ c = .notInEffect

/-- A civil servant in the given body, indicted for an offence in office punishable by up to three years, on the facts
of a disciplinary case; the indictment is confirmed (so proceedings are open on any view of when they open) and no
judgment has been given. -/
def witness (b : Body) : Case where
  body := b
  civilServant := true
  auditorPoliceArmy := false
  proceedingsOpened := true
  factsOfDisciplinaryCase := true
  offenceInOffice := true
  maxPrisonYears := 3
  fineAsPrincipal := false
  indictmentConfirmed := true
  convicted := false
  otherRestrictionPrescribed := false
  zkpProvidesOtherwise := false
  cantonalCivilServiceLaw := false

theorem suspension_prescribed_witness (b : Body) : SuspensionPrescribed (witness b) := ⟨rfl, rfl, rfl, rfl⟩

/-- Čl. 19 governs the witness, whatever the body. -/
theorem begin_applies (b : Body) : consequencesBegin.applies (witness b) := by
  refine ⟨⟨rfl, Or.inl (suspension_prescribed_witness b)⟩, ?_⟩
  intro e he
  simp only [consequencesBegin, List.mem_singleton] at he
  subst he
  simp [zkpOtherwise, witness]

/-- Before the judgment čl. 19 admits no suspension in the witness. -/
theorem moment_not_reached (b : Body) : ¬ MomentReached (witness b) := by
  simp [MomentReached, Lighter, witness]

/-- No conduct is a suspension in effect and one not yet in effect. -/
theorem no_conduct (b : Body) (c : Conduct) :
    ¬ (c = .inEffect ∧ (MomentReached (witness b) ∨ c = .notInEffect)) := by
  intro ⟨h, h'⟩
  cases h' with
  | inl h' => exact moment_not_reached b h'
  | inr h' => rw [h] at h'; cases h'

theorem collide : Collide suspend consequencesBegin (witness .federal) := by
  refine ⟨⟨⟨rfl, suspension_prescribed_witness _⟩, ?_⟩, begin_applies _, no_conduct _⟩
  intro e he
  simp only [suspend, List.mem_singleton] at he
  subst he
  simp [excludedPersons, witness]

/-- Every suspension case is a case of čl. 19, which also governs restrictions other regulations prescribe. -/
theorem suspend_special : PrevailsBy .specialis suspend consequencesBegin := by
  refine ⟨rfl, rfl, fun t h => ⟨h.2.2.1, Or.inl h.2⟩, ?_⟩
  refine ⟨{ witness .federal with civilServant := false, otherRestrictionPrescribed := true }, ⟨rfl, Or.inr rfl⟩, ?_⟩
  intro h
  exact absurd h.2.1 (by simp)

/-- The ZKP entered into force a month after the ZDS. -/
theorem begin_later : PrevailsBy .posterior consequencesBegin suspend :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- **The conflict.** A civil servant of a body of the Federation is indicted for an offence in office punishable by
up to three years, on the facts of a disciplinary case, and not yet judged. ZDS čl. 59 st. 1 tač. a: suspended at once.
ZKP čl. 19: a restriction attached to the opening of proceedings begins only with the convicting judgment. The ZDS is
the special law, the ZKP the later one, and neither has a clause on the other: the rules point opposite ways. -/
theorem conflict : GenuineConflict suspend consequencesBegin :=
  ⟨witness .federal, collide, unsettled_specialis_posterior suspend_special begin_later⟩

/-! ## Controls -/

/-- The second sentence of čl. 19 taken as a norm of its own, for the lighter offences only. -/
def secondSentence : Norm Case Conduct :=
  { consequencesBegin with
    scope := fun s => RestrictionPrescribed s ∧ Lighter s
    deontic := .duty fun s c => s.convicted = true ∨ c = .notInEffect }

/-- The reading not taken. If the second sentence were compared alone, the conditions would cross (the ZDS also covers
graver offences) and the later ZKP would prevail. It is not a separate rule: it only fixes the moment for one class
of the cases the first sentence opens ('ove posljedice'), so čl. 19 is compared whole. -/
theorem settled_if_second_sentence_alone : Settled secondSentence suspend := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 { witness .federal with maxPrisonYears := 10 } ⟨rfl, rfl, rfl, rfl, rfl⟩
    have h2 := h.2
    simp [Lighter, witness] at h2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h | h | h, _⟩ := hp
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Once the convicting judgment is given, nothing collides for the lighter offences. -/
theorem no_collision_after_judgment (s : Case) (hl : Lighter s) (hc : s.convicted = true) :
    ¬ Collide suspend consequencesBegin s :=
  fun h => h.2.2 .inEffect ⟨rfl, Or.inl (Or.inl ⟨hl, hc⟩)⟩

end BihLaw.Findings.Bih3312CrossCheck
