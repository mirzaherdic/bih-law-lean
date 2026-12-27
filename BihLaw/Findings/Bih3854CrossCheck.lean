import BihLaw.Defeasible

/-!
# BIH-3854, second formalization (MH-2593)

Written from the claim and the articles alone: the state law on criminal procedure (the Parliamentary Assembly's unofficial consolidated text), and the European Convention (the Court's Bosnian translation).

The procedure law lets an authorised official keep people found at the scene of an offence there for up to six hours so that they give
statements, if they can give information important for the proceedings; nobody has to be suspected of anything. The Convention
says that nobody may be deprived of liberty except in the cases it lists, and none of them is the wish to hear a witness. Two points
are not decided by the text. Whether being kept at the scene is a deprivation of liberty or only a limit on movement is an open term.
That a person who need not give any statement (čl. 219 st. 2) is not held to secure an obligation prescribed by law (Convention
čl. 5 st. 1 tač. b) is a reading of the two texts; the other reading is proved as a control.
-/

namespace BihLaw.Findings.Bih3854CrossCheck

/-- A person at the place where an offence was committed, and what speaks for or against holding them. The fields from
`convicted` on are the cases of Convention čl. 5 st. 1, tač. a to f. -/
structure Situation where
  /-- "zatečene na mjestu učinjenja krivičnog djela" -/
  foundAtScene : Bool
  /-- "ako te osobe mogu dati obavještenja važna za krivični postupak" -/
  canGiveInformation : Bool
  /-- the holding serves the taking of statements ("radi prikupljanja izjava") -/
  forStatements : Bool
  /-- a: "zakonitog lišenja slobode po presudi nadležnog suda" -/
  convicted : Bool
  /-- b, first limb: "zbog nepovinovanja zakonitom nalogu suda" -/
  disobeyedCourtOrder : Bool
  /-- b, second limb: "u cilju osiguranja izvršenja bilo koje obaveze propisane zakonom": the person has such an obligation, has not met
  it, and is held so that they do -/
  unmetLegalObligation : Bool
  /-- c, purpose: "radi privođenja nadležnoj sudskoj vlasti" -/
  toBringBeforeCourt : Bool
  /-- c, ground: "opravdana sumnja da je ta osoba izvršila krivično djelo", or valid reasons to stop an offence or a flight after one -/
  suspectedOrAboutToOffendOrFlee : Bool
  /-- d: a minor held under a lawful order for education under supervision, or to be brought before the competent authority -/
  minorUnderOrder : Bool
  /-- e: infectious disease, persons of unsound mind, alcoholics, drug addicts, vagrants -/
  healthOrVagrancy : Bool
  /-- f: unlawful entry, deportation or extradition -/
  entryOrExpulsion : Bool
  /-- "u skladu sa zakonom propisanim postupkom" -/
  procedurePrescribedByLaw : Bool
  /-- BiH has derogated from čl. 5 in war or another public emergency (Convention čl. 15) -/
  derogation : Bool
  deriving Repr, DecidableEq

/-- What the official does with the person. -/
structure Conduct where
  keepsThem : Bool
  atTheScene : Bool
  minutes : Nat
  prosecutorInformed : Bool
  deriving Repr, DecidableEq

def procedure (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o krivičnom postupku Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18"
    article }

def convention (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article }

/-- Is the person deprived of liberty by being kept in this way? -/
def deprivation : OpenTerm (Situation × Conduct) :=
  { term := "lišen slobode"
    source := convention "čl. 5 st. 1"
    decidedBy := "the court deciding on the holding, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the text does not say when keeping someone in a place is a deprivation of liberty and not only a limit on movement" }

/-- čl. 220 st. 1: "Ovlaštena službena osoba ima pravo da osobe zatečene na mjestu učinjenja krivičnog djela zadrži radi prikupljanja izjava ako te osobe mogu dati obavještenja važna za krivični postupak i o tome je dužna obavjestiti Tužitelja. Zadržavanje tih osoba na mjestu učinjenja krivičnog djela ne može trajati duže od šest sati." The duty to inform the prosecutor and the limit of six hours bound what is allowed. No suspicion against
the person is asked for. In force since 1 March 2003 (čl. 451). -/
def mayKeep : Norm Situation Conduct :=
  { source := procedure "čl. 220 st. 1"
    enacted := 20030301
    scope := fun s => s.foundAtScene = true ∧ s.canGiveInformation = true ∧ s.forStatements = true
    deontic := .permission fun _ c =>
      c.keepsThem = true ∧ c.atTheScene = true ∧ c.minutes ≤ 6 * 60 ∧ c.prosecutorInformed = true }

/-- "izuzev u niže navedenim slučajevima i u skladu sa zakonom propisanim postupkom": a listed case and the procedure, both. Čl. 15 lets
a state derogate in an emergency. -/
def grounds : List (Exception Situation) :=
  [ ⟨convention "čl. 5 st. 1 tač. a", fun s => s.convicted = true ∧ s.procedurePrescribedByLaw = true⟩,
    ⟨convention "čl. 5 st. 1 tač. b", fun s =>
      (s.disobeyedCourtOrder = true ∨ s.unmetLegalObligation = true) ∧ s.procedurePrescribedByLaw = true⟩,
    ⟨convention "čl. 5 st. 1 tač. c", fun s =>
      s.toBringBeforeCourt = true ∧ s.suspectedOrAboutToOffendOrFlee = true ∧ s.procedurePrescribedByLaw = true⟩,
    ⟨convention "čl. 5 st. 1 tač. d", fun s => s.minorUnderOrder = true ∧ s.procedurePrescribedByLaw = true⟩,
    ⟨convention "čl. 5 st. 1 tač. e", fun s => s.healthOrVagrancy = true ∧ s.procedurePrescribedByLaw = true⟩,
    ⟨convention "čl. 5 st. 1 tač. f", fun s => s.entryOrExpulsion = true ∧ s.procedurePrescribedByLaw = true⟩,
    ⟨convention "čl. 15", fun s => s.derogation = true⟩ ]

/-- Čl. 5 st. 1: "Svako ima pravo na slobodu i sigurnost ličnosti. Niko ne smije biti lišen slobode izuzev u niže navedenim slučajevima i
u skladu sa zakonom propisanim postupkom". It protects everyone, so it has no condition of its own. Ustav BiH čl. II st. 2: the
Convention and its protocols "se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima"
(`outranks`). -/
def noDeprivation : Norm Situation Conduct :=
  { source := convention "čl. 5 st. 1"
    scope := fun _ => True
    exceptions := grounds
    outranks := fun src => src.rank = .law
    deontic := .duty fun s c => ¬ deprivation.Holds (s, c) }

/-- A passer-by saw a robbery and is still there when the police come. Nobody suspects them, no court has ordered anything, they have
given their name and address and do not want to say more (čl. 219 st. 2: no duty to). They can give important information. -/
def witness : Situation :=
  { foundAtScene := true, canGiveInformation := true, forStatements := true, convicted := false
    disobeyedCourtOrder := false, unmetLegalObligation := false, toBringBeforeCourt := false
    suspectedOrAboutToOffendOrFlee := false, minorUnderOrder := false, healthOrVagrancy := false, entryOrExpulsion := false
    procedurePrescribedByLaw := true, derogation := false }

/-- The official keeps them at the scene for the full six hours and tells the prosecutor. -/
def sixHours : Conduct :=
  { keepsThem := true, atTheScene := true, minutes := 360, prosecutorInformed := true }

/-- No listed case covers the witness. -/
theorem ban_applies : noDeprivation.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [noDeprivation, grounds, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp [witness]

/-- If six hours at the scene are a deprivation of liberty, the two norms collide on the witness. -/
theorem collide (h : deprivation.Holds (witness, sixHours)) : Collide mayKeep noDeprivation witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ban_applies, sixHours,
    ⟨rfl, rfl, Nat.le_refl _, rfl⟩, fun hn => hn h⟩

/-- The law's norm is narrower and later (1 March 2003; the Convention applied in BiH before that, so its undated `enacted` is no loss), but the
Convention has priority over it (Ustav BiH čl. II st. 2). So no reconciling rule settles the pair. -/
theorem unsettled : ¬ Settled mayKeep noDeprivation ∧ ¬ Settled noDeprivation mayKeep := by
  have h := unsettled_of_outranks (a := noDeprivation) (b := mayKeep) rfl (fun h => h) (Nat.zero_le _)
    (not_moreSpecific_of (t := { witness with foundAtScene := false }) trivial (by intro h; cases h.1))
    (fun h => h) (fun h => h)
  exact ⟨h.2, h.1⟩

/-- Control: without the priority clause of the Constitution the law's narrower norm would prevail within the state's legal order. -/
theorem settled_without_priority : Settled mayKeep { noDeprivation with outranks := fun _ => False } := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, fun _ _ => trivial, { witness with foundAtScene := false }, trivial,
    by intro h; cases h.1⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 { witness with foundAtScene := false } trivial
    cases h.1
  | posterior => exact absurd hp.2.2.2.2 (Nat.not_lt_zero _)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (Nat.lt_irrefl _)
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- **BIH-3854.** If keeping the witness at the scene for six hours is a deprivation of liberty, the state procedure law allows it and the
Convention forbids it, since none of its cases is met. The Convention is the one to apply (Ustav BiH čl. II st. 2); that does
not reconcile the two. -/
theorem conflict (h : deprivation.Holds (witness, sixHours)) : GenuineConflict mayKeep noDeprivation :=
  ⟨witness, collide h, unsettled⟩

/-- Control: where nothing the law allows is a deprivation of liberty, only a limit on movement, nothing collides. -/
theorem no_conflict_if_only_movement (s : Situation) (h : ∀ c, ¬ deprivation.Holds (s, c)) :
    ¬ GenuineConflictAt mayKeep noDeprivation s := by
  intro hg
  obtain ⟨c, _, hn⟩ := hg.1.2.2
  exact hn (h c)

/-- Control: a person held to secure an obligation the law lays down (for example to give their personal data) falls under tač. b. If the
law's power to keep people were itself read as such an obligation, nothing would ever collide. -/
theorem no_conflict_if_obligation (s : Situation) (h : s.unmetLegalObligation = true) (hp : s.procedurePrescribedByLaw = true) :
    ¬ GenuineConflictAt mayKeep noDeprivation s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.tail _ (List.Mem.head _), Or.inr h, hp⟩)

/-- Control: a suspect held to be brought before a court falls under tač. c. -/
theorem no_conflict_if_suspect (s : Situation) (hb : s.toBringBeforeCourt = true)
    (hs : s.suspectedOrAboutToOffendOrFlee = true) (hp : s.procedurePrescribedByLaw = true) :
    ¬ GenuineConflictAt mayKeep noDeprivation s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)), hb, hs, hp⟩)

end BihLaw.Findings.Bih3854CrossCheck
